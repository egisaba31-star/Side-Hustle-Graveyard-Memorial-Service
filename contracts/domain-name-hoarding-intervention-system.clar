;; Domain Name Hoarding Intervention System
;; Sends intervention alerts when unused domain renewals exceed your coffee budget

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var total-domains uint u0)
(define-data-var total-interventions uint u0)

;; Domain status types
(define-constant status-active u1)
(define-constant status-abandoned u2)
(define-constant status-warning u3)

;; Data Maps

;; Store domain information
(define-map domains
  { domain-id: uint }
  {
    owner: principal,
    domain-name: (string-ascii 256),
    annual-cost: uint,
    registration-date: uint,
    last-renewal-date: uint,
    status: uint,
    intervention-sent: bool
  }
)

;; Map domain names to IDs for uniqueness
(define-map domain-names
  { domain-name: (string-ascii 256) }
  { domain-id: uint }
)

;; Store user's coffee budget threshold
(define-map user-coffee-budget
  { user: principal }
  { monthly-budget: uint }
)

;; Track user's total domain spending
(define-map user-domain-spending
  { user: principal }
  {
    total-annual-cost: uint,
    domain-count: uint,
    intervention-count: uint
  }
)

;; Read-only functions

;; Get domain details by ID
(define-read-only (get-domain (domain-id uint))
  (map-get? domains { domain-id: domain-id })
)

;; Get domain ID by name
(define-read-only (get-domain-id (domain-name (string-ascii 256)))
  (map-get? domain-names { domain-name: domain-name })
)

;; Get user's coffee budget
(define-read-only (get-coffee-budget (user principal))
  (default-to { monthly-budget: u5000 }
    (map-get? user-coffee-budget { user: user })
  )
)

;; Get user's domain spending statistics
(define-read-only (get-user-spending (user principal))
  (default-to { total-annual-cost: u0, domain-count: u0, intervention-count: u0 }
    (map-get? user-domain-spending { user: user })
  )
)

;; Calculate monthly cost from annual cost
(define-read-only (calculate-monthly-cost (annual-cost uint))
  (/ annual-cost u12)
)

;; Check if user needs intervention
(define-read-only (needs-intervention (user principal))
  (let
    (
      (budget (get monthly-budget (get-coffee-budget user)))
      (spending (get-user-spending user))
      (monthly-domain-cost (calculate-monthly-cost (get total-annual-cost spending)))
    )
    (>= monthly-domain-cost budget)
  )
)

;; Get total number of domains
(define-read-only (get-total-domains)
  (var-get total-domains)
)

;; Get total interventions sent
(define-read-only (get-total-interventions)
  (var-get total-interventions)
)

;; Calculate intervention severity (percentage over budget)
(define-read-only (calculate-severity (user principal))
  (let
    (
      (budget (get monthly-budget (get-coffee-budget user)))
      (spending (get-user-spending user))
      (monthly-cost (calculate-monthly-cost (get total-annual-cost spending)))
    )
    (if (> budget u0)
      (ok (/ (* (- monthly-cost budget) u100) budget))
      (ok u0)
    )
  )
)

;; Public functions

;; Set user's coffee budget threshold
(define-public (set-coffee-budget (monthly-budget uint))
  (begin
    (asserts! (> monthly-budget u0) err-invalid-amount)
    (ok (map-set user-coffee-budget
      { user: tx-sender }
      { monthly-budget: monthly-budget }
    ))
  )
)

;; Register a new domain
(define-public (register-domain (domain-name (string-ascii 256)) (annual-cost uint))
  (let
    (
      (domain-id (+ (var-get total-domains) u1))
      (existing-domain (get-domain-id domain-name))
      (current-spending (get-user-spending tx-sender))
    )
    (asserts! (is-none existing-domain) err-already-exists)
    (asserts! (> annual-cost u0) err-invalid-amount)
    
    ;; Create domain entry
    (map-set domains
      { domain-id: domain-id }
      {
        owner: tx-sender,
        domain-name: domain-name,
        annual-cost: annual-cost,
        registration-date: stacks-block-height,
        last-renewal-date: stacks-block-height,
        status: status-active,
        intervention-sent: false
      }
    )
    
    ;; Map domain name to ID
    (map-set domain-names
      { domain-name: domain-name }
      { domain-id: domain-id }
    )
    
    ;; Update user spending
    (map-set user-domain-spending
      { user: tx-sender }
      {
        total-annual-cost: (+ (get total-annual-cost current-spending) annual-cost),
        domain-count: (+ (get domain-count current-spending) u1),
        intervention-count: (get intervention-count current-spending)
      }
    )
    
    ;; Increment total domains
    (var-set total-domains domain-id)
    
    (ok domain-id)
  )
)

;; Update domain status
(define-public (update-domain-status (domain-id uint) (new-status uint))
  (let
    (
      (domain (unwrap! (get-domain domain-id) err-not-found))
    )
    (asserts! (is-eq (get owner domain) tx-sender) err-unauthorized)
    (ok (map-set domains
      { domain-id: domain-id }
      (merge domain { status: new-status })
    ))
  )
)

;; Mark domain as abandoned
(define-public (abandon-domain (domain-id uint))
  (update-domain-status domain-id status-abandoned)
)

;; Renew domain
(define-public (renew-domain (domain-id uint))
  (let
    (
      (domain (unwrap! (get-domain domain-id) err-not-found))
    )
    (asserts! (is-eq (get owner domain) tx-sender) err-unauthorized)
    (ok (map-set domains
      { domain-id: domain-id }
      (merge domain { 
        last-renewal-date: stacks-block-height,
        status: status-active
      })
    ))
  )
)

;; Send intervention alert
(define-public (send-intervention (user principal))
  (let
    (
      (spending (get-user-spending user))
    )
    (asserts! (needs-intervention user) err-invalid-amount)
    
    ;; Update intervention count
    (map-set user-domain-spending
      { user: user }
      (merge spending { intervention-count: (+ (get intervention-count spending) u1) })
    )
    
    ;; Increment total interventions
    (var-set total-interventions (+ (var-get total-interventions) u1))
    
    (ok true)
  )
)

;; Get intervention message
(define-read-only (get-intervention-message (user principal))
  (let
    (
      (spending (get-user-spending user))
      (budget (get monthly-budget (get-coffee-budget user)))
      (monthly-cost (calculate-monthly-cost (get total-annual-cost spending)))
    )
    (if (needs-intervention user)
      (ok {
        needs-intervention: true,
        monthly-domain-cost: monthly-cost,
        coffee-budget: budget,
        overage: (- monthly-cost budget),
        domain-count: (get domain-count spending)
      })
      (ok {
        needs-intervention: false,
        monthly-domain-cost: monthly-cost,
        coffee-budget: budget,
        overage: u0,
        domain-count: (get domain-count spending)
      })
    )
  )
)

;; Initialize with default coffee budget for testing
(begin
  (map-set user-coffee-budget
    { user: contract-owner }
    { monthly-budget: u5000 }
  )
)

;; title: domain-name-hoarding-intervention-system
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

