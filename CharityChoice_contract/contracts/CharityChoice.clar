
;; title: CharityChoice
;; version: 1.0.0
;; summary: A voting system smart contract for charitable donation allocation
;; description: CharityChoice allows users to vote for their preferred charities from a curated list,
;;              enabling transparent and democratic allocation of charitable donations.

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-VOTING-CLOSED (err u103))
(define-constant ERR-INVALID-CHARITY (err u104))
(define-constant ERR-ALREADY-EXISTS (err u105))

;; data vars
(define-data-var voting-open bool true)
(define-data-var charity-counter uint u0)
(define-data-var total-votes uint u0)

;; data maps
;; Map charity ID to charity info
(define-map charities
    { charity-id: uint }
    {
        name: (string-ascii 50),
        description: (string-ascii 200),
        votes: uint,
        active: bool
    }
)

;; Map user address to whether they have voted
(define-map user-votes
    { voter: principal }
    { charity-id: uint, voted: bool }
)

;; Map charity name to charity ID for lookup
(define-map charity-name-to-id
    { name: (string-ascii 50) }
    { charity-id: uint }
)

;; public functions

;; Add a new charity (owner only)
(define-public (add-charity (name (string-ascii 50)) (description (string-ascii 200)))
    (let
        (
            (new-id (+ (var-get charity-counter) u1))
        )
        ;; Check if caller is owner
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        
        ;; Check if charity name already exists
        (asserts! (is-none (map-get? charity-name-to-id { name: name })) ERR-ALREADY-EXISTS)
        
        ;; Add charity
        (map-set charities
            { charity-id: new-id }
            {
                name: name,
                description: description,
                votes: u0,
                active: true
            }
        )
        
        ;; Add name-to-id mapping
        (map-set charity-name-to-id
            { name: name }
            { charity-id: new-id }
        )
        
        ;; Update counter
        (var-set charity-counter new-id)
        
        (ok new-id)
    )
)

;; Vote for a charity
(define-public (vote-for-charity (charity-id uint))
    (let
        (
            (charity (unwrap! (map-get? charities { charity-id: charity-id }) ERR-NOT-FOUND))
            (user-vote (map-get? user-votes { voter: tx-sender }))
        )
        ;; Check if voting is open
        (asserts! (var-get voting-open) ERR-VOTING-CLOSED)
        
        ;; Check if charity is active
        (asserts! (get active charity) ERR-INVALID-CHARITY)
        
        ;; Check if user has already voted
        (asserts! (is-none user-vote) ERR-ALREADY-VOTED)
        
        ;; Record the vote
        (map-set user-votes
            { voter: tx-sender }
            { charity-id: charity-id, voted: true }
        )
        
        ;; Update charity vote count
        (map-set charities
            { charity-id: charity-id }
            (merge charity { votes: (+ (get votes charity) u1) })
        )
        
        ;; Update total votes
        (var-set total-votes (+ (var-get total-votes) u1))
        
        (ok true)
    )
)

;; Toggle voting status (owner only)
(define-public (toggle-voting)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (var-set voting-open (not (var-get voting-open)))
        (ok (var-get voting-open))
    )
)

;; Deactivate a charity (owner only)
(define-public (deactivate-charity (charity-id uint))
    (let
        (
            (charity (unwrap! (map-get? charities { charity-id: charity-id }) ERR-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        
        (map-set charities
            { charity-id: charity-id }
            (merge charity { active: false })
        )
        
        (ok true)
    )
)

;; read only functions

;; Get charity information by ID
(define-read-only (get-charity (charity-id uint))
    (map-get? charities { charity-id: charity-id })
)

;; Get charity ID by name
(define-read-only (get-charity-id-by-name (name (string-ascii 50)))
    (map-get? charity-name-to-id { name: name })
)

;; Check if user has voted
(define-read-only (has-user-voted (voter principal))
    (match (map-get? user-votes { voter: voter })
        vote-info (get voted vote-info)
        false
    )
)

;; Get user's vote
(define-read-only (get-user-vote (voter principal))
    (map-get? user-votes { voter: voter })
)

;; Check if voting is open
(define-read-only (is-voting-open)
    (var-get voting-open)
)

;; Get total number of charities
(define-read-only (get-charity-count)
    (var-get charity-counter)
)

;; Get total votes cast
(define-read-only (get-total-votes)
    (var-get total-votes)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    CONTRACT-OWNER
)

;; Get voting results summary
(define-read-only (get-voting-summary)
    {
        total-votes: (var-get total-votes),
        total-charities: (var-get charity-counter),
        voting-open: (var-get voting-open)
    }
)

;; private functions
;;

