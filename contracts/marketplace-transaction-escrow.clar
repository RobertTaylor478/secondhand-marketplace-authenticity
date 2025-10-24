;; Marketplace Transaction Escrow Contract
;; Protects buyers and sellers through escrow services with verification periods and dispute resolution

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-authorized (err u201))
(define-constant err-transaction-not-found (err u202))
(define-constant err-invalid-status (err u203))
(define-constant err-insufficient-funds (err u204))
(define-constant err-already-funded (err u205))
(define-constant err-verification-period-active (err u206))
(define-constant err-dispute-exists (err u207))
(define-constant err-invalid-amount (err u208))

;; Transaction Status
(define-constant status-created u1)
(define-constant status-funded u2)
(define-constant status-shipped u3)
(define-constant status-delivered u4)
(define-constant status-completed u5)
(define-constant status-disputed u6)
(define-constant status-cancelled u7)
(define-constant status-refunded u8)

;; Data Variables
(define-data-var transaction-counter uint u0)
(define-data-var dispute-counter uint u0)
(define-data-var authentication-counter uint u0)

;; Data Maps
(define-map transactions
  { transaction-id: uint }
  {
    seller: principal,
    buyer: principal,
    item-description: (string-ascii 500),
    amount: uint,
    status: uint,
    created-at: uint,
    verification-period-end: uint,
    escrow-balance: uint,
    shipping-tracking: (string-ascii 100),
    requires-authentication: bool
  }
)

(define-map disputes
  { dispute-id: uint }
  {
    transaction-id: uint,
    initiator: principal,
    reason: (string-ascii 500),
    evidence-hash: (string-ascii 64),
    status: (string-ascii 20),
    resolution: (string-ascii 500),
    resolved-at: uint,
    refund-percentage: uint
  }
)

(define-map authentications
  { authentication-id: uint }
  {
    transaction-id: uint,
    authenticator: principal,
    requested-at: uint,
    completed-at: uint,
    result: bool,
    notes: (string-ascii 500),
    fee: uint
  }
)

(define-map reputation-scores
  { user: principal }
  {
    total-transactions: uint,
    successful-transactions: uint,
    disputes-initiated: uint,
    disputes-lost: uint,
    average-rating: uint,
    is-verified: bool
  }
)

(define-map transaction-reviews
  { transaction-id: uint, reviewer: principal }
  {
    rating: uint,
    review-text: (string-ascii 500),
    created-at: uint
  }
)

(define-map seller-protections
  { transaction-id: uint }
  {
    return-policy-days: uint,
    restocking-fee-percentage: uint,
    cancellation-deadline: uint,
    insurance-required: bool,
    insurance-amount: uint
  }
)

;; Private Functions
(define-private (is-transaction-party (transaction-id uint) (user principal))
  (match (map-get? transactions { transaction-id: transaction-id })
    transaction (or 
      (is-eq (get seller transaction) user)
      (is-eq (get buyer transaction) user)
    )
    false
  )
)

;; Public Functions

;; Create new escrow transaction
(define-public (create-transaction
  (seller principal)
  (item-description (string-ascii 500))
  (amount uint)
  (verification-period uint)
  (requires-authentication bool)
)
  (let
    (
      (transaction-id (+ (var-get transaction-counter) u1))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (not (is-eq tx-sender seller)) err-not-authorized)
    
    (map-set transactions
      { transaction-id: transaction-id }
      {
        seller: seller,
        buyer: tx-sender,
        item-description: item-description,
        amount: amount,
        status: status-created,
        created-at: stacks-block-height,
        verification-period-end: (+ stacks-block-height verification-period),
        escrow-balance: u0,
        shipping-tracking: "",
        requires-authentication: requires-authentication
      }
    )
    
    (var-set transaction-counter transaction-id)
    (ok transaction-id)
  )
)

;; Fund escrow account
(define-public (fund-escrow (transaction-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions { transaction-id: transaction-id }) err-transaction-not-found))
    )
    (asserts! (is-eq (get buyer transaction) tx-sender) err-not-authorized)
    (asserts! (is-eq (get status transaction) status-created) err-invalid-status)
    (asserts! (is-eq (get escrow-balance transaction) u0) err-already-funded)
    
    (try! (stx-transfer? (get amount transaction) tx-sender (as-contract tx-sender)))
    
    (map-set transactions
      { transaction-id: transaction-id }
      (merge transaction {
        status: status-funded,
        escrow-balance: (get amount transaction)
      })
    )
    
    (ok true)
  )
)

