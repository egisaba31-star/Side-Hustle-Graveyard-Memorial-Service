;; Tutorial Hell Escape Velocity Meter
;; Measures how many courses you've started versus projects you've actually shipped

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-data (err u203))
(define-constant err-unauthorized (err u204))

;; Escape velocity threshold (percentage of projects shipped vs tutorials)
(define-constant escape-velocity-threshold u50)

;; Tutorial status
(define-constant status-started u1)
(define-constant status-in-progress u2)
(define-constant status-completed u3)
(define-constant status-abandoned u4)

;; Project status
(define-constant project-status-planning u1)
(define-constant project-status-development u2)
(define-constant project-status-shipped u3)
(define-constant project-status-maintained u4)

;; Data Variables
(define-data-var total-tutorials uint u0)
(define-data-var total-projects uint u0)
(define-data-var total-users uint u0)

;; Data Maps

;; Store tutorial information
(define-map tutorials
  { tutorial-id: uint }
  {
    owner: principal,
    title: (string-utf8 256),
    cost: uint,
    start-date: uint,
    completion-date: (optional uint),
    status: uint,
    progress-percentage: uint
  }
)

;; Store project information
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    title: (string-utf8 256),
    repository-url: (optional (string-ascii 256)),
    start-date: uint,
    ship-date: (optional uint),
    status: uint,
    based-on-tutorial: bool
  }
)

;; Track user statistics
(define-map user-stats
  { user: principal }
  {
    tutorials-started: uint,
    tutorials-completed: uint,
    tutorials-abandoned: uint,
    projects-started: uint,
    projects-shipped: uint,
    total-tutorial-cost: uint,
    escape-velocity-achieved: bool,
    last-ship-date: (optional uint)
  }
)

;; Map user tutorials
(define-map user-tutorial-ids
  { user: principal, index: uint }
  { tutorial-id: uint }
)

;; Map user projects
(define-map user-project-ids
  { user: principal, index: uint }
  { project-id: uint }
)

;; Read-only functions

;; Get tutorial details
(define-read-only (get-tutorial (tutorial-id uint))
  (map-get? tutorials { tutorial-id: tutorial-id })
)

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (default-to {
    tutorials-started: u0,
    tutorials-completed: u0,
    tutorials-abandoned: u0,
    projects-started: u0,
    projects-shipped: u0,
    total-tutorial-cost: u0,
    escape-velocity-achieved: false,
    last-ship-date: none
  }
  (map-get? user-stats { user: user }))
)

;; Calculate escape velocity percentage
(define-read-only (calculate-escape-velocity (user principal))
  (let
    (
      (stats (get-user-stats user))
      (tutorial-count (get tutorials-started stats))
      (shipped (get projects-shipped stats))
    )
    (if (> tutorial-count u0)
      (ok (/ (* shipped u100) tutorial-count))
      (ok u0)
    )
  )
)

;; Check if user has achieved escape velocity
(define-read-only (has-escape-velocity (user principal))
  (let
    (
      (velocity-result (unwrap-panic (calculate-escape-velocity user)))
    )
    (>= velocity-result escape-velocity-threshold)
  )
)

;; Calculate tutorial completion rate
(define-read-only (get-completion-rate (user principal))
  (let
    (
      (stats (get-user-stats user))
      (started (get tutorials-started stats))
      (completed (get tutorials-completed stats))
    )
    (if (> started u0)
      (ok (/ (* completed u100) started))
      (ok u0)
    )
  )
)

;; Calculate productivity score
(define-read-only (calculate-productivity-score (user principal))
  (let
    (
      (stats (get-user-stats user))
      (tutorial-count (get tutorials-started stats))
      (shipped (get projects-shipped stats))
      (completed (get tutorials-completed stats))
    )
    (if (> tutorial-count u0)
      (ok (/ (* (+ shipped completed) u100) (* tutorial-count u2)))
      (ok u0)
    )
  )
)

;; Get total spending on tutorials
(define-read-only (get-tutorial-spending (user principal))
  (get total-tutorial-cost (get-user-stats user))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-tutorials: (var-get total-tutorials),
    total-projects: (var-get total-projects),
    total-users: (var-get total-users)
  })
)

;; Public functions

;; Add a new tutorial
(define-public (add-tutorial (title (string-utf8 256)) (cost uint))
  (let
    (
      (tutorial-id (+ (var-get total-tutorials) u1))
      (current-stats (get-user-stats tx-sender))
    )
    ;; Create tutorial entry
    (map-set tutorials
      { tutorial-id: tutorial-id }
      {
        owner: tx-sender,
        title: title,
        cost: cost,
        start-date: stacks-block-height,
        completion-date: none,
        status: status-started,
        progress-percentage: u0
      }
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: tx-sender }
      (merge current-stats {
        tutorials-started: (+ (get tutorials-started current-stats) u1),
        total-tutorial-cost: (+ (get total-tutorial-cost current-stats) cost)
      })
    )
    
    ;; Map tutorial to user
    (map-set user-tutorial-ids
      { user: tx-sender, index: (get tutorials-started current-stats) }
      { tutorial-id: tutorial-id }
    )
    
    ;; Increment total tutorials
    (var-set total-tutorials tutorial-id)
    
    (ok tutorial-id)
  )
)

