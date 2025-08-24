
;; title: ConferenceVote
;; version: 1.0.0
;; summary: A decentralized voting system for conference speaker and topic selection
;; description: This smart contract enables conference organizers to create voting sessions
;; for speakers and topics, allowing community members to participate in democratic selection

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CONFERENCE-NOT-FOUND (err u101))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u102))
(define-constant ERR-VOTING-CLOSED (err u103))
(define-constant ERR-ALREADY-VOTED (err u104))
(define-constant ERR-INVALID-PROPOSAL-TYPE (err u105))
(define-constant ERR-VOTING-NOT-STARTED (err u106))
(define-constant ERR-CONFERENCE-EXISTS (err u107))

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Conference counter
(define-data-var conference-counter uint u0)

;; Proposal counter
(define-data-var proposal-counter uint u0)

;; Conference data structure
(define-map conferences
  uint
  {
    name: (string-ascii 100),
    organizer: principal,
    voting-start: uint,
    voting-end: uint,
    is-active: bool
  }
)

;; Proposal types: "speaker" or "topic"
(define-map proposals
  uint
  {
    conference-id: uint,
    title: (string-ascii 200),
    description: (string-ascii 500),
    proposer: principal,
    proposal-type: (string-ascii 10),
    vote-count: uint
  }
)

;; Track votes to prevent double voting
(define-map votes
  {conference-id: uint, proposal-id: uint, voter: principal}
  bool
)

;; Track user participation in conferences
(define-map user-conference-votes
  {conference-id: uint, voter: principal}
  uint
)

;; Create a new conference
(define-public (create-conference (name (string-ascii 100)) (voting-start uint) (voting-end uint))
  (let
    (
      (conference-id (+ (var-get conference-counter) u1))
    )
    (asserts! (> voting-end voting-start) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? conferences conference-id)) ERR-CONFERENCE-EXISTS)
    
    (map-set conferences conference-id
      {
        name: name,
        organizer: tx-sender,
        voting-start: voting-start,
        voting-end: voting-end,
        is-active: true
      }
    )
    (var-set conference-counter conference-id)
    (ok conference-id)
  )
)

;; Submit a proposal (speaker or topic)
(define-public (submit-proposal 
  (conference-id uint) 
  (title (string-ascii 200)) 
  (description (string-ascii 500))
  (proposal-type (string-ascii 10)))
  (let
    (
      (conference (unwrap! (map-get? conferences conference-id) ERR-CONFERENCE-NOT-FOUND))
      (proposal-id (+ (var-get proposal-counter) u1))
    )
    (asserts! (get is-active conference) ERR-VOTING-CLOSED)
    (asserts! (or (is-eq proposal-type "speaker") (is-eq proposal-type "topic")) ERR-INVALID-PROPOSAL-TYPE)
    (asserts! (< block-height (get voting-end conference)) ERR-VOTING-CLOSED)
    
    (map-set proposals proposal-id
      {
        conference-id: conference-id,
        title: title,
        description: description,
        proposer: tx-sender,
        proposal-type: proposal-type,
        vote-count: u0
      }
    )
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote for a proposal
(define-public (vote (conference-id uint) (proposal-id uint))
  (let
    (
      (conference (unwrap! (map-get? conferences conference-id) ERR-CONFERENCE-NOT-FOUND))
      (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
      (vote-key {conference-id: conference-id, proposal-id: proposal-id, voter: tx-sender})
    )
    (asserts! (get is-active conference) ERR-VOTING-CLOSED)
    (asserts! (>= block-height (get voting-start conference)) ERR-VOTING-NOT-STARTED)
    (asserts! (< block-height (get voting-end conference)) ERR-VOTING-CLOSED)
    (asserts! (is-eq (get conference-id proposal) conference-id) ERR-PROPOSAL-NOT-FOUND)
    (asserts! (is-none (map-get? votes vote-key)) ERR-ALREADY-VOTED)
    
    ;; Record the vote
    (map-set votes vote-key true)
    
    ;; Update proposal vote count
    (map-set proposals proposal-id
      (merge proposal {vote-count: (+ (get vote-count proposal) u1)})
    )
    
    ;; Update user's vote count for this conference
    (let
      (
        (user-votes-key {conference-id: conference-id, voter: tx-sender})
        (current-votes (default-to u0 (map-get? user-conference-votes user-votes-key)))
      )
      (map-set user-conference-votes user-votes-key (+ current-votes u1))
    )
    
    (ok true)
  )
)

;; Close voting for a conference (only organizer can do this)
(define-public (close-conference-voting (conference-id uint))
  (let
    (
      (conference (unwrap! (map-get? conferences conference-id) ERR-CONFERENCE-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get organizer conference)) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active conference) ERR-VOTING-CLOSED)
    
    (map-set conferences conference-id
      (merge conference {is-active: false})
    )
    (ok true)
  )
)

;; Get conference details
(define-read-only (get-conference (conference-id uint))
  (map-get? conferences conference-id)
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get vote status for a specific voter and proposal
(define-read-only (has-voted (conference-id uint) (proposal-id uint) (voter principal))
  (is-some (map-get? votes {conference-id: conference-id, proposal-id: proposal-id, voter: voter}))
)

;; Get total votes cast by a user in a conference
(define-read-only (get-user-vote-count (conference-id uint) (voter principal))
  (default-to u0 (map-get? user-conference-votes {conference-id: conference-id, voter: voter}))
)

;; Get current conference counter
(define-read-only (get-conference-counter)
  (var-get conference-counter)
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

;; Check if voting is currently active for a conference
(define-read-only (is-voting-active (conference-id uint))
  (match (map-get? conferences conference-id)
    conference 
      (and 
        (get is-active conference)
        (>= block-height (get voting-start conference))
        (< block-height (get voting-end conference))
      )
    false
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; Transfer contract ownership (only current owner)
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (var-set contract-owner new-owner)
    (ok true)
  )
)
