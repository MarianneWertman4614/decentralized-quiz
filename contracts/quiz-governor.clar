;; Quiz Governor Contract
;; Governance logic and proposal lifecycle for quiz

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-proposal-not-active (err u104))
(define-constant err-proposal-not-ended (err u105))
(define-constant err-quorum-not-met (err u106))
(define-constant err-already-executed (err u107))
(define-constant err-invalid-amount (err u108))
(define-constant err-below-threshold (err u109))

;; Data Variables
(define-data-var proposal-count uint u0)
(define-data-var voting-period uint u1440) ;; ~10 days in blocks
(define-data-var quorum-percentage uint u2000) ;; 20% in basis points
(define-data-var approval-threshold uint u5000) ;; 50% in basis points
(define-data-var min-proposal-stake uint u1000000) ;; Minimum STX to create proposal
(define-data-var total-voting-power uint u10000000) ;; Total voting power in system

;; Data Maps
(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    start-block: uint,
    end-block: uint,
    yes-votes: uint,
    no-votes: uint,
    total-votes: uint,
    executed: bool,
    cancelled: bool,
    stake: uint
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  {
    vote-weight: uint,
    vote-type: bool,
    voted-at: uint
  }
)

(define-map voter-power
  principal
  uint
)

(define-map proposal-votes-cast
  { proposal-id: uint, voter: principal }
  bool
)

;; Private Functions
(define-private (is-proposal-active (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
      (and
        (>= stacks-block-height (get start-block proposal))
        (<= stacks-block-height (get end-block proposal))
        (not (get cancelled proposal))
        (not (get executed proposal))
      )
    false
  )
)

(define-private (is-proposal-ended (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
      (> stacks-block-height (get end-block proposal))
    false
  )
)

(define-private (calculate-quorum (total-votes uint))
  (>= (* total-votes u10000) (* (var-get total-voting-power) (var-get quorum-percentage)))
)

(define-private (is-approved (yes-votes uint) (total-votes uint))
  (>= (* yes-votes u10000) (* total-votes (var-get approval-threshold)))
)

;; Read-only Functions
(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals proposal-id))
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

(define-read-only (get-voter-power (voter principal))
  (ok (default-to u0 (map-get? voter-power voter)))
)

(define-read-only (get-proposal-count)
  (ok (var-get proposal-count))
)

(define-read-only (get-governance-params)
  (ok {
    voting-period: (var-get voting-period),
    quorum-percentage: (var-get quorum-percentage),
    approval-threshold: (var-get approval-threshold),
    min-proposal-stake: (var-get min-proposal-stake),
    total-voting-power: (var-get total-voting-power)
  })
)

(define-read-only (check-proposal-status (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
      (ok {
        active: (is-proposal-active proposal-id),
        ended: (is-proposal-ended proposal-id),
        quorum-met: (calculate-quorum (get total-votes proposal)),
        approved: (is-approved (get yes-votes proposal) (get total-votes proposal)),
        executed: (get executed proposal),
        cancelled: (get cancelled proposal)
      })
    err-not-found
  )
)

(define-read-only (has-voted (proposal-id uint) (voter principal))
  (ok (default-to false (map-get? proposal-votes-cast { proposal-id: proposal-id, voter: voter })))
)

;; Public Functions - Admin

;; Set voting period
(define-public (set-voting-period (new-period uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-period u0) err-invalid-amount)
    (var-set voting-period new-period)
    (ok true)
  )
)

;; Set quorum percentage
(define-public (set-quorum-percentage (new-quorum uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-quorum u10000) err-invalid-amount)
    (var-set quorum-percentage new-quorum)
    (ok true)
  )
)

;; Set approval threshold
(define-public (set-approval-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-threshold u10000) err-invalid-amount)
    (var-set approval-threshold new-threshold)
    (ok true)
  )
)

;; Set minimum proposal stake
(define-public (set-min-proposal-stake (new-stake uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set min-proposal-stake new-stake)
    (ok true)
  )
)

;; Set voter power
(define-public (set-voter-power (voter principal) (power uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set voter-power voter power)
    (ok true)
  )
)