;; Update tutorial progress
(define-public (update-tutorial-progress (tutorial-id uint) (progress uint))
  (let
    (
      (tutorial (unwrap! (get-tutorial tutorial-id) err-not-found))
    )
    (asserts! (is-eq (get owner tutorial) tx-sender) err-unauthorized)
    (asserts! (<= progress u100) err-invalid-data)
    
    (ok (map-set tutorials
      { tutorial-id: tutorial-id }
      (merge tutorial { 
        progress-percentage: progress,
        status: (if (is-eq progress u100) status-completed status-in-progress)
      })
    ))
  )
)

;; Complete tutorial
(define-public (complete-tutorial (tutorial-id uint))
  (let
    (
      (tutorial (unwrap! (get-tutorial tutorial-id) err-not-found))
      (current-stats (get-user-stats tx-sender))
    )
    (asserts! (is-eq (get owner tutorial) tx-sender) err-unauthorized)
    
    ;; Update tutorial
    (map-set tutorials
      { tutorial-id: tutorial-id }
      (merge tutorial {
        completion-date: (some stacks-block-height),
        status: status-completed,
        progress-percentage: u100
      })
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: tx-sender }
      (merge current-stats {
        tutorials-completed: (+ (get tutorials-completed current-stats) u1)
      })
    )
    
    (ok true)
  )
)

;; Abandon tutorial
(define-public (abandon-tutorial (tutorial-id uint))
  (let
    (
      (tutorial (unwrap! (get-tutorial tutorial-id) err-not-found))
      (current-stats (get-user-stats tx-sender))
    )
    (asserts! (is-eq (get owner tutorial) tx-sender) err-unauthorized)
    
    ;; Update tutorial
    (map-set tutorials
      { tutorial-id: tutorial-id }
      (merge tutorial { status: status-abandoned })
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: tx-sender }
      (merge current-stats {
        tutorials-abandoned: (+ (get tutorials-abandoned current-stats) u1)
      })
    )
    
    (ok true)
  )
)

;; Ship a project
(define-public (ship-project (title (string-utf8 256)) (repository-url (string-ascii 256)))
  (let
    (
      (project-id (+ (var-get total-projects) u1))
      (current-stats (get-user-stats tx-sender))
    )
    ;; Create project entry
    (map-set projects
      { project-id: project-id }
      {
        owner: tx-sender,
        title: title,
        repository-url: (some repository-url),
        start-date: stacks-block-height,
        ship-date: (some stacks-block-height),
        status: project-status-shipped,
        based-on-tutorial: false
      }
    )
    
    ;; Update user stats
    (let
      (
        (new-shipped (+ (get projects-shipped current-stats) u1))
        (new-stats (merge current-stats {
          projects-started: (+ (get projects-started current-stats) u1),
          projects-shipped: new-shipped,
          last-ship-date: (some stacks-block-height)
        }))
      )
      (map-set user-stats
        { user: tx-sender }
        (merge new-stats {
          escape-velocity-achieved: (has-escape-velocity tx-sender)
        })
      )
    )
    
    ;; Map project to user
    (map-set user-project-ids
      { user: tx-sender, index: (get projects-started current-stats) }
      { project-id: project-id }
    )
    
    ;; Increment total projects
    (var-set total-projects project-id)
    
    (ok project-id)
  )
)

;; Start a project
(define-public (start-project (title (string-utf8 256)) (based-on-tutorial bool))
  (let
    (
      (project-id (+ (var-get total-projects) u1))
      (current-stats (get-user-stats tx-sender))
    )
    ;; Create project entry
    (map-set projects
      { project-id: project-id }
      {
        owner: tx-sender,
        title: title,
        repository-url: none,
        start-date: stacks-block-height,
        ship-date: none,
        status: project-status-planning,
        based-on-tutorial: based-on-tutorial
      }
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: tx-sender }
      (merge current-stats {
        projects-started: (+ (get projects-started current-stats) u1)
      })
    )
    
    ;; Map project to user
    (map-set user-project-ids
      { user: tx-sender, index: (get projects-started current-stats) }
      { project-id: project-id }
    )
    
    ;; Increment total projects
    (var-set total-projects project-id)
    
    (ok project-id)
  )
)

;; Get encouragement message based on stats
(define-read-only (get-encouragement (user principal))
  (let
    (
      (velocity (unwrap-panic (calculate-escape-velocity user)))
      (stats (get-user-stats user))
    )
    (if (>= velocity escape-velocity-threshold)
      (ok "Congratulations! You've achieved escape velocity from tutorial hell!")
      (if (> (get projects-shipped stats) u0)
        (ok "Keep shipping! You're making progress!")
        (ok "Time to build something! Your tutorials are waiting to be applied.")
      )
    )
  )
)

;; Initialize contract
(begin
  (var-set total-tutorials u0)
  (var-set total-projects u0)
  (var-set total-users u0)
)

;; title: tutorial-hell-escape-velocity-meter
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

