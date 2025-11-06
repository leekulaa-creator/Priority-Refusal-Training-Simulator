;; Gracious Decline Template Kit Contract
;; Generates polite, specific, boundary-honoring replies
;; Helps users decline requests professionally while maintaining relationships

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-template-limit (err u204))

;; Maximum templates per category
(define-constant max-templates-per-category u50)

;; Data Variables
(define-data-var template-counter uint u0)
(define-data-var total-templates-used uint u0)
(define-data-var total-custom-templates uint u0)

;; Template categories
;; 1: Time constraints
;; 2: Priority conflicts
;; 3: Capacity limits
;; 4: Scope mismatch
;; 5: Personal boundaries
;; 6: Professional boundaries

;; Data Maps

;; Template storage
(define-map templates
  { template-id: uint }
  {
    category: uint,
    template-text: (string-ascii 512),
    tone: (string-ascii 20),
    formality-level: uint,
    created-by: principal,
    is-default: bool,
    usage-count: uint,
    success-rate: uint
  }
)

;; User template usage tracking
(define-map user-template-usage
  { user: principal, template-id: uint }
  {
    times-used: uint,
    last-used: uint,
    feedback-positive: uint,
    feedback-negative: uint
  }
)

;; User preferences
(define-map user-preferences
  { user: principal }
  {
    preferred-tone: (string-ascii 20),
    preferred-formality: uint,
    favorite-templates: (list 10 uint),
    blocked-templates: (list 10 uint)
  }
)

;; Category statistics
(define-map category-stats
  { category: uint }
  {
    total-templates: uint,
    total-usage: uint,
    average-success-rate: uint
  }
)

;; Template effectiveness tracking
(define-map template-effectiveness
  { template-id: uint, user: principal }
  {
    successful-uses: uint,
    failed-uses: uint,
    relationship-maintained: bool,
    last-feedback: uint
  }
)

;; Read-only functions

;; Get template by ID
(define-read-only (get-template (template-id uint))
  (ok (map-get? templates { template-id: template-id }))
)

;; Get user preferences
(define-read-only (get-user-preferences (user principal))
  (ok (map-get? user-preferences { user: user }))
)

;; Get template usage for user
(define-read-only (get-user-template-usage (user principal) (template-id uint))
  (ok (map-get? user-template-usage { user: user, template-id: template-id }))
)

;; Get category statistics
(define-read-only (get-category-stats (category uint))
  (ok (map-get? category-stats { category: category }))
)

;; Get template effectiveness
(define-read-only (get-template-effectiveness (template-id uint) (user principal))
  (ok (map-get? template-effectiveness { template-id: template-id, user: user }))
)

;; Get total system statistics
(define-read-only (get-system-stats)
  (ok {
    total-templates: (var-get template-counter),
    total-used: (var-get total-templates-used),
    total-custom: (var-get total-custom-templates)
  })
)

;; Calculate template success rate
(define-read-only (calculate-template-success-rate (template-id uint))
  (match (map-get? templates { template-id: template-id })
    template
      (let
        (
          (usage (get usage-count template))
          (success (get success-rate template))
        )
        (ok (if (> usage u0) success u0))
      )
    (err err-not-found)
  )
)

;; Public functions

;; Create a default template (contract initialization)
(define-public (create-default-template
    (category uint)
    (template-text (string-ascii 512))
    (tone (string-ascii 20))
    (formality-level uint))
  (let
    (
      (new-id (+ (var-get template-counter) u1))
    )
    ;; Only owner can create default templates
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= category u1) (<= category u6)) err-invalid-input)
    (asserts! (and (>= formality-level u1) (<= formality-level u5)) err-invalid-input)
    
    ;; Create template
    (map-set templates
      { template-id: new-id }
      {
        category: category,
        template-text: template-text,
        tone: tone,
        formality-level: formality-level,
        created-by: contract-owner,
        is-default: true,
        usage-count: u0,
        success-rate: u0
      }
    )
    
    ;; Update counter
    (var-set template-counter new-id)
    
    ;; Update category stats
    (update-category-stats category)
    
    (ok new-id)
  )
)

;; Create a custom user template
(define-public (create-custom-template
    (category uint)
    (template-text (string-ascii 512))
    (tone (string-ascii 20))
    (formality-level uint))
  (let
    (
      (new-id (+ (var-get template-counter) u1))
      (sender tx-sender)
    )
    ;; Validate inputs
    (asserts! (and (>= category u1) (<= category u6)) err-invalid-input)
    (asserts! (and (>= formality-level u1) (<= formality-level u5)) err-invalid-input)
    (asserts! (> (len template-text) u0) err-invalid-input)
    
    ;; Create template
    (map-set templates
      { template-id: new-id }
      {
        category: category,
        template-text: template-text,
        tone: tone,
        formality-level: formality-level,
        created-by: sender,
        is-default: false,
        usage-count: u0,
        success-rate: u50
      }
    )
    
    ;; Update counters
    (var-set template-counter new-id)
    (var-set total-custom-templates (+ (var-get total-custom-templates) u1))
    
    ;; Update category stats
    (update-category-stats category)
    
    (ok new-id)
  )
)

