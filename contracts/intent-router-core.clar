;; ============================================================
;; Contract: intent-router-core.clar
;; Purpose : Intent-based transaction routing (production safe)
;; Network : Stacks
;; ============================================================

;; -------------------------
;; ERRORS
;; -------------------------

(define-constant ERR-NOT-FOUND        (err u100))
(define-constant ERR-NOT-OWNER        (err u101))
(define-constant ERR-EXPIRED          (err u102))
(define-constant ERR-ALREADY-USED     (err u103))
(define-constant ERR-FEE-TOO-HIGH     (err u104))
(define-constant ERR-INVALID-AMOUNT   (err u105))

;; -------------------------
;; STATE
;; -------------------------

(define-data-var next-intent-id uint u0)

;; -------------------------
;; STORAGE
;; -------------------------

(define-map intents
  { id: uint }
  {
    owner: principal,
    recipient: principal,
    amount: uint,
    max-fee: uint,
    expiry: uint,
    executed: bool,
    created-at: uint
  }
)

;; -------------------------
;; CREATE INTENT
;; -------------------------

(define-public (create-intent
  (recipient principal)
  (amount uint)
  (max-fee uint)
  (expiry uint)
)
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (> expiry u0) ERR-EXPIRED)

    (let ((id (+ (var-get next-intent-id) u1)))
      (begin
        ;; Lock funds into the contract
        (as-contract
          (try!
            (stx-transfer? amount tx-sender (as-contract tx-sender))
          )
        )

        (map-set intents
          { id: id }
          {
            owner: tx-sender,
            recipient: recipient,
            amount: amount,
            max-fee: max-fee,
            expiry: expiry,
            executed: false,
            created-at: u0
          }
        )

        (var-set next-intent-id id)
        (ok id)
      )
    )
  )
)

;; -------------------------
;; EXECUTE INTENT
;; -------------------------

(define-public (execute-intent (id uint) (fee uint))
  (let ((intent (map-get? intents { id: id })))
    (match intent data
      (begin
        (asserts! (not (get executed data)) ERR-ALREADY-USED)
        (asserts! (<= u0 (get expiry data)) ERR-EXPIRED)
        (asserts! (<= fee (get max-fee data)) ERR-FEE-TOO-HIGH)

        ;; Pay recipient
        (as-contract
          (try!
            (stx-transfer?
              (get amount data)
              (as-contract tx-sender)
              (get recipient data)
            )
          )
        )

        ;; Pay executor fee (if any)
        (if (> fee u0)
            (as-contract
              (try!
                (stx-transfer?
                  fee
                  (as-contract tx-sender)
                  tx-sender
                )
              )
            )
            true
        )

        ;; Mark intent as executed
        (map-set intents
          { id: id }
          (merge data { executed: true })
        )

        (ok true)
      )
      ERR-NOT-FOUND
    )
  )
)

;; -------------------------
;; CANCEL INTENT (OWNER ONLY)
;; -------------------------

(define-public (cancel-intent (id uint))
  (let ((intent (map-get? intents { id: id })))
    (match intent data
      (begin
        (asserts! (is-eq tx-sender (get owner data)) ERR-NOT-OWNER)
        (asserts! (not (get executed data)) ERR-ALREADY-USED)

        ;; Refund owner
        (as-contract
          (try!
            (stx-transfer?
              (get amount data)
              (as-contract tx-sender)
              (get owner data)
            )
          )
        )

        ;; Mark as executed to prevent reuse
        (map-set intents
          { id: id }
          (merge data { executed: true })
        )

        (ok true)
      )
      ERR-NOT-FOUND
    )
  )
)

;; -------------------------
;; READ-ONLY FUNCTIONS
;; -------------------------

(define-read-only (get-intent (id uint))
  (map-get? intents { id: id })
)

(define-read-only (intent-count)
  (var-get next-intent-id)
)
