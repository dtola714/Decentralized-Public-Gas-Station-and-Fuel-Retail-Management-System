;; Fuel Quality Testing Contract
;; Ensures gasoline and diesel meet octane and additive requirements

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-TEST-NOT-FOUND (err u301))
(define-constant ERR-INVALID-OCTANE (err u302))
(define-constant ERR-INVALID-BATCH (err u303))
(define-constant ERR-TEST-FAILED (err u304))

;; Minimum quality standards
(define-constant MIN-REGULAR-OCTANE u87)
(define-constant MIN-PREMIUM-OCTANE u91)
(define-constant MIN-DIESEL-CETANE u40)

;; Data Variables
(define-data-var next-test-id uint u1)
(define-data-var next-batch-id uint u1)

;; Data Maps
(define-map fuel-batches
  { batch-id: uint }
  {
    supplier: (string-ascii 50),
    fuel-type: (string-ascii 20),
    volume: uint,
    delivery-date: uint,
    station-id: uint,
    tank-id: uint,
    certification-status: (string-ascii 20)
  }
)

(define-map quality-tests
  { test-id: uint }
  {
    batch-id: uint,
    test-date: uint,
    tester: principal,
    octane-rating: uint,
    cetane-number: uint,
    sulfur-content: uint,
    additive-compliance: bool,
    test-result: (string-ascii 20),
    notes: (string-ascii 200)
  }
)

(define-map batch-test-history
  { batch-id: uint }
  { test-ids: (list 10 uint) }
)

;; Public Functions

;; Register a new fuel batch
(define-public (register-fuel-batch (supplier (string-ascii 50)) (fuel-type (string-ascii 20)) (volume uint) (station-id uint) (tank-id uint))
  (let
    (
      (batch-id (var-get next-batch-id))
    )
    (asserts! (> volume u0) ERR-INVALID-BATCH)
    (asserts! (<= volume u50000) ERR-INVALID-BATCH) ;; Max 50,000 gallons

    (map-set fuel-batches
      { batch-id: batch-id }
      {
        supplier: supplier,
        fuel-type: fuel-type,
        volume: volume,
        delivery-date: block-height,
        station-id: station-id,
        tank-id: tank-id,
        certification-status: "pending"
      }
    )

    (map-set batch-test-history
      { batch-id: batch-id }
      { test-ids: (list) }
    )

    (var-set next-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

;; Conduct quality test on fuel batch
(define-public (conduct-quality-test (batch-id uint) (octane-rating uint) (cetane-number uint) (sulfur-content uint) (additive-compliance bool) (notes (string-ascii 200)))
  (let
    (
      (batch (unwrap! (map-get? fuel-batches { batch-id: batch-id }) ERR-TEST-NOT-FOUND))
      (test-id (var-get next-test-id))
      (fuel-type (get fuel-type batch))
      (test-passed (evaluate-test-result fuel-type octane-rating cetane-number sulfur-content additive-compliance))
      (test-history (default-to { test-ids: (list) } (map-get? batch-test-history { batch-id: batch-id })))
    )
    (asserts! (<= octane-rating u100) ERR-INVALID-OCTANE)
    (asserts! (<= cetane-number u100) ERR-INVALID-OCTANE)
    (asserts! (<= sulfur-content u500) ERR-INVALID-OCTANE) ;; Max 500 PPM sulfur

    ;; Record the test
    (map-set quality-tests
      { test-id: test-id }
      {
        batch-id: batch-id,
        test-date: block-height,
        tester: tx-sender,
        octane-rating: octane-rating,
        cetane-number: cetane-number,
        sulfur-content: sulfur-content,
        additive-compliance: additive-compliance,
        test-result: (if test-passed "passed" "failed"),
        notes: notes
      }
    )

    ;; Update test history
    (map-set batch-test-history
      { batch-id: batch-id }
      { test-ids: (unwrap-panic (as-max-len? (append (get test-ids test-history) test-id) u10)) }
    )

    ;; Update batch certification status
    (map-set fuel-batches
      { batch-id: batch-id }
      (merge batch {
        certification-status: (if test-passed "certified" "rejected")
      })
    )

    (var-set next-test-id (+ test-id u1))

    (if test-passed
      (ok test-id)
      ERR-TEST-FAILED
    )
  )
)

;; Approve batch for distribution
(define-public (approve-batch (batch-id uint))
  (let
    (
      (batch (unwrap! (map-get? fuel-batches { batch-id: batch-id }) ERR-TEST-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get certification-status batch) "certified") ERR-TEST-FAILED)

    (map-set fuel-batches
      { batch-id: batch-id }
      (merge batch { certification-status: "approved" })
    )
    (ok true)
  )
)

;; Reject batch
(define-public (reject-batch (batch-id uint))
  (let
    (
      (batch (unwrap! (map-get? fuel-batches { batch-id: batch-id }) ERR-TEST-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set fuel-batches
      { batch-id: batch-id }
      (merge batch { certification-status: "rejected" })
    )
    (ok true)
  )
)

;; Private Functions

;; Evaluate test results based on fuel type and standards
(define-private (evaluate-test-result (fuel-type (string-ascii 20)) (octane uint) (cetane uint) (sulfur uint) (additives bool))
  (if (is-eq fuel-type "regular")
    (and (>= octane MIN-REGULAR-OCTANE) (<= sulfur u30) additives)
    (if (is-eq fuel-type "premium")
      (and (>= octane MIN-PREMIUM-OCTANE) (<= sulfur u30) additives)
      (if (is-eq fuel-type "diesel")
        (and (>= cetane MIN-DIESEL-CETANE) (<= sulfur u15) additives)
        false
      )
    )
  )
)

;; Read-only Functions

;; Get fuel batch information
(define-read-only (get-fuel-batch (batch-id uint))
  (map-get? fuel-batches { batch-id: batch-id })
)

;; Get quality test results
(define-read-only (get-quality-test (test-id uint))
  (map-get? quality-tests { test-id: test-id })
)

;; Check if batch is approved for sale
(define-read-only (is-batch-approved (batch-id uint))
  (match (map-get? fuel-batches { batch-id: batch-id })
    batch (is-eq (get certification-status batch) "approved")
    false
  )
)

;; Get test history for batch
(define-read-only (get-batch-test-history (batch-id uint))
  (map-get? batch-test-history { batch-id: batch-id })
)

;; Get latest test result for batch
(define-read-only (get-latest-test-result (batch-id uint))
  (match (map-get? batch-test-history { batch-id: batch-id })
    history (let
              (
                (test-ids (get test-ids history))
                (latest-test-id (fold get-max-test-id test-ids u0))
              )
              (if (> latest-test-id u0)
                (map-get? quality-tests { test-id: latest-test-id })
                none
              )
            )
    none
  )
)

;; Helper function to get maximum test ID
(define-private (get-max-test-id (test-id uint) (current-max uint))
  (if (> test-id current-max) test-id current-max)
)

;; Get total batches count
(define-read-only (get-total-batches)
  (- (var-get next-batch-id) u1)
)
