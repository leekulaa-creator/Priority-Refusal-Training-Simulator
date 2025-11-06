;; Request Anti-Inertia Filter Contract
;; Detects auto-yes impulses in the first 10 seconds
;; Helps users build awareness around automatic acceptance patterns

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))
(define-constant impulse-threshold u10) ;; 10 seconds threshold

;; Data Variables
(define-data-var request-counter uint u0)
(define-data-var total-impulse-responses uint u0)
(define-data-var total-deliberate-responses uint u0)

;; Data Maps
;; Request tracking: stores incoming requests
(define-map requests
  { request-id: uint }
  {
    requester: principal,
    request-text: (string-ascii 256),
    timestamp: uint,
    status: (string-ascii 20),
    response-time: uint,
    was-impulsive: bool
  }
)

;; User statistics tracking
(define-map user-stats
  { user: principal }
  {
    total-requests: uint,
    impulse-count: uint,
    deliberate-count: uint,
    acceptance-rate: uint,
    decline-rate: uint,
    last-request-id: uint
  }
)

;; User request history (maps user to list of request IDs)
(define-map user-request-history
  { user: principal, index: uint }
  { request-id: uint }
)

;; Training progress tracking
(define-map training-progress
  { user: principal }
  {
    level: uint,
    points: uint,
    streak: uint,
    best-streak: uint,
    achievements: uint
  }
)

;; Read-only functions

;; Get request details
(define-read-only (get-request (request-id uint))
  (ok (map-get? requests { request-id: request-id }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats { user: user }))
)

;; Get training progress
(define-read-only (get-training-progress (user principal))
  (ok (map-get? training-progress { user: user }))
)

;; Check if response was impulsive
(define-read-only (check-impulse-flag (request-id uint))
  (match (map-get? requests { request-id: request-id })
    request (ok (get was-impulsive request))
    (err err-not-found)
  )
)

;; Get total system statistics
(define-read-only (get-system-stats)
  (ok {
    total-requests: (var-get request-counter),
    total-impulse: (var-get total-impulse-responses),
    total-deliberate: (var-get total-deliberate-responses),
    impulse-rate: (calculate-impulse-rate)
  })
)

;; Calculate impulse rate percentage
(define-read-only (calculate-impulse-rate)
  (let
    (
      (total (var-get request-counter))
      (impulse (var-get total-impulse-responses))
    )
    (if (> total u0)
      (/ (* impulse u100) total)
      u0
    )
  )
)

;; Get user request by index
(define-read-only (get-user-request-by-index (user principal) (index uint))
  (ok (map-get? user-request-history { user: user, index: index }))
)

;; Public functions

;; Record a new request
(define-public (record-request (request-text (string-ascii 256)))
  (let
    (
      (new-id (+ (var-get request-counter) u1))
      (sender tx-sender)
      (current-time stacks-block-height)
    )
    ;; Validate input
    (asserts! (> (len request-text) u0) err-invalid-input)
    
    ;; Store request
    (map-set requests
      { request-id: new-id }
      {
        requester: sender,
        request-text: request-text,
        timestamp: current-time,
        status: "pending",
        response-time: u0,
        was-impulsive: false
      }
    )
    
    ;; Update counter
    (var-set request-counter new-id)
    
    ;; Initialize or update user stats
    (match (map-get? user-stats { user: sender })
      stats
        (begin
          (map-set user-stats
            { user: sender }
            (merge stats {
              total-requests: (+ (get total-requests stats) u1),
              last-request-id: new-id
            })
          )
          true
        )
      ;; First request for user
      (begin
        (map-set user-stats
          { user: sender }
          {
            total-requests: u1,
            impulse-count: u0,
            deliberate-count: u0,
            acceptance-rate: u0,
            decline-rate: u0,
            last-request-id: new-id
          }
        )
        ;; Initialize training progress
        (map-set training-progress
          { user: sender }
          {
            level: u1,
            points: u0,
            streak: u0,
            best-streak: u0,
            achievements: u0
          }
        )
        true
      )
    )
    
    (ok new-id)
  )
)

;; Record response to a request
(define-public (record-response (request-id uint) (accepted bool) (response-time-seconds uint))
  (let
    (
      (sender tx-sender)
      (is-impulsive (<= response-time-seconds impulse-threshold))
      (request-data (unwrap! (map-get? requests { request-id: request-id }) (err err-not-found)))
    )
    ;; Verify ownership
    (asserts! (is-eq sender (get requester request-data)) (err err-unauthorized))
    
    ;; Update request with response
    (map-set requests
      { request-id: request-id }
      (merge request-data {
        status: (if accepted "accepted" "declined"),
        response-time: response-time-seconds,
        was-impulsive: is-impulsive
      })
    )
    
    ;; Update global counters
    (if is-impulsive
      (var-set total-impulse-responses (+ (var-get total-impulse-responses) u1))
      (var-set total-deliberate-responses (+ (var-get total-deliberate-responses) u1))
    )
    
    ;; Update user stats
    (update-user-stats-on-response sender is-impulsive accepted)
    
    ;; Update training progress
    (update-training-progress sender is-impulsive)
    
    (ok is-impulsive)
  )
)

;; Private helper functions

;; Update user statistics after response
(define-private (update-user-stats-on-response (user principal) (was-impulsive bool) (accepted bool))
  (match (map-get? user-stats { user: user })
    stats
      (let
        (
          (new-impulse-count (if was-impulsive (+ (get impulse-count stats) u1) (get impulse-count stats)))
          (new-deliberate-count (if was-impulsive (get deliberate-count stats) (+ (get deliberate-count stats) u1)))
          (total (get total-requests stats))
        )
        (map-set user-stats
          { user: user }
          (merge stats {
            impulse-count: new-impulse-count,
            deliberate-count: new-deliberate-count,
            acceptance-rate: (if accepted (/ (* (+ u1 u0) u100) total) (get acceptance-rate stats)),
            decline-rate: (if (not accepted) (/ (* (+ u1 u0) u100) total) (get decline-rate stats))
          })
        )
        true
      )
    false
  )
)

;; Update training progress
(define-private (update-training-progress (user principal) (was-impulsive bool))
  (match (map-get? training-progress { user: user })
    progress
      (let
        (
          (new-streak (if was-impulsive u0 (+ (get streak progress) u1)))
          (new-points (+ (get points progress) (if was-impulsive u1 u5)))
          (new-best-streak (if (> new-streak (get best-streak progress)) new-streak (get best-streak progress)))
        )
        (map-set training-progress
          { user: user }
          {
            level: (calculate-level new-points),
            points: new-points,
            streak: new-streak,
            best-streak: new-best-streak,
            achievements: (get achievements progress)
          }
        )
        true
      )
    false
  )
)

;; Calculate user level based on points
(define-private (calculate-level (points uint))
  (if (>= points u1000)
    u10
    (if (>= points u500)
      u5
      (if (>= points u100)
        u3
        (if (>= points u50)
          u2
          u1
        )
      )
    )
  )
)

;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

