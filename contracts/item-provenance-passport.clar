;; Item Provenance Passport Contract
;; Creates comprehensive digital records for items including ownership chains, maintenance history, and condition documentation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-item-not-found (err u102))
(define-constant err-item-exists (err u103))
(define-constant err-invalid-transfer (err u104))
(define-constant err-invalid-condition (err u105))
(define-constant err-warranty-expired (err u106))

;; Data Variables
(define-data-var item-counter uint u0)
(define-data-var maintenance-counter uint u0)

;; Data Maps
(define-map items
  { item-id: uint }
  {
    current-owner: principal,
    original-owner: principal,
    item-name: (string-ascii 100),
    category: (string-ascii 50),
    purchase-date: uint,
    original-price: uint,
    current-condition: uint,
    is-authentic: bool,
    recall-status: bool,
    warranty-expiry: uint,
    registration-date: uint,
    photo-hash: (string-ascii 64),
    transfer-count: uint
  }
)

(define-map ownership-history
  { item-id: uint, transfer-index: uint }
  {
    from-owner: principal,
    to-owner: principal,
    transfer-date: uint,
    transfer-price: uint,
    condition-at-transfer: uint,
    photo-hash: (string-ascii 64),
    notes: (string-ascii 500)
  }
)

(define-map maintenance-records
  { maintenance-id: uint }
  {
    item-id: uint,
    maintenance-date: uint,
    maintenance-type: (string-ascii 50),
    service-provider: (string-ascii 100),
    cost: uint,
    description: (string-ascii 500),
    recorded-by: principal
  }
)

(define-map authenticity-verifications
  { item-id: uint, verification-index: uint }
  {
    verifier: principal,
    verification-date: uint,
    is-authentic: bool,
    verification-method: (string-ascii 100),
    notes: (string-ascii 500)
  }
)

(define-map item-valuations
  { item-id: uint }
  {
    estimated-value: uint,
    market-price: uint,
    condition-score: uint,
    depreciation-rate: uint,
    last-updated: uint
  }
)

;; Private Functions
(define-private (is-item-owner (item-id uint) (user principal))
  (match (map-get? items { item-id: item-id })
    item (is-eq (get current-owner item) user)
    false
  )
)

;; Public Functions

;; Register a new item with original purchase proof
(define-public (register-item
  (item-name (string-ascii 100))
  (category (string-ascii 50))
  (purchase-date uint)
  (original-price uint)
  (initial-condition uint)
  (photo-hash (string-ascii 64))
  (warranty-expiry uint)
)
  (let
    (
      (item-id (+ (var-get item-counter) u1))
    )
    (asserts! (> initial-condition u0) err-invalid-condition)
    (asserts! (<= initial-condition u100) err-invalid-condition)
    (map-set items
      { item-id: item-id }
      {
        current-owner: tx-sender,
        original-owner: tx-sender,
        item-name: item-name,
        category: category,
        purchase-date: purchase-date,
        original-price: original-price,
        current-condition: initial-condition,
        is-authentic: true,
        recall-status: false,
        warranty-expiry: warranty-expiry,
        registration-date: stacks-block-height,
        photo-hash: photo-hash,
        transfer-count: u0
      }
    )
    (map-set item-valuations
      { item-id: item-id }
      {
        estimated-value: original-price,
        market-price: original-price,
        condition-score: initial-condition,
        depreciation-rate: u5,
        last-updated: stacks-block-height
      }
    )
    (var-set item-counter item-id)
    (ok item-id)
  )
)

;; Transfer ownership with condition verification
(define-public (transfer-ownership
  (item-id uint)
  (new-owner principal)
  (transfer-price uint)
  (current-condition uint)
  (photo-hash (string-ascii 64))
  (notes (string-ascii 500))
)
  (let
    (
      (item (unwrap! (map-get? items { item-id: item-id }) err-item-not-found))
      (transfer-index (get transfer-count item))
    )
    (asserts! (is-item-owner item-id tx-sender) err-not-authorized)
    (asserts! (not (is-eq tx-sender new-owner)) err-invalid-transfer)
    (asserts! (> current-condition u0) err-invalid-condition)
    (asserts! (<= current-condition u100) err-invalid-condition)
    
    (map-set ownership-history
      { item-id: item-id, transfer-index: transfer-index }
      {
        from-owner: tx-sender,
        to-owner: new-owner,
        transfer-date: stacks-block-height,
        transfer-price: transfer-price,
        condition-at-transfer: current-condition,
        photo-hash: photo-hash,
        notes: notes
      }
    )
    
    (map-set items
      { item-id: item-id }
      (merge item {
        current-owner: new-owner,
        current-condition: current-condition,
        photo-hash: photo-hash,
        transfer-count: (+ transfer-index u1)
      })
    )
    
    (ok true)
  )
)