;; Update shipping information
(define-public (update-shipping
  (transaction-id uint)
  (tracking-number (string-ascii 100))
)
  (let
    (
      (transaction (unwrap! (map-get? transactions { transaction-id: transaction-id }) err-transaction-not-found))
    )
    (asserts! (is-eq (get seller transaction) tx-sender) err-not-authorized)
    (asserts! (is-eq (get status transaction) status-funded) err-invalid-status)
    
    (map-set transactions
      { transaction-id: transaction-id }
      (merge transaction {
        status: status-shipped,
        shipping-tracking: tracking-number
      })
    )
    
    (ok true)
  )
)

;; Confirm delivery
(define-public (confirm-delivery (transaction-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions { transaction-id: transaction-id }) err-transaction-not-found))
    )
    (asserts! (is-eq (get buyer transaction) tx-sender) err-not-authorized)
    (asserts! (is-eq (get status transaction) status-shipped) err-invalid-status)
    
    (map-set transactions
      { transaction-id: transaction-id }
      (merge transaction { status: status-delivered })
    )
    
    (ok true)
  )
)

;; Complete transaction after verification period
(define-public (complete-transaction (transaction-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions { transaction-id: transaction-id }) err-transaction-not-found))
    )
    (asserts! (is-transaction-party transaction-id tx-sender) err-not-authorized)
    (asserts! (is-eq (get status transaction) status-delivered) err-invalid-status)
    (asserts! (>= stacks-block-height (get verification-period-end transaction)) err-verification-period-active)
    
    (try! (as-contract (stx-transfer? (get escrow-balance transaction) tx-sender (get seller transaction))))
    
    (map-set transactions
      { transaction-id: transaction-id }
      (merge transaction {
        status: status-completed,
        escrow-balance: u0
      })
    )
    
    (ok true)
  )
)

;; Initiate dispute
(define-public (initiate-dispute
  (transaction-id uint)
  (reason (string-ascii 500))
  (evidence-hash (string-ascii 64))
)
  (let
    (
      (transaction (unwrap! (map-get? transactions { transaction-id: transaction-id }) err-transaction-not-found))
      (dispute-id (+ (var-get dispute-counter) u1))
    )
    (asserts! (is-transaction-party transaction-id tx-sender) err-not-authorized)
    (asserts! (or 
      (is-eq (get status transaction) status-shipped)
      (is-eq (get status transaction) status-delivered)
    ) err-invalid-status)
    
    (map-set disputes
      { dispute-id: dispute-id }
      {
        transaction-id: transaction-id,
        initiator: tx-sender,
        reason: reason,
        evidence-hash: evidence-hash,
        status: "open",
        resolution: "",
        resolved-at: u0,
        refund-percentage: u0
      }
    )
    
    (map-set transactions
      { transaction-id: transaction-id }
      (merge transaction { status: status-disputed })
    )
    
    (var-set dispute-counter dispute-id)
    (ok dispute-id)
  )
)

;; Resolve dispute
(define-public (resolve-dispute
  (dispute-id uint)
  (resolution (string-ascii 500))
  (refund-percentage uint)
)
  (let
    (
      (dispute (unwrap! (map-get? disputes { dispute-id: dispute-id }) err-transaction-not-found))
      (transaction (unwrap! (map-get? transactions { transaction-id: (get transaction-id dispute) }) err-transaction-not-found))
      (refund-amount (/ (* (get escrow-balance transaction) refund-percentage) u100))
      (seller-amount (- (get escrow-balance transaction) refund-amount))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= refund-percentage u100) err-invalid-amount)
    
    (if (> refund-amount u0)
      (try! (as-contract (stx-transfer? refund-amount tx-sender (get buyer transaction))))
      true
    )
    
    (if (> seller-amount u0)
      (try! (as-contract (stx-transfer? seller-amount tx-sender (get seller transaction))))
      true
    )
    
    (map-set disputes
      { dispute-id: dispute-id }
      (merge dispute {
        status: "resolved",
        resolution: resolution,
        resolved-at: stacks-block-height,
        refund-percentage: refund-percentage
      })
    )
    
    (map-set transactions
      { transaction-id: (get transaction-id dispute) }
      (merge transaction {
        status: (if (is-eq refund-percentage u100) status-refunded status-completed),
        escrow-balance: u0
      })
    )
    
    (ok true)
  )
)

