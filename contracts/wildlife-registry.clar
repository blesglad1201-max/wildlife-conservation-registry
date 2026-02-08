;; title: wildlife-registry
;; version: 1.0.0
;; summary: Blockchain-based transparent registry for tracking endangered species and conservation projects
;; description: This contract manages endangered species records, conservation projects, population observations, and funding tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-project-inactive (err u106))
(define-constant err-insufficient-funds (err u107))

;; Conservation status levels
(define-constant status-extinct u0)
(define-constant status-extinct-wild u1)
(define-constant status-critically-endangered u2)
(define-constant status-endangered u3)
(define-constant status-vulnerable u4)
(define-constant status-near-threatened u5)
(define-constant status-least-concern u6)

;; Project status levels
(define-constant project-planning u0)
(define-constant project-active u1)
(define-constant project-completed u2)
(define-constant project-suspended u3)

;; User roles
(define-constant role-admin u1)
(define-constant role-conservationist u2)
(define-constant role-observer u3)
(define-constant role-contributor u4)

;; Data Variables
(define-data-var species-counter uint u0)
(define-data-var project-counter uint u0)
(define-data-var observation-counter uint u0)
(define-data-var total-funding uint u0)

;; Data Maps

;; User roles and permissions
(define-map user-roles principal uint)

;; Species records
(define-map species-registry
  uint
  {
    scientific-name: (string-ascii 100),
    common-name: (string-ascii 100),
    conservation-status: uint,
    estimated-population: uint,
    habitat-region: (string-ascii 100),
    registered-by: principal,
    registered-at: uint,
    last-updated: uint,
    active: bool
  }
)

;; Conservation projects
(define-map conservation-projects
  uint
  {
    species-id: uint,
    project-name: (string-ascii 100),
    description: (string-ascii 500),
    location: (string-ascii 100),
    lead-organization: (string-ascii 100),
    start-block: uint,
    end-block: uint,
    funding-goal: uint,
    funding-received: uint,
    status: uint,
    created-by: principal,
    created-at: uint
  }
)

;; Population observations
(define-map population-observations
  uint
  {
    species-id: uint,
    observed-count: uint,
    observation-location: (string-ascii 100),
    health-status: (string-ascii 50),
    environmental-notes: (string-ascii 300),
    observer: principal,
    observation-block: uint
  }
)

;; Project contributions tracking
(define-map project-contributions
  { project-id: uint, contributor: principal }
  { amount: uint, contribution-block: uint }
)

;; Species observation count tracking
(define-map species-observation-count uint uint)

;; Private Functions

(define-private (is-admin (user principal))
  (is-eq (default-to u0 (map-get? user-roles user)) role-admin)
)

(define-private (is-conservationist (user principal))
  (or 
    (is-eq (default-to u0 (map-get? user-roles user)) role-conservationist)
    (is-admin user)
  )
)

(define-private (is-observer (user principal))
  (or
    (is-eq (default-to u0 (map-get? user-roles user)) role-observer)
    (is-conservationist user)
  )
)

(define-private (valid-conservation-status (status uint))
  (and (>= status status-extinct) (<= status status-least-concern))
)

(define-private (valid-project-status (status uint))
  (and (>= status project-planning) (<= status project-suspended))
)

;; Public Functions

;; Initialize admin role for contract owner
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set user-roles contract-owner role-admin))
  )
)

;; Grant user role
(define-public (grant-role (user principal) (role uint))
  (begin
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (and (>= role role-admin) (<= role role-contributor)) err-invalid-input)
    (ok (map-set user-roles user role))
  )
)

;; Register a new endangered species
(define-public (register-species 
    (scientific-name (string-ascii 100))
    (common-name (string-ascii 100))
    (conservation-status uint)
    (estimated-population uint)
    (habitat-region (string-ascii 100))
  )
  (let
    (
      (new-species-id (+ (var-get species-counter) u1))
    )
    (asserts! (is-conservationist tx-sender) err-unauthorized)
    (asserts! (valid-conservation-status conservation-status) err-invalid-status)
    (asserts! (> (len scientific-name) u0) err-invalid-input)
    (asserts! (> (len common-name) u0) err-invalid-input)
    
    (map-set species-registry new-species-id
      {
        scientific-name: scientific-name,
        common-name: common-name,
        conservation-status: conservation-status,
        estimated-population: estimated-population,
        habitat-region: habitat-region,
        registered-by: tx-sender,
        registered-at: stacks-block-height,
        last-updated: stacks-block-height,
        active: true
      }
    )
    (var-set species-counter new-species-id)
    (ok new-species-id)
  )
)

;; Update species information
(define-public (update-species-status
    (species-id uint)
    (new-status uint)
    (new-population uint)
  )
  (let
    (
      (species-data (unwrap! (map-get? species-registry species-id) err-not-found))
    )
    (asserts! (is-conservationist tx-sender) err-unauthorized)
    (asserts! (valid-conservation-status new-status) err-invalid-status)
    
    (ok (map-set species-registry species-id
      (merge species-data {
        conservation-status: new-status,
        estimated-population: new-population,
        last-updated: stacks-block-height
      })
    ))
  )
)