;; Record maintenance or repair
(define-public (record-maintenance
  (item-id uint)
  (maintenance-type (string-ascii 50))
  (service-provider (string-ascii 100))
  (cost uint)
  (description (string-ascii 500))
)
  (let
    (
      (maintenance-id (+ (var-get maintenance-counter) u1))
    )
    (asserts! (is-some (map-get? items { item-id: item-id })) err-item-not-found)
    (asserts! (is-item-owner item-id tx-sender) err-not-authorized)
    
    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      {
        item-id: item-id,
        maintenance-date: stacks-block-height,
        maintenance-type: maintenance-type,
        service-provider: service-provider,
        cost: cost,
        description: description,
        recorded-by: tx-sender
      }
    )
    
    (var-set maintenance-counter maintenance-id)
    (ok maintenance-id)
  )
)

;; Update authenticity verification
(define-public (verify-authenticity
  (item-id uint)
  (is-authentic bool)
  (verification-method (string-ascii 100))
  (notes (string-ascii 500))
  (verification-index uint)
)
  (let
    (
      (item (unwrap! (map-get? items { item-id: item-id }) err-item-not-found))
    )
    (map-set authenticity-verifications
      { item-id: item-id, verification-index: verification-index }
      {
        verifier: tx-sender,
        verification-date: stacks-block-height,
        is-authentic: is-authentic,
        verification-method: verification-method,
        notes: notes
      }
    )
    
    (map-set items
      { item-id: item-id }
      (merge item { is-authentic: is-authentic })
    )
    
    (ok true)
  )
)

;; Update recall status
(define-public (update-recall-status (item-id uint) (has-recall bool))
  (let
    (
      (item (unwrap! (map-get? items { item-id: item-id }) err-item-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set items
      { item-id: item-id }
      (merge item { recall-status: has-recall })
    )
    
    (ok true)
  )
)

;; Update market valuation
(define-public (update-valuation
  (item-id uint)
  (estimated-value uint)
  (market-price uint)
  (condition-score uint)
  (depreciation-rate uint)
)
  (begin
    (asserts! (is-some (map-get? items { item-id: item-id })) err-item-not-found)
    (asserts! (<= condition-score u100) err-invalid-condition)
    
    (map-set item-valuations
      { item-id: item-id }
      {
        estimated-value: estimated-value,
        market-price: market-price,
        condition-score: condition-score,
        depreciation-rate: depreciation-rate,
        last-updated: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get item details
(define-read-only (get-item-info (item-id uint))
  (map-get? items { item-id: item-id })
)

;; Get ownership history
(define-read-only (get-ownership-record (item-id uint) (transfer-index uint))
  (map-get? ownership-history { item-id: item-id, transfer-index: transfer-index })
)

;; Get maintenance record
(define-read-only (get-maintenance-record (maintenance-id uint))
  (map-get? maintenance-records { maintenance-id: maintenance-id })
)

;; Get authenticity verification
(define-read-only (get-authenticity-verification (item-id uint) (verification-index uint))
  (map-get? authenticity-verifications { item-id: item-id, verification-index: verification-index })
)

;; Get item valuation
(define-read-only (get-item-valuation (item-id uint))
  (map-get? item-valuations { item-id: item-id })
)

;; Check if item has active warranty
(define-read-only (check-warranty-status (item-id uint))
  (match (map-get? items { item-id: item-id })
    item (ok (> (get warranty-expiry item) stacks-block-height))
    err-item-not-found
  )
)

;; Get item count
(define-read-only (get-item-counter)
  (var-get item-counter)
)

;; Get maintenance count
(define-read-only (get-maintenance-counter)
  (var-get maintenance-counter)
)

;; title: item-provenance-passport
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

