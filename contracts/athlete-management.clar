;; Athlete Management Contract
;; Handles athlete registration, profile management, and status tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ATHLETE-NOT-FOUND (err u101))
(define-constant ERR-ATHLETE-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-INVALID-INPUT (err u104))

;; Data Variables
(define-data-var next-athlete-id uint u1)

;; Data Maps
(define-map athletes
  { athlete-id: uint }
  {
    name: (string-ascii 100),
    age: uint,
    sport: (string-ascii 50),
    email: (string-ascii 100),
    phone: (string-ascii 20),
    nationality: (string-ascii 50),
    status: (string-ascii 20),
    registration-date: uint,
    last-updated: uint,
    registered-by: principal
  }
)

(define-map athlete-principals
  { principal: principal }
  { athlete-id: uint }
)

(define-map authorized-officials
  { official: principal }
  { authorized: bool }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-official)
  (default-to false (get authorized (map-get? authorized-officials { official: tx-sender })))
)

(define-private (can-manage-athlete (athlete-id uint))
  (or
    (is-contract-owner)
    (is-authorized-official)
    (is-eq tx-sender (get registered-by (unwrap! (map-get? athletes { athlete-id: athlete-id }) false)))
  )
)

;; Validation Functions
(define-private (is-valid-status (status (string-ascii 20)))
  (or
    (is-eq status "active")
    (is-eq status "inactive")
    (is-eq status "suspended")
    (is-eq status "retired")
  )
)

(define-private (is-valid-age (age uint))
  (and (>= age u10) (<= age u80))
)

;; Public Functions

;; Register a new athlete
(define-public (register-athlete
  (name (string-ascii 100))
  (age uint)
  (sport (string-ascii 50))
  (email (string-ascii 100))
  (phone (string-ascii 20))
  (nationality (string-ascii 50))
)
  (let
    (
      (athlete-id (var-get next-athlete-id))
      (current-block block-height)
    )
    ;; Validate inputs
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-age age) ERR-INVALID-INPUT)
    (asserts! (> (len sport) u0) ERR-INVALID-INPUT)
    (asserts! (> (len email) u0) ERR-INVALID-INPUT)

    ;; Check if athlete already exists for this principal
    (asserts! (is-none (map-get? athlete-principals { principal: tx-sender })) ERR-ATHLETE-ALREADY-EXISTS)

    ;; Store athlete data
    (map-set athletes
      { athlete-id: athlete-id }
      {
        name: name,
        age: age,
        sport: sport,
        email: email,
        phone: phone,
        nationality: nationality,
        status: "active",
        registration-date: current-block,
        last-updated: current-block,
        registered-by: tx-sender
      }
    )

    ;; Map principal to athlete ID
    (map-set athlete-principals
      { principal: tx-sender }
      { athlete-id: athlete-id }
    )

    ;; Increment next athlete ID
    (var-set next-athlete-id (+ athlete-id u1))

    (ok athlete-id)
  )
)

;; Update athlete profile
(define-public (update-athlete-profile
  (athlete-id uint)
  (name (string-ascii 100))
  (age uint)
  (sport (string-ascii 50))
  (email (string-ascii 100))
  (phone (string-ascii 20))
  (nationality (string-ascii 50))
)
  (let
    (
      (athlete-data (unwrap! (map-get? athletes { athlete-id: athlete-id }) ERR-ATHLETE-NOT-FOUND))
      (current-block block-height)
    )
    ;; Check authorization
    (asserts! (can-manage-athlete athlete-id) ERR-NOT-AUTHORIZED)

    ;; Validate inputs
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-age age) ERR-INVALID-INPUT)
    (asserts! (> (len sport) u0) ERR-INVALID-INPUT)
    (asserts! (> (len email) u0) ERR-INVALID-INPUT)

    ;; Update athlete data
    (map-set athletes
      { athlete-id: athlete-id }
      (merge athlete-data {
        name: name,
        age: age,
        sport: sport,
        email: email,
        phone: phone,
        nationality: nationality,
        last-updated: current-block
      })
    )

    (ok true)
  )
)

;; Update athlete status
(define-public (update-athlete-status
  (athlete-id uint)
  (new-status (string-ascii 20))
)
  (let
    (
      (athlete-data (unwrap! (map-get? athletes { athlete-id: athlete-id }) ERR-ATHLETE-NOT-FOUND))
      (current-block block-height)
    )
    ;; Check authorization (only officials can change status)
    (asserts! (or (is-contract-owner) (is-authorized-official)) ERR-NOT-AUTHORIZED)

    ;; Validate status
    (asserts! (is-valid-status new-status) ERR-INVALID-STATUS)

    ;; Update status
    (map-set athletes
      { athlete-id: athlete-id }
      (merge athlete-data {
        status: new-status,
        last-updated: current-block
      })
    )

    (ok true)
  )
)

;; Authorize an official
(define-public (authorize-official (official principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set authorized-officials
      { official: official }
      { authorized: true }
    )
    (ok true)
  )
)

;; Revoke official authorization
(define-public (revoke-official-authorization (official principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set authorized-officials
      { official: official }
      { authorized: false }
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get athlete profile by ID
(define-read-only (get-athlete-profile (athlete-id uint))
  (map-get? athletes { athlete-id: athlete-id })
)

;; Get athlete ID by principal
(define-read-only (get-athlete-id-by-principal (principal principal))
  (map-get? athlete-principals { principal: principal })
)

;; Get athlete profile by principal
(define-read-only (get-athlete-by-principal (principal principal))
  (match (map-get? athlete-principals { principal: principal })
    athlete-record (map-get? athletes { athlete-id: (get athlete-id athlete-record) })
    none
  )
)

;; Check if principal is authorized official
(define-read-only (is-official-authorized (official principal))
  (default-to false (get authorized (map-get? authorized-officials { official: official })))
)

;; Get next athlete ID
(define-read-only (get-next-athlete-id)
  (var-get next-athlete-id)
)

;; Get total registered athletes
(define-read-only (get-total-athletes)
  (- (var-get next-athlete-id) u1)
)

;; Check athlete status
(define-read-only (get-athlete-status (athlete-id uint))
  (match (map-get? athletes { athlete-id: athlete-id })
    athlete-data (some (get status athlete-data))
    none
  )
)

;; Utility function to check if athlete exists
(define-read-only (athlete-exists (athlete-id uint))
  (is-some (map-get? athletes { athlete-id: athlete-id }))
)
