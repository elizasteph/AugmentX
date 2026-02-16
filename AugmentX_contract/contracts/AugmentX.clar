;; title: AugmentX
;; version: 1.0.0
;; summary: Human augmentation and transhumanist technology sector exposure platform
;; description: A decentralized platform for tracking, investing in, and managing human augmentation technologies

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-tech-not-active (err u106))

;; data vars
;;
(define-data-var total-technologies uint u0)
(define-data-var total-investments uint u0)
(define-data-var platform-fee-percentage uint u2) ;; 2% platform fee

;; data maps
;;

;; Technology registration map
(define-map technologies
    { tech-id: uint }
    {
        name: (string-ascii 100),
        category: (string-ascii 50),
        description: (string-ascii 500),
        creator: principal,
        total-raised: uint,
        target-amount: uint,
        active: bool,
        created-at: uint
    }
)

;; User investments tracking
(define-map investments
    { investor: principal, tech-id: uint }
    {
        amount: uint,
        invested-at: uint
    }
)

;; User reputation scores
(define-map reputation-scores
    { user: principal }
    {
        score: uint,
        contributions: uint
    }
)

;; Technology categories tracking
(define-map category-counts
    { category: (string-ascii 50) }
    { count: uint }
)

;; public functions
;;

;; Register a new augmentation technology
(define-public (register-technology (name (string-ascii 100))
                                    (category (string-ascii 50))
                                    (description (string-ascii 500))
                                    (target-amount uint))
    (let
        (
            (tech-id (+ (var-get total-technologies) u1))
        )
        (asserts! (> target-amount u0) err-invalid-amount)

        ;; Create new technology entry
        (map-set technologies
            { tech-id: tech-id }
            {
                name: name,
                category: category,
                description: description,
                creator: tx-sender,
                total-raised: u0,
                target-amount: target-amount,
                active: true,
                created-at: stacks-block-height
            }
        )

        ;; Update category count
        (update-category-count category)

        ;; Update total technologies
        (var-set total-technologies tech-id)

        ;; Update creator reputation
        (update-reputation tx-sender u10)

        (ok tech-id)
    )
)

;; Invest in an augmentation technology
(define-public (invest-in-technology (tech-id uint) (amount uint))
    (let
        (
            (tech (unwrap! (map-get? technologies { tech-id: tech-id }) err-not-found))
            (current-investment (default-to { amount: u0, invested-at: u0 }
                                (map-get? investments { investor: tx-sender, tech-id: tech-id })))
        )
        (asserts! (get active tech) err-tech-not-active)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update investment record
        (map-set investments
            { investor: tx-sender, tech-id: tech-id }
            {
                amount: (+ (get amount current-investment) amount),
                invested-at: stacks-block-height
            }
        )

        ;; Update technology total raised
        (map-set technologies
            { tech-id: tech-id }
            (merge tech { total-raised: (+ (get total-raised tech) amount) })
        )

        ;; Update total investments counter
        (var-set total-investments (+ (var-get total-investments) u1))

        ;; Update investor reputation
        (update-reputation tx-sender u5)

        (ok true)
    )
)

;; Toggle technology active status (creator only)
(define-public (toggle-technology-status (tech-id uint))
    (let
        (
            (tech (unwrap! (map-get? technologies { tech-id: tech-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator tech)) err-unauthorized)

        (map-set technologies
            { tech-id: tech-id }
            (merge tech { active: (not (get active tech)) })
        )

        (ok true)
    )
)

;; Update platform fee (owner only)
(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u10) err-invalid-amount) ;; Max 10% fee
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

;; read only functions
;;

;; Get technology details
(define-read-only (get-technology (tech-id uint))
    (map-get? technologies { tech-id: tech-id })
)

;; Get user investment in a specific technology
(define-read-only (get-investment (investor principal) (tech-id uint))
    (map-get? investments { investor: investor, tech-id: tech-id })
)

;; Get user reputation score
(define-read-only (get-reputation (user principal))
    (default-to { score: u0, contributions: u0 }
        (map-get? reputation-scores { user: user })
    )
)

;; Get total technologies registered
(define-read-only (get-total-technologies)
    (ok (var-get total-technologies))
)

;; Get total investments made
(define-read-only (get-total-investments)
    (ok (var-get total-investments))
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
    (ok (var-get platform-fee-percentage))
)

;; Get category count
(define-read-only (get-category-count (category (string-ascii 50)))
    (default-to { count: u0 }
        (map-get? category-counts { category: category })
    )
)

;; Check if technology has reached target
(define-read-only (has-reached-target (tech-id uint))
    (match (map-get? technologies { tech-id: tech-id })
        tech (ok (>= (get total-raised tech) (get target-amount tech)))
        err-not-found
    )
)

;; Calculate funding percentage
(define-read-only (get-funding-percentage (tech-id uint))
    (match (map-get? technologies { tech-id: tech-id })
        tech
            (if (> (get target-amount tech) u0)
                (ok (/ (* (get total-raised tech) u100) (get target-amount tech)))
                (ok u0)
            )
        err-not-found
    )
)

;; private functions
;;

;; Update user reputation
(define-private (update-reputation (user principal) (points uint))
    (let
        (
            (current-rep (default-to { score: u0, contributions: u0 }
                         (map-get? reputation-scores { user: user })))
        )
        (map-set reputation-scores
            { user: user }
            {
                score: (+ (get score current-rep) points),
                contributions: (+ (get contributions current-rep) u1)
            }
        )
    )
)

;; Update category count
(define-private (update-category-count (category (string-ascii 50)))
    (let
        (
            (current-count (default-to { count: u0 }
                           (map-get? category-counts { category: category })))
        )
        (map-set category-counts
            { category: category }
            { count: (+ (get count current-count) u1) }
        )
    )
)