;; Update total voting power
(define-public (set-total-voting-power (new-total uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-total u0) err-invalid-amount)
    (var-set total-voting-power new-total)
    (ok true)
  )
)

;; Public Functions - Governance

;; Create a new proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (proposal-id (+ (var-get proposal-count) u1))
      (start-block stacks-block-height)
      (end-block (+ stacks-block-height (var-get voting-period)))
      (stake-amount (var-get min-proposal-stake))
    )
    (asserts! (> stake-amount u0) err-invalid-amount)
    
    ;; Transfer stake to contract
    (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))
    
    (map-set proposals proposal-id
      {
        proposer: tx-sender,
        title: title,
        description: description,
        start-block: start-block,
        end-block: end-block,
        yes-votes: u0,
        no-votes: u0,
        total-votes: u0,
        executed: false,
        cancelled: false,
        stake: stake-amount
      }
    )
    (var-set proposal-count proposal-id)
    (ok proposal-id)
  )
)

;; Cast a vote on a proposal
(define-public (cast-vote (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (voter-weight (default-to u0 (map-get? voter-power tx-sender)))
    )
    (asserts! (is-proposal-active proposal-id) err-proposal-not-active)
    (asserts! (> voter-weight u0) err-unauthorized)
    (asserts! (is-none (map-get? proposal-votes-cast { proposal-id: proposal-id, voter: tx-sender })) err-already-voted)
    
    ;; Record vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      {
        vote-weight: voter-weight,
        vote-type: vote-for,
        voted-at: stacks-block-height
      }
    )
    
    ;; Mark as voted
    (map-set proposal-votes-cast { proposal-id: proposal-id, voter: tx-sender } true)
    
    ;; Update proposal vote counts
    (map-set proposals proposal-id
      (merge proposal
        {
          yes-votes: (if vote-for (+ (get yes-votes proposal) voter-weight) (get yes-votes proposal)),
          no-votes: (if vote-for (get no-votes proposal) (+ (get no-votes proposal) voter-weight)),
          total-votes: (+ (get total-votes proposal) voter-weight)
        }
      )
    )
    (ok true)
  )
)

;; Execute a passed proposal
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
    )
    (asserts! (is-proposal-ended proposal-id) err-proposal-not-ended)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (not (get cancelled proposal)) err-proposal-not-active)
    (asserts! (calculate-quorum (get total-votes proposal)) err-quorum-not-met)
    (asserts! (is-approved (get yes-votes proposal) (get total-votes proposal)) err-below-threshold)
    
    ;; Return stake to proposer
    (try! (as-contract (stx-transfer? (get stake proposal) tx-sender (get proposer proposal))))
    
    ;; Mark as executed
    (map-set proposals proposal-id
      (merge proposal { executed: true })
    )
    (ok true)
  )
)

;; Cancel a proposal (only by proposer before voting ends)
(define-public (cancel-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)
    (asserts! (is-proposal-active proposal-id) err-proposal-not-active)
    (asserts! (not (get executed proposal)) err-already-executed)
    
    ;; Return stake to proposer
    (try! (as-contract (stx-transfer? (get stake proposal) tx-sender (get proposer proposal))))
    
    ;; Mark as cancelled
    (map-set proposals proposal-id
      (merge proposal { cancelled: true })
    )
    (ok true)
  )
)

;; Reclaim stake from failed proposal
(define-public (reclaim-stake (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)
    (asserts! (is-proposal-ended proposal-id) err-proposal-not-ended)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (not (get cancelled proposal)) err-proposal-not-active)
    
    ;; Check if proposal failed (didn't meet quorum or threshold)
    (asserts! 
      (or
        (not (calculate-quorum (get total-votes proposal)))
        (not (is-approved (get yes-votes proposal) (get total-votes proposal)))
      )
      err-below-threshold
    )
    
    ;; Return stake to proposer
    (try! (as-contract (stx-transfer? (get stake proposal) tx-sender (get proposer proposal))))
    
    ;; Mark as executed to prevent re-claiming
    (map-set proposals proposal-id
      (merge proposal { executed: true })
    )
    (ok true)
  )
)

;; title: quiz-governor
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

