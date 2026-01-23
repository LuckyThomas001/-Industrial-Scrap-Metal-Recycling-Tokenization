(define-constant CONTRACT_OWNER tx-sender)

(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_BATCH_NOT_FOUND (err u101))
(define-constant ERR_INSUFFICIENT_FUNDS (err u102))
(define-constant ERR_BATCH_ALREADY_SOLD (err u103))
(define-constant ERR_INVALID_WEIGHT (err u104))
(define-constant ERR_USER_NOT_VERIFIED (err u105))
(define-constant ERR_INVALID_PRICE (err u106))
(define-constant ERR_BATCH_NOT_VERIFIED (err u107))
(define-constant ERR_CANNOT_SELF_PURCHASE (err u108))
(define-constant ERR_BATCH_ALREADY_CANCELLED (err u109))
(define-constant ERR_AUCTION_NOT_STARTED (err u110))
(define-constant ERR_AUCTION_ENDED (err u111))
(define-constant ERR_BID_TOO_LOW (err u112))
(define-constant ERR_AUCTION_ACTIVE (err u113))

(define-data-var next-batch-id uint u1)
(define-data-var contract-balance uint u0)

(define-map batches
  { batch-id: uint }
  {
    collection-point: principal,
    metal-type: (string-ascii 20),
    weight-kg: uint,
    price-per-kg: uint,
    total-value: uint,
    is-verified: bool,
    is-sold: bool,
    is-cancelled: bool,
    buyer: (optional principal),
    created-at: uint,
    verified-at: (optional uint)
  }
)

(define-map collection-points
  { address: principal }
  {
    name: (string-ascii 50),
    location: (string-ascii 100),
    is-verified: bool,
    registration-date: uint,
    total-batches: uint
  }
)

(define-map recycling-plants
  { address: principal }
  {
    name: (string-ascii 50),
    license-number: (string-ascii 30),
    is-verified: bool,
    registration-date: uint,
    total-purchases: uint
  }
)

(define-map verified-buyers
  { address: principal }
  {
    company-name: (string-ascii 50),
    is-verified: bool,
    registration-date: uint,
    total-spent: uint
  }
)

(define-map auctions
  { batch-id: uint }
  {
    starting-price: uint,
    current-bid: uint,
    highest-bidder: (optional principal),
    end-block: uint,
    is-active: bool
  }
)

(define-map escrows
  { batch-id: uint }
  {
    amount: uint,
    buyer: principal,
    collection-point: principal,
    is-released: bool
  }
)

(define-public (register-collection-point (name (string-ascii 50)) (location (string-ascii 100)))
  (let ((caller tx-sender))
    (ok (map-set collection-points
      { address: caller }
      {
        name: name,
        location: location,
        is-verified: false,
        registration-date: stacks-block-height,
        total-batches: u0
      }
    ))
  )
)

(define-public (register-recycling-plant (name (string-ascii 50)) (license-number (string-ascii 30)))
  (let ((caller tx-sender))
    (ok (map-set recycling-plants
      { address: caller }
      {
        name: name,
        license-number: license-number,
        is-verified: false,
        registration-date: stacks-block-height,
        total-purchases: u0
      }
    ))
  )
)

(define-public (register-buyer (company-name (string-ascii 50)))
  (let ((caller tx-sender))
    (ok (map-set verified-buyers
      { address: caller }
      {
        company-name: company-name,
        is-verified: false,
        registration-date: stacks-block-height,
        total-spent: u0
      }
    ))
  )
)

