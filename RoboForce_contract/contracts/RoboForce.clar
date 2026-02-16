;; RoboForce - Industrial Automation and Robotics Labor Displacement Exposure Instrument
;; A smart contract for tracking and measuring automation's impact on labor markets

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-value (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var total-companies uint u0)
(define-data-var total-workers-tracked uint u0)
(define-data-var total-displacement-events uint u0)

;; Data Maps

;; Company registration and automation exposure tracking
(define-map companies
  { company-id: uint }
  {
    name: (string-ascii 100),
    industry: (string-ascii 50),
    total-workforce: uint,
    automated-positions: uint,
    automation-investment: uint,
    risk-level: uint, ;; 0-100 scale
    registered-at: uint,
    last-updated: uint,
    is-active: bool
  }
)

;; Displacement events tracking
(define-map displacement-events
  { event-id: uint }
  {
    company-id: uint,
    workers-affected: uint,
    automation-type: (string-ascii 50), ;; e.g., "robotics", "ai", "software"
    timestamp: uint,
    compensation-provided: uint,
    retraining-offered: bool
  }
)

;; Automation investment records
(define-map automation-investments
  { investment-id: uint }
  {
    company-id: uint,
    amount: uint,
    technology-type: (string-ascii 50),
    expected-job-impact: uint,
    timestamp: uint
  }
)

;; Company lookup by principal (for company representatives)
(define-map company-representatives
  { representative: principal }
  { company-id: uint }
)

;; Risk assessment metrics
(define-map risk-assessments
  { company-id: uint }
  {
    displacement-rate: uint, ;; percentage * 100
    automation-velocity: uint, ;; rate of automation adoption
    workforce-adaptability: uint, ;; 0-100 scale
    assessment-date: uint
  }
)

;; Counter for generating unique IDs
(define-data-var next-company-id uint u1)
(define-data-var next-event-id uint u1)
(define-data-var next-investment-id uint u1)

;; Public Functions

;; Register a new company
(define-public (register-company
  (name (string-ascii 100))
  (industry (string-ascii 50))
  (total-workforce uint))
  (let
    (
      (company-id (var-get next-company-id))
    )
    (asserts! (> total-workforce u0) err-invalid-value)
    (asserts! (is-none (map-get? company-representatives { representative: tx-sender })) err-already-exists)

    (map-set companies
      { company-id: company-id }
      {
        name: name,
        industry: industry,
        total-workforce: total-workforce,
        automated-positions: u0,
        automation-investment: u0,
        risk-level: u0,
        registered-at: stacks-block-height,
        last-updated: stacks-block-height,
        is-active: true
      }
    )

    (map-set company-representatives
      { representative: tx-sender }
      { company-id: company-id }
    )

    (var-set next-company-id (+ company-id u1))
    (var-set total-companies (+ (var-get total-companies) u1))

    (ok company-id)
  )
)

;; Record a displacement event
(define-public (record-displacement-event
  (workers-affected uint)
  (automation-type (string-ascii 50))
  (compensation-provided uint)
  (retraining-offered bool))
  (let
    (
      (company-id (unwrap! (get-company-id-for-sender) err-unauthorized))
      (event-id (var-get next-event-id))
    )
    (asserts! (> workers-affected u0) err-invalid-value)

    (map-set displacement-events
      { event-id: event-id }
      {
        company-id: company-id,
        workers-affected: workers-affected,
        automation-type: automation-type,
        timestamp: stacks-block-height,
        compensation-provided: compensation-provided,
        retraining-offered: retraining-offered
      }
    )

    ;; Update company automated positions
    (update-automated-positions company-id workers-affected)

    (var-set next-event-id (+ event-id u1))
    (var-set total-displacement-events (+ (var-get total-displacement-events) u1))
    (var-set total-workers-tracked (+ (var-get total-workers-tracked) workers-affected))

    (ok event-id)
  )
)

;; Record automation investment
(define-public (record-investment
  (amount uint)
  (technology-type (string-ascii 50))
  (expected-job-impact uint))
  (let
    (
      (company-id (unwrap! (get-company-id-for-sender) err-unauthorized))
      (investment-id (var-get next-investment-id))
      (company (unwrap! (map-get? companies { company-id: company-id }) err-not-found))
    )
    (asserts! (> amount u0) err-invalid-value)

    (map-set automation-investments
      { investment-id: investment-id }
      {
        company-id: company-id,
        amount: amount,
        technology-type: technology-type,
        expected-job-impact: expected-job-impact,
        timestamp: stacks-block-height
      }
    )

    ;; Update company total investment
    (map-set companies
      { company-id: company-id }
      (merge company {
        automation-investment: (+ (get automation-investment company) amount),
        last-updated: stacks-block-height
      })
    )

    (var-set next-investment-id (+ investment-id u1))

    (ok investment-id)
  )
)