;; Use a template
(define-public (use-template (template-id uint) (context-id uint))
  (let
    (
      (sender tx-sender)
      (current-time stacks-block-height)
    )
    ;; Get template
    (match (map-get? templates { template-id: template-id })
      template
        (begin
          ;; Update template usage count
          (map-set templates
            { template-id: template-id }
            (merge template {
              usage-count: (+ (get usage-count template) u1)
            })
          )
          
          ;; Update user template usage
          (match (map-get? user-template-usage { user: sender, template-id: template-id })
            usage
              (begin
                (map-set user-template-usage
                  { user: sender, template-id: template-id }
                  (merge usage {
                    times-used: (+ (get times-used usage) u1),
                    last-used: current-time
                  })
                )
                true
              )
            ;; First time using this template
            (begin
              (map-set user-template-usage
                { user: sender, template-id: template-id }
                {
                  times-used: u1,
                  last-used: current-time,
                  feedback-positive: u0,
                  feedback-negative: u0
                }
              )
              true
            )
          )
          
          ;; Update global counter
          (var-set total-templates-used (+ (var-get total-templates-used) u1))
          
          ;; Initialize effectiveness tracking if needed
          (initialize-effectiveness-tracking sender template-id)
          
          (ok template-id)
        )
      (err err-not-found)
    )
  )
)

;; Record feedback on template usage
(define-public (record-feedback (template-id uint) (context-id uint) (was-successful bool))
  (let
    (
      (sender tx-sender)
    )
    ;; Verify template exists
    (match (map-get? templates { template-id: template-id })
      template
        (begin
          ;; Update user template usage feedback
          (unwrap! 
            (match (map-get? user-template-usage { user: sender, template-id: template-id })
              usage
                (ok (map-set user-template-usage
                  { user: sender, template-id: template-id }
                  (merge usage {
                    feedback-positive: (if was-successful
                      (+ (get feedback-positive usage) u1)
                      (get feedback-positive usage)),
                    feedback-negative: (if (not was-successful)
                      (+ (get feedback-negative usage) u1)
                      (get feedback-negative usage))
                  })
                ))
              (err err-not-found)
            )
            (err err-not-found)
          )
          
          ;; Update effectiveness tracking
          (update-effectiveness-tracking sender template-id was-successful)
          
          ;; Update template success rate
          (update-template-success-rate template-id)
          
          (ok true)
        )
      (err err-not-found)
    )
  )
)

;; Set user preferences
(define-public (set-user-preferences
    (preferred-tone (string-ascii 20))
    (preferred-formality uint))
  (let
    (
      (sender tx-sender)
    )
    (asserts! (and (>= preferred-formality u1) (<= preferred-formality u5)) err-invalid-input)
    
    (match (map-get? user-preferences { user: sender })
      prefs
        (begin
          (map-set user-preferences
            { user: sender }
            (merge prefs {
              preferred-tone: preferred-tone,
              preferred-formality: preferred-formality
            })
          )
          true
        )
      ;; Create new preferences
      (begin
        (map-set user-preferences
          { user: sender }
          {
            preferred-tone: preferred-tone,
            preferred-formality: preferred-formality,
            favorite-templates: (list),
            blocked-templates: (list)
          }
        )
        true
      )
    )
    
    (ok true)
  )
)

;; Private helper functions

;; Update category statistics
(define-private (update-category-stats (category uint))
  (match (map-get? category-stats { category: category })
    stats
      (begin
        (map-set category-stats
          { category: category }
          (merge stats {
            total-templates: (+ (get total-templates stats) u1)
          })
        )
        true
      )
    ;; Initialize category stats
    (begin
      (map-set category-stats
        { category: category }
        {
          total-templates: u1,
          total-usage: u0,
          average-success-rate: u0
        }
      )
      true
    )
  )
)

;; Initialize effectiveness tracking for a user-template pair
(define-private (initialize-effectiveness-tracking (user principal) (template-id uint))
  (match (map-get? template-effectiveness { template-id: template-id, user: user })
    existing true
    (begin
      (map-set template-effectiveness
        { template-id: template-id, user: user }
        {
          successful-uses: u0,
          failed-uses: u0,
          relationship-maintained: true,
          last-feedback: stacks-block-height
        }
      )
      true
    )
  )
)

;; Update effectiveness tracking
(define-private (update-effectiveness-tracking (user principal) (template-id uint) (was-successful bool))
  (match (map-get? template-effectiveness { template-id: template-id, user: user })
    effectiveness
      (map-set template-effectiveness
        { template-id: template-id, user: user }
        (merge effectiveness {
          successful-uses: (if was-successful
            (+ (get successful-uses effectiveness) u1)
            (get successful-uses effectiveness)),
          failed-uses: (if (not was-successful)
            (+ (get failed-uses effectiveness) u1)
            (get failed-uses effectiveness)),
          last-feedback: stacks-block-height
        })
      )
    false
  )
)

;; Update template success rate
(define-private (update-template-success-rate (template-id uint))
  (match (map-get? templates { template-id: template-id })
    template
      (let
        (
          (total-feedback (calculate-total-feedback template-id))
          (positive-feedback (calculate-positive-feedback template-id))
          (new-success-rate
            (if (> total-feedback u0)
              (/ (* positive-feedback u100) total-feedback)
              u50
            )
          )
        )
        (map-set templates
          { template-id: template-id }
          (merge template {
            success-rate: new-success-rate
          })
        )
        true
      )
    false
  )
)

;; Calculate total feedback for a template (simplified)
(define-private (calculate-total-feedback (template-id uint))
  ;; In a real implementation, this would aggregate feedback across all users
  ;; For simplicity, returning usage count as proxy
  (match (map-get? templates { template-id: template-id })
    template (get usage-count template)
    u0
  )
)

;; Calculate positive feedback for a template (simplified)
(define-private (calculate-positive-feedback (template-id uint))
  ;; In a real implementation, this would aggregate positive feedback
  ;; For simplicity, returning half of usage count
  (match (map-get? templates { template-id: template-id })
    template (/ (get usage-count template) u2)
    u0
  )
)

;; title: gracious-decline-template-kit
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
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