(define-public (verify-collection-point (collection-point principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (match (map-get? collection-points { address: collection-point })
      point (ok (map-set collection-points
        { address: collection-point }
        (merge point { is-verified: true })
      ))
      ERR_USER_NOT_VERIFIED
    )
  )
)

(define-public (verify-recycling-plant (plant principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (match (map-get? recycling-plants { address: plant })
      plant-data (ok (map-set recycling-plants
        { address: plant }
        (merge plant-data { is-verified: true })
      ))
      ERR_USER_NOT_VERIFIED
    )
  )
)

(define-public (verify-buyer (buyer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (match (map-get? verified-buyers { address: buyer })
      buyer-data (ok (map-set verified-buyers
        { address: buyer }
        (merge buyer-data { is-verified: true })
      ))
      ERR_USER_NOT_VERIFIED
    )
  )
)

(define-public (create-scrap-batch (metal-type (string-ascii 20)) (weight-kg uint) (price-per-kg uint))
  (let (
    (caller tx-sender)
    (batch-id (var-get next-batch-id))
    (total-value (* weight-kg price-per-kg))
  )
    (asserts! (> weight-kg u0) ERR_INVALID_WEIGHT)
    (asserts! (> price-per-kg u0) ERR_INVALID_PRICE)
    (match (map-get? collection-points { address: caller })
      point (begin
        (asserts! (get is-verified point) ERR_USER_NOT_VERIFIED)
        (map-set batches
          { batch-id: batch-id }
          {
            collection-point: caller,
            metal-type: metal-type,
            weight-kg: weight-kg,
            price-per-kg: price-per-kg,
            total-value: total-value,
            is-verified: false,
            is-sold: false,
            is-cancelled: false,
            buyer: none,
            created-at: stacks-block-height,
            verified-at: none
          }
        )
        (map-set collection-points
          { address: caller }
          (merge point { total-batches: (+ (get total-batches point) u1) })
        )
        (var-set next-batch-id (+ batch-id u1))
        (ok batch-id)
      )
      ERR_USER_NOT_VERIFIED
    )
  )
)

(define-public (update-batch-price (batch-id uint) (new-price-per-kg uint))
  (let ((caller tx-sender))
    (match (map-get? batches { batch-id: batch-id })
      batch (begin
        (asserts! (is-eq caller (get collection-point batch)) ERR_NOT_AUTHORIZED)
        (asserts! (not (get is-verified batch)) ERR_BATCH_NOT_VERIFIED)
        (asserts! (not (get is-sold batch)) ERR_BATCH_ALREADY_SOLD)
        (asserts! (not (get is-cancelled batch)) ERR_BATCH_ALREADY_CANCELLED)
        (asserts! (> new-price-per-kg u0) ERR_INVALID_PRICE)
        (let ((new-total-value (* (get weight-kg batch) new-price-per-kg)))
          (ok (map-set batches
            { batch-id: batch-id }
            (merge batch {
              price-per-kg: new-price-per-kg,
              total-value: new-total-value
            })
          ))
        )
      )
      ERR_BATCH_NOT_FOUND
    )
  )
)

(define-public (verify-scrap-batch (batch-id uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (match (map-get? batches { batch-id: batch-id })
      batch (begin
        (asserts! (not (get is-sold batch)) ERR_BATCH_ALREADY_SOLD)
        (asserts! (not (get is-cancelled batch)) ERR_BATCH_ALREADY_CANCELLED)
        (ok (map-set batches
          { batch-id: batch-id }
          (merge batch { 
            is-verified: true,
            verified-at: (some stacks-block-height)
          })
        ))
      )
      ERR_BATCH_NOT_FOUND
    )
  )
)

(define-public (purchase-batch (batch-id uint))
  (let (
    (caller tx-sender)
  )
    (match (map-get? verified-buyers { address: caller })
      buyer-data (begin
        (asserts! (get is-verified buyer-data) ERR_USER_NOT_VERIFIED)
        (match (map-get? batches { batch-id: batch-id })
          batch (begin
            (asserts! (get is-verified batch) ERR_BATCH_NOT_VERIFIED)
            (asserts! (not (get is-sold batch)) ERR_BATCH_ALREADY_SOLD)
            (asserts! (not (get is-cancelled batch)) ERR_BATCH_ALREADY_CANCELLED)
            (asserts! (not (is-eq caller (get collection-point batch))) ERR_CANNOT_SELF_PURCHASE)
            (let ((payment-amount (get total-value batch)))
              (asserts! (>= (stx-get-balance caller) payment-amount) ERR_INSUFFICIENT_FUNDS)
              (try! (stx-transfer? payment-amount caller (get collection-point batch)))
              (map-set batches
                { batch-id: batch-id }
                (merge batch { 
                  is-sold: true,
                  buyer: (some caller)
                })
              )
              (map-set verified-buyers
                { address: caller }
                (merge buyer-data { 
                  total-spent: (+ (get total-spent buyer-data) payment-amount)
                })
              )
              (ok true)
            )
          )
          ERR_BATCH_NOT_FOUND
        )
      )
      ERR_USER_NOT_VERIFIED
    )
  )
)

(define-public (process-at-plant (batch-id uint))
  (let (
    (caller tx-sender)
  )
    (match (map-get? recycling-plants { address: caller })
      plant-data (begin
        (asserts! (get is-verified plant-data) ERR_USER_NOT_VERIFIED)
        (match (map-get? batches { batch-id: batch-id })
          batch (begin
            (asserts! (get is-sold batch) ERR_BATCH_NOT_FOUND)
            (asserts! (not (get is-cancelled batch)) ERR_BATCH_ALREADY_CANCELLED)
            (match (get buyer batch)
              buyer-principal (begin
                (asserts! (is-eq buyer-principal caller) ERR_NOT_AUTHORIZED)
                (map-set recycling-plants
                  { address: caller }
                  (merge plant-data { 
                    total-purchases: (+ (get total-purchases plant-data) u1)
                  })
                )
                (ok true)
              )
              ERR_NOT_AUTHORIZED
            )
          )
          ERR_BATCH_NOT_FOUND
        )
      )
      ERR_USER_NOT_VERIFIED
    )
  )
)

(define-public (cancel-batch (batch-id uint))
 (let ((caller tx-sender))
   (match (map-get? batches { batch-id: batch-id })
     batch (begin
       (asserts! (is-eq caller (get collection-point batch)) ERR_NOT_AUTHORIZED)
       (asserts! (not (get is-verified batch)) ERR_BATCH_NOT_VERIFIED)
       (asserts! (not (get is-sold batch)) ERR_BATCH_ALREADY_SOLD)
       (asserts! (not (get is-cancelled batch)) ERR_BATCH_ALREADY_CANCELLED)
       (ok (map-set batches
         { batch-id: batch-id }
         (merge batch { is-cancelled: true })
       ))
     )
     ERR_BATCH_NOT_FOUND
   )
 )
)

(define-read-only (get-batch (batch-id uint))
  (map-get? batches { batch-id: batch-id })
)

(define-read-only (get-collection-point (address principal))
  (map-get? collection-points { address: address })
)

(define-read-only (get-recycling-plant (address principal))
  (map-get? recycling-plants { address: address })
)

(define-read-only (get-buyer (address principal))
  (map-get? verified-buyers { address: address })
)

(define-read-only (get-next-batch-id)
  (var-get next-batch-id)
)

(define-read-only (is-collection-point-verified (address principal))
  (match (map-get? collection-points { address: address })
    point (get is-verified point)
    false
  )
)

(define-read-only (is-recycling-plant-verified (address principal))
  (match (map-get? recycling-plants { address: address })
    plant (get is-verified plant)
    false
  )
)

(define-read-only (is-buyer-verified (address principal))
  (match (map-get? verified-buyers { address: address })
    buyer (get is-verified buyer)
    false
  )
)

(define-read-only (is-batch-cancelled (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch (get is-cancelled batch)
    false
  )
)

(define-read-only (get-batch-total-value (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch (some (get total-value batch))
    none
  )
)

(define-public (start-auction (batch-id uint) (starting-price uint) (duration-blocks uint))
  (let ((caller tx-sender))
    (match (map-get? batches { batch-id: batch-id })
      batch (begin
        (asserts! (is-eq caller (get collection-point batch)) ERR_NOT_AUTHORIZED)
        (asserts! (get is-verified batch) ERR_BATCH_NOT_VERIFIED)
        (asserts! (not (get is-sold batch)) ERR_BATCH_ALREADY_SOLD)
        (asserts! (not (get is-cancelled batch)) ERR_BATCH_ALREADY_CANCELLED)
        (asserts! (> starting-price u0) ERR_INVALID_PRICE)
        (asserts! (> duration-blocks u0) ERR_INVALID_PRICE)
        (map-set auctions
          { batch-id: batch-id }
          {
            starting-price: starting-price,
            current-bid: starting-price,
            highest-bidder: none,
            end-block: (+ stacks-block-height duration-blocks),
            is-active: true
          }
        )
        (ok true)
      )
      ERR_BATCH_NOT_FOUND
    )
  )
)

(define-public (place-bid (batch-id uint) (bid-amount uint))
  (let ((caller tx-sender))
    (match (map-get? verified-buyers { address: caller })
      buyer-data (begin
        (asserts! (get is-verified buyer-data) ERR_USER_NOT_VERIFIED)
        (match (map-get? auctions { batch-id: batch-id })
          auction (begin
            (asserts! (get is-active auction) ERR_AUCTION_NOT_STARTED)
            (asserts! (< stacks-block-height (get end-block auction)) ERR_AUCTION_ENDED)
            (asserts! (> bid-amount (get current-bid auction)) ERR_BID_TOO_LOW)
            (asserts! (>= (stx-get-balance caller) bid-amount) ERR_INSUFFICIENT_FUNDS)
            (map-set auctions
              { batch-id: batch-id }
              (merge auction {
                current-bid: bid-amount,
                highest-bidder: (some caller)
              })
            )
            (ok true)
          )
          ERR_BATCH_NOT_FOUND
        )
      )
      ERR_USER_NOT_VERIFIED
    )
  )
)

(define-public (end-auction (batch-id uint))
  (let ((caller tx-sender))
    (match (map-get? auctions { batch-id: batch-id })
      auction (begin
        (asserts! (>= stacks-block-height (get end-block auction)) ERR_AUCTION_ACTIVE)
        (asserts! (get is-active auction) ERR_AUCTION_NOT_STARTED)
        (match (get highest-bidder auction)
          bidder (begin
            (try! (stx-transfer? (get current-bid auction) bidder (get collection-point (unwrap-panic (map-get? batches { batch-id: batch-id })))))
            (map-set batches
              { batch-id: batch-id }
              (merge (unwrap-panic (map-get? batches { batch-id: batch-id })) {
                is-sold: true,
                buyer: (some bidder)
              })
            )
            (map-set verified-buyers
              { address: bidder }
              (merge (unwrap-panic (map-get? verified-buyers { address: bidder })) {
                total-spent: (+ (get total-spent (unwrap-panic (map-get? verified-buyers { address: bidder }))) (get current-bid auction))
              })
            )
            (map-set auctions
              { batch-id: batch-id }
              (merge auction { is-active: false })
            )
            (ok true)
          )
          (begin
            (map-set auctions
              { batch-id: batch-id }
              (merge auction { is-active: false })
            )
            (ok false)
          )
        )
      )
      ERR_BATCH_NOT_FOUND
    )
  )
)

(define-read-only (get-auction (batch-id uint))
  (map-get? auctions { batch-id: batch-id })
)

(define-public (purchase-batch-with-escrow (batch-id uint))
  (let (
    (caller tx-sender)
  )
    (match (map-get? verified-buyers { address: caller })
      buyer-data (begin
        (asserts! (get is-verified buyer-data) ERR_USER_NOT_VERIFIED)
        (match (map-get? batches { batch-id: batch-id })
          batch (begin
            (asserts! (get is-verified batch) ERR_BATCH_NOT_VERIFIED)
            (asserts! (not (get is-sold batch)) ERR_BATCH_ALREADY_SOLD)
            (asserts! (not (get is-cancelled batch)) ERR_BATCH_ALREADY_CANCELLED)
            (asserts! (not (is-eq caller (get collection-point batch))) ERR_CANNOT_SELF_PURCHASE)
            (let ((payment-amount (get total-value batch)))
              (asserts! (>= (stx-get-balance caller) payment-amount) ERR_INSUFFICIENT_FUNDS)
              (try! (stx-transfer? payment-amount caller CONTRACT_OWNER))
              (map-set escrows
                { batch-id: batch-id }
                {
                  amount: payment-amount,
                  buyer: caller,
                  collection-point: (get collection-point batch),
                  is-released: false
                }
              )
              (map-set batches
                { batch-id: batch-id }
                (merge batch {
                  is-sold: true,
                  buyer: (some caller)
                })
              )
              (map-set verified-buyers
                { address: caller }
                (merge buyer-data {
                  total-spent: (+ (get total-spent buyer-data) payment-amount)
                })
              )
              (ok true)
            )
          )
          ERR_BATCH_NOT_FOUND
        )
      )
      ERR_USER_NOT_VERIFIED
    )
  )
)

(define-public (release-escrow (batch-id uint))
  (let ((caller tx-sender))
    (match (map-get? escrows { batch-id: batch-id })
      escrow (begin
        (asserts! (is-eq caller (get collection-point escrow)) ERR_NOT_AUTHORIZED)
        (asserts! (not (get is-released escrow)) ERR_BATCH_ALREADY_SOLD)
        (try! (stx-transfer? (get amount escrow) CONTRACT_OWNER (get collection-point escrow)))
        (map-set escrows
          { batch-id: batch-id }
          (merge escrow { is-released: true })
        )
        (ok true)
      )
      ERR_BATCH_NOT_FOUND
    )
  )
)

(define-public (refund-escrow (batch-id uint))
  (let ((caller tx-sender))
    (match (map-get? escrows { batch-id: batch-id })
      escrow (begin
        (asserts! (is-eq caller CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (not (get is-released escrow)) ERR_BATCH_ALREADY_SOLD)
        (try! (stx-transfer? (get amount escrow) CONTRACT_OWNER (get buyer escrow)))
        (map-set escrows
          { batch-id: batch-id }
          (merge escrow { is-released: true })
        )
        (map-set batches
          { batch-id: batch-id }
          (merge (unwrap-panic (map-get? batches { batch-id: batch-id })) {
            is-sold: false,
            buyer: none
          })
        )
        (ok true)
      )
      ERR_BATCH_NOT_FOUND
    )
  )
)

(define-read-only (get-escrow (batch-id uint))
  (map-get? escrows { batch-id: batch-id })
)