;; Request authentication
(define-public (request-authentication (transaction-id uint) (authenticator principal) (fee uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions { transaction-id: transaction-id }) err-transaction-not-found))
      (authentication-id (+ (var-get authentication-counter) u1))
    )
    (asserts! (is-eq (get buyer transaction) tx-sender) err-not-authorized)
    (asserts! (get requires-authentication transaction) err-invalid-status)
    
    (map-set authentications
      { authentication-id: authentication-id }
      {
        transaction-id: transaction-id,
        authenticator: authenticator,
        requested-at: stacks-block-height,
        completed-at: u0,
        result: false,
        notes: "",
        fee: fee
      }
    )
    
    (var-set authentication-counter authentication-id)
    (ok authentication-id)
  )
)

;; Submit authentication result
(define-public (submit-authentication
  (authentication-id uint)
  (result bool)
  (notes (string-ascii 500))
)
  (let
    (
      (authentication (unwrap! (map-get? authentications { authentication-id: authentication-id }) err-transaction-not-found))
    )
    (asserts! (is-eq (get authenticator authentication) tx-sender) err-not-authorized)
    (asserts! (is-eq (get completed-at authentication) u0) err-invalid-status)
    
    (map-set authentications
      { authentication-id: authentication-id }
      (merge authentication {
        completed-at: stacks-block-height,
        result: result,
        notes: notes
      })
    )
    
    (ok true)
  )
)

;; Update reputation score
(define-public (update-reputation (user principal) (successful bool))
  (let
    (
      (current-rep (default-to
        { total-transactions: u0, successful-transactions: u0, disputes-initiated: u0, disputes-lost: u0, average-rating: u0, is-verified: false }
        (map-get? reputation-scores { user: user })
      ))
    )
    (map-set reputation-scores
      { user: user }
      (merge current-rep {
        total-transactions: (+ (get total-transactions current-rep) u1),
        successful-transactions: (if successful (+ (get successful-transactions current-rep) u1) (get successful-transactions current-rep))
      })
    )
    (ok true)
  )
)

;; Submit review
(define-public (submit-review
  (transaction-id uint)
  (rating uint)
  (review-text (string-ascii 500))
)
  (let
    (
      (transaction (unwrap! (map-get? transactions { transaction-id: transaction-id }) err-transaction-not-found))
    )
    (asserts! (is-transaction-party transaction-id tx-sender) err-not-authorized)
    (asserts! (is-eq (get status transaction) status-completed) err-invalid-status)
    (asserts! (<= rating u5) err-invalid-amount)
    
    (map-set transaction-reviews
      { transaction-id: transaction-id, reviewer: tx-sender }
      {
        rating: rating,
        review-text: review-text,
        created-at: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get transaction details
(define-read-only (get-transaction (transaction-id uint))
  (map-get? transactions { transaction-id: transaction-id })
)

;; Get dispute details
(define-read-only (get-dispute (dispute-id uint))
  (map-get? disputes { dispute-id: dispute-id })
)

;; Get authentication details
(define-read-only (get-authentication (authentication-id uint))
  (map-get? authentications { authentication-id: authentication-id })
)

;; Get reputation score
(define-read-only (get-reputation (user principal))
  (map-get? reputation-scores { user: user })
)

;; Get transaction review
(define-read-only (get-review (transaction-id uint) (reviewer principal))
  (map-get? transaction-reviews { transaction-id: transaction-id, reviewer: reviewer })
)

;; Get transaction counter
(define-read-only (get-transaction-counter)
  (var-get transaction-counter)
)

;; Get dispute counter
(define-read-only (get-dispute-counter)
  (var-get dispute-counter)
)

;; Get authentication counter
(define-read-only (get-authentication-counter)
  (var-get authentication-counter)
)

;; title: marketplace-transaction-escrow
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