;; Create a conservation project
(define-public (create-conservation-project
    (species-id uint)
    (project-name (string-ascii 100))
    (description (string-ascii 500))
    (location (string-ascii 100))
    (lead-organization (string-ascii 100))
    (duration-blocks uint)
    (funding-goal uint)
  )
  (let
    (
      (new-project-id (+ (var-get project-counter) u1))
      (species-data (unwrap! (map-get? species-registry species-id) err-not-found))
    )
    (asserts! (is-conservationist tx-sender) err-unauthorized)
    (asserts! (> (len project-name) u0) err-invalid-input)
    (asserts! (> duration-blocks u0) err-invalid-input)
    (asserts! (get active species-data) err-not-found)
    
    (map-set conservation-projects new-project-id
      {
        species-id: species-id,
        project-name: project-name,
        description: description,
        location: location,
        lead-organization: lead-organization,
        start-block: stacks-block-height,
        end-block: (+ stacks-block-height duration-blocks),
        funding-goal: funding-goal,
        funding-received: u0,
        status: project-active,
        created-by: tx-sender,
        created-at: stacks-block-height
      }
    )
    (var-set project-counter new-project-id)
    (ok new-project-id)
  )
)

;; Update project status
(define-public (update-project-status
    (project-id uint)
    (new-status uint)
  )
  (let
    (
      (project-data (unwrap! (map-get? conservation-projects project-id) err-not-found))
    )
    (asserts! (is-conservationist tx-sender) err-unauthorized)
    (asserts! (valid-project-status new-status) err-invalid-status)
    
    (ok (map-set conservation-projects project-id
      (merge project-data { status: new-status })
    ))
  )
)

;; Record a population observation
(define-public (record-observation
    (species-id uint)
    (observed-count uint)
    (observation-location (string-ascii 100))
    (health-status (string-ascii 50))
    (environmental-notes (string-ascii 300))
  )
  (let
    (
      (new-observation-id (+ (var-get observation-counter) u1))
      (species-data (unwrap! (map-get? species-registry species-id) err-not-found))
      (current-obs-count (default-to u0 (map-get? species-observation-count species-id)))
    )
    (asserts! (is-observer tx-sender) err-unauthorized)
    (asserts! (get active species-data) err-not-found)
    (asserts! (> (len observation-location) u0) err-invalid-input)
    
    (map-set population-observations new-observation-id
      {
        species-id: species-id,
        observed-count: observed-count,
        observation-location: observation-location,
        health-status: health-status,
        environmental-notes: environmental-notes,
        observer: tx-sender,
        observation-block: stacks-block-height
      }
    )
    (map-set species-observation-count species-id (+ current-obs-count u1))
    (var-set observation-counter new-observation-id)
    (ok new-observation-id)
  )
)

;; Contribute to a conservation project
(define-public (contribute-to-project
    (project-id uint)
    (amount uint)
  )
  (let
    (
      (project-data (unwrap! (map-get? conservation-projects project-id) err-not-found))
      (current-contribution (default-to 
        { amount: u0, contribution-block: u0 }
        (map-get? project-contributions { project-id: project-id, contributor: tx-sender })
      ))
    )
    (asserts! (> amount u0) err-invalid-input)
    (asserts! (is-eq (get status project-data) project-active) err-project-inactive)
    
    (map-set project-contributions
      { project-id: project-id, contributor: tx-sender }
      { 
        amount: (+ (get amount current-contribution) amount),
        contribution-block: stacks-block-height
      }
    )
    (map-set conservation-projects project-id
      (merge project-data {
        funding-received: (+ (get funding-received project-data) amount)
      })
    )
    (var-set total-funding (+ (var-get total-funding) amount))
    (ok true)
  )
)

;; Deactivate a species record
(define-public (deactivate-species (species-id uint))
  (let
    (
      (species-data (unwrap! (map-get? species-registry species-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (ok (map-set species-registry species-id
      (merge species-data { active: false, last-updated: stacks-block-height })
    ))
  )
)

;; Read-Only Functions

;; Get species information
(define-read-only (get-species-info (species-id uint))
  (ok (map-get? species-registry species-id))
)

;; Get project information
(define-read-only (get-project-info (project-id uint))
  (ok (map-get? conservation-projects project-id))
)

;; Get observation information
(define-read-only (get-observation-info (observation-id uint))
  (ok (map-get? population-observations observation-id))
)

;; Get user role
(define-read-only (get-user-role (user principal))
  (ok (map-get? user-roles user))
)

;; Get contribution for a project
(define-read-only (get-project-contribution (project-id uint) (contributor principal))
  (ok (map-get? project-contributions { project-id: project-id, contributor: contributor }))
)

;; Get total species count
(define-read-only (get-total-species)
  (ok (var-get species-counter))
)

;; Get total projects count
(define-read-only (get-total-projects)
  (ok (var-get project-counter))
)

;; Get total observations count
(define-read-only (get-total-observations)
  (ok (var-get observation-counter))
)

;; Get species observation count
(define-read-only (get-species-observation-count (species-id uint))
  (ok (default-to u0 (map-get? species-observation-count species-id)))
)

;; Get total funding raised
(define-read-only (get-total-funding)
  (ok (var-get total-funding))
)

;; Check if user is admin
(define-read-only (check-is-admin (user principal))
  (ok (is-admin user))
)

;; Check if user is conservationist
(define-read-only (check-is-conservationist (user principal))
  (ok (is-conservationist user))
)

;; Check if user is observer
(define-read-only (check-is-observer (user principal))
  (ok (is-observer user))
)