;; Update risk assessment for a company
(define-public (update-risk-assessment
  (company-id uint)
  (displacement-rate uint)
  (automation-velocity uint)
  (workforce-adaptability uint))
  (let
    (
      (company (unwrap! (map-get? companies { company-id: company-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= displacement-rate u10000) err-invalid-value) ;; max 100.00%
    (asserts! (<= automation-velocity u100) err-invalid-value)
    (asserts! (<= workforce-adaptability u100) err-invalid-value)

    ;; Calculate overall risk level (0-100)
    (let
      (
        (risk-level (calculate-risk-level displacement-rate automation-velocity workforce-adaptability))
      )
      (map-set risk-assessments
        { company-id: company-id }
        {
          displacement-rate: displacement-rate,
          automation-velocity: automation-velocity,
          workforce-adaptability: workforce-adaptability,
          assessment-date: stacks-block-height
        }
      )

      (map-set companies
        { company-id: company-id }
        (merge company {
          risk-level: risk-level,
          last-updated: stacks-block-height
        })
      )

      (ok risk-level)
    )
  )
)

;; Update company workforce
(define-public (update-workforce
  (new-total uint))
  (let
    (
      (company-id (unwrap! (get-company-id-for-sender) err-unauthorized))
      (company (unwrap! (map-get? companies { company-id: company-id }) err-not-found))
    )
    (asserts! (> new-total u0) err-invalid-value)

    (map-set companies
      { company-id: company-id }
      (merge company {
        total-workforce: new-total,
        last-updated: stacks-block-height
      })
    )

    (ok true)
  )
)

;; Deactivate a company
(define-public (deactivate-company (company-id uint))
  (let
    (
      (company (unwrap! (map-get? companies { company-id: company-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set companies
      { company-id: company-id }
      (merge company { is-active: false })
    )

    (ok true)
  )
)

;; Read-only functions

;; Get company information
(define-read-only (get-company (company-id uint))
  (map-get? companies { company-id: company-id })
)

;; Get displacement event
(define-read-only (get-displacement-event (event-id uint))
  (map-get? displacement-events { event-id: event-id })
)

;; Get automation investment
(define-read-only (get-investment (investment-id uint))
  (map-get? automation-investments { investment-id: investment-id })
)

;; Get risk assessment
(define-read-only (get-risk-assessment (company-id uint))
  (map-get? risk-assessments { company-id: company-id })
)

;; Get company automation exposure percentage
(define-read-only (get-automation-exposure (company-id uint))
  (match (map-get? companies { company-id: company-id })
    company
      (if (> (get total-workforce company) u0)
        (ok (/ (* (get automated-positions company) u10000) (get total-workforce company)))
        (ok u0)
      )
    err-not-found
  )
)

;; Get total statistics
(define-read-only (get-total-statistics)
  (ok {
    total-companies: (var-get total-companies),
    total-workers-tracked: (var-get total-workers-tracked),
    total-displacement-events: (var-get total-displacement-events)
  })
)

;; Get company ID for current sender
(define-read-only (get-company-id-for-sender)
  (match (map-get? company-representatives { representative: tx-sender })
    rep (some (get company-id rep))
    none
  )
)

;; Check if address is contract owner
(define-read-only (is-contract-owner)
  (ok (is-eq tx-sender contract-owner))
)

;; Private functions

;; Update automated positions count
(define-private (update-automated-positions (company-id uint) (additional-positions uint))
  (match (map-get? companies { company-id: company-id })
    company
      (map-set companies
        { company-id: company-id }
        (merge company {
          automated-positions: (+ (get automated-positions company) additional-positions),
          last-updated: stacks-block-height
        })
      )
    false
  )
)

;; Calculate risk level based on metrics (0-100 scale)
(define-private (calculate-risk-level
  (displacement-rate uint)
  (automation-velocity uint)
  (workforce-adaptability uint))
  (let
    (
      ;; Convert displacement-rate from basis points to 0-100 scale
      (displacement-score (/ displacement-rate u100))
      ;; Automation velocity is already 0-100
      (velocity-score automation-velocity)
      ;; Invert adaptability (lower adaptability = higher risk)
      (adaptability-score (- u100 workforce-adaptability))
      ;; Weighted average: 40% displacement, 30% velocity, 30% adaptability
      (risk-level (/ (+ (* displacement-score u40) (* velocity-score u30) (* adaptability-score u30)) u100))
    )
    (if (> risk-level u100) u100 risk-level)
  )
)
