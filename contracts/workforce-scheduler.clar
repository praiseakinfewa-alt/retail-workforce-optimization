(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-FORECAST (err u101))
(define-constant ERR-SHIFT-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-WORKERS (err u103))

(define-map shift-demands
  { date: uint, hour: uint }
  { required-workers: uint, base-cost: uint }
)

(define-map worker-assignments
  { shift-id: uint }
  { assigned-count: uint, total-cost: uint }
)

(define-map forecast-history
  { week: uint }
  { avg-demand: uint, peak-hour: uint, confidence: uint }
)

(define-data-var shift-counter uint u0)
(define-data-var total-labor-cost uint u0)

(define-public (register-demand-forecast (date uint) (hour uint) (required-workers uint) (cost-per-worker uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (and (> required-workers u0) (< required-workers u1000)) ERR-INVALID-FORECAST)
    (ok (map-set shift-demands
      { date: date, hour: hour }
      { required-workers: required-workers, base-cost: cost-per-worker }
    ))
  )
)

(define-public (assign-workers (shift-id uint) (worker-count uint) (total-compensation uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (> worker-count u0) ERR-INSUFFICIENT-WORKERS)
    (map-set worker-assignments
      { shift-id: shift-id }
      { assigned-count: worker-count, total-cost: total-compensation }
    )
    (var-set total-labor-cost (+ (var-get total-labor-cost) total-compensation))
    (ok worker-count)
  )
)

(define-public (record-forecast-metrics (week uint) (avg-demand uint) (peak-hour uint) (confidence uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (<= confidence u100) ERR-INVALID-FORECAST)
    (ok (map-set forecast-history
      { week: week }
      { avg-demand: avg-demand, peak-hour: peak-hour, confidence: confidence }
    ))
  )
)

(define-read-only (get-shift-demand (date uint) (hour uint))
  (map-get? shift-demands { date: date, hour: hour })
)

(define-read-only (get-worker-assignment (shift-id uint))
  (map-get? worker-assignments { shift-id: shift-id })
)

(define-read-only (get-forecast-data (week uint))
  (map-get? forecast-history { week: week })
)

(define-read-only (get-total-labor-cost)
  (var-get total-labor-cost)
)

(define-read-only (calculate-cost-efficiency (shift-id uint))
  (match (map-get? worker-assignments { shift-id: shift-id })
    assignment (ok (/ (get total-cost assignment) (get assigned-count assignment)))
    (err u0)
  )
)

