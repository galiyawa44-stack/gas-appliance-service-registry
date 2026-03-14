;; title: gas_appliance_service_registry
;; version: 1.0.0
;; summary: Smart contract for Gas Appliance Service Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-data-var service-counter uint u0)
(define-data-var technician-counter uint u0)

(define-map technicians
  {id: uint}
  {name: (string-ascii 100), license: (string-ascii 50), principal: principal, verified: bool, created-at: uint}
)

(define-map services
  {id: uint}
  {name: (string-ascii 100), technician-id: uint, description: (string-ascii 200), price: uint, created-at: uint}
)

(define-map service-requests
  {id: uint}
  {service-id: uint, customer: principal, status: (string-ascii 20), created-at: uint, completed-at: uint}
)

(define-read-only (get-technician (tech-id uint))
  (map-get? technicians {id: tech-id})
)

(define-read-only (get-service (service-id uint))
  (map-get? services {id: service-id})
)

(define-read-only (get-service-request (request-id uint))
  (map-get? service-requests {id: request-id})
)

(define-public (register-technician (name (string-ascii 100)) (license (string-ascii 50)))
  (let
    (
      (new-id (+ (var-get technician-counter) u1))
      (tech-principal tx-sender)
    )
    (if (> (len name) u0)
      (begin
        (map-set technicians
          {id: new-id}
          {name: name, license: license, principal: tech-principal, verified: false, created-at: burn-block-height}
        )
        (var-set technician-counter new-id)
        (ok new-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (verify-technician (tech-id uint))
  (let
    (
      (tech (map-get? technicians {id: tech-id}))
    )
    (if (is-some tech)
      (let
        (
          (tech-data (unwrap-panic tech))
        )
        (map-set technicians
          {id: tech-id}
          {name: (get name tech-data), license: (get license tech-data), principal: (get principal tech-data), verified: true, created-at: (get created-at tech-data)}
        )
        (ok true)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (register-service (name (string-ascii 100)) (tech-id uint) (description (string-ascii 200)) (price uint))
  (let
    (
      (tech (map-get? technicians {id: tech-id}))
      (new-id (+ (var-get service-counter) u1))
    )
    (if (is-some tech)
      (begin
        (map-set services
          {id: new-id}
          {name: name, technician-id: tech-id, description: description, price: price, created-at: burn-block-height}
        )
        (var-set service-counter new-id)
        (ok new-id)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (request-service (service-id uint))
  (let
    (
      (service (map-get? services {id: service-id}))
      (req-id (+ (var-get service-counter) u1))
    )
    (if (is-some service)
      (begin
        (map-set service-requests
          {id: req-id}
          {service-id: service-id, customer: tx-sender, status: "pending", created-at: burn-block-height, completed-at: u0}
        )
        (ok req-id)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (complete-service-request (request-id uint))
  (let
    (
      (request (map-get? service-requests {id: request-id}))
    )
    (if (is-some request)
      (let
        (
          (req-data (unwrap-panic request))
        )
        (map-set service-requests
          {id: request-id}
          {service-id: (get service-id req-data), customer: (get customer req-data), status: "completed", created-at: (get created-at req-data), completed-at: burn-block-height}
        )
        (ok true)
      )
      (err ERR-NOT-FOUND)
    )
  )
)
