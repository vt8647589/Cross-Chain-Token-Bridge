

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-insufficient-balance (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-bridge-paused (err u103))
(define-constant err-invalid-chain (err u104))
(define-constant err-duplicate-transaction (err u105))
(define-constant err-invalid-signature (err u106))
(define-constant err-transaction-expired (err u107))
(define-constant err-invalid-recipient (err u108))

(define-data-var bridge-paused bool false)
(define-data-var total-supply uint u1000000000000)
(define-data-var token-name (string-ascii 32) "CrossBridge Token")
(define-data-var token-symbol (string-ascii 10) "CBT")
(define-data-var token-decimals uint u6)
(define-data-var bridge-fee uint u1000)
(define-data-var min-bridge-amount uint u100000)
(define-data-var max-bridge-amount uint u100000000000)

(define-map token-balances principal uint)
(define-map allowances {owner: principal, spender: principal} uint)
(define-map supported-chains uint bool)
(define-map bridge-transactions 
  {tx-hash: (buff 32), destination-chain: uint} 
  {
    sender: principal,
    recipient: (buff 20),
    amount: uint,
    timestamp: uint,
    completed: bool
  }
)
(define-map pending-withdrawals
  {recipient: principal, tx-hash: (buff 32)}
  {
    amount: uint,
    source-chain: uint,
    timestamp: uint,
    claimed: bool
  }
)
(define-map bridge-validators principal bool)
(define-map validator-signatures 
  {tx-hash: (buff 32), validator: principal}
  bool
)
(define-map bridge-statistics
  uint
  {
    total-volume: uint,
    transaction-count: uint,
    total-fees-collected: uint,
    last-activity: uint
  }
)
(define-map daily-statistics
  {chain-id: uint, day: uint}
  {
    volume: uint,
    transactions: uint,
    fees: uint
  }
)
(define-map validator-performance
  principal
  {
    validations-count: uint,
    first-validation: uint,
    last-validation: uint
  }
)

(define-data-var total-bridge-volume uint u0)
(define-data-var total-bridge-transactions uint u0)
(define-data-var total-fees-collected uint u0)
(define-data-var bridge-launch-block uint u0)

(define-read-only (get-name)
  (ok (var-get token-name))
)

(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

(define-read-only (get-balance (who principal))
  (default-to u0 (map-get? token-balances who))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-read-only (get-token-uri)
  (ok none)
)

(define-read-only (get-bridge-fee)
  (var-get bridge-fee)
)

(define-read-only (get-bridge-limits)
  {
    min-amount: (var-get min-bridge-amount),
    max-amount: (var-get max-bridge-amount)
  }
)

(define-read-only (is-bridge-paused)
  (var-get bridge-paused)
)

(define-read-only (is-chain-supported (chain-identifier uint))
  (default-to false (map-get? supported-chains chain-identifier))
)

(define-read-only (get-bridge-transaction (tx-hash (buff 32)) (destination-chain uint))
  (map-get? bridge-transactions {tx-hash: tx-hash, destination-chain: destination-chain})
)

(define-read-only (get-pending-withdrawal (recipient principal) (tx-hash (buff 32)))
  (map-get? pending-withdrawals {recipient: recipient, tx-hash: tx-hash})
)

(define-read-only (is-validator (validator principal))
  (default-to false (map-get? bridge-validators validator))
)

(define-read-only (get-bridge-analytics)
  {
    total-volume: (var-get total-bridge-volume),
    total-transactions: (var-get total-bridge-transactions),
    total-fees: (var-get total-fees-collected),
    launch-block: (var-get bridge-launch-block),
    uptime-blocks: (- stacks-block-height (var-get bridge-launch-block))
  }
)

(define-read-only (get-chain-statistics (chain-identifier uint))
  (default-to 
    {total-volume: u0, transaction-count: u0, total-fees-collected: u0, last-activity: u0}
    (map-get? bridge-statistics chain-identifier)
  )
)

(define-read-only (get-daily-statistics (chain-identifier uint) (day uint))
  (default-to 
    {volume: u0, transactions: u0, fees: u0}
    (map-get? daily-statistics {chain-id: chain-identifier, day: day})
  )
)

(define-read-only (get-validator-performance (validator principal))
  (default-to 
    {validations-count: u0, first-validation: u0, last-validation: u0}
    (map-get? validator-performance validator)
  )
)

(define-read-only (get-current-day)
  (/ stacks-block-height u144)
)

(define-read-only (calculate-bridge-efficiency)
  (let ((total-vol (var-get total-bridge-volume))
        (total-fees (var-get total-fees-collected)))
    (if (> total-vol u0)
      (/ (* total-fees u10000) total-vol)
      u0
    )
  )
)

(define-private (set-balance (who principal) (amount uint))
  (map-set token-balances who amount)
)

(define-private (update-chain-statistics (chain-identifier uint) (amount uint) (fee uint))
  (let ((current-stats (get-chain-statistics chain-identifier))
        (current-day (get-current-day))
        (daily-key {chain-id: chain-identifier, day: current-day})
        (current-daily (get-daily-statistics chain-identifier current-day)))
    
    (map-set bridge-statistics chain-identifier
      {
        total-volume: (+ (get total-volume current-stats) amount),
        transaction-count: (+ (get transaction-count current-stats) u1),
        total-fees-collected: (+ (get total-fees-collected current-stats) fee),
        last-activity: stacks-block-height
      }
    )
    
    (map-set daily-statistics daily-key
      {
        volume: (+ (get volume current-daily) amount),
        transactions: (+ (get transactions current-daily) u1),
        fees: (+ (get fees current-daily) fee)
      }
    )
    
    (var-set total-bridge-volume (+ (var-get total-bridge-volume) amount))
    (var-set total-bridge-transactions (+ (var-get total-bridge-transactions) u1))
    (var-set total-fees-collected (+ (var-get total-fees-collected) fee))
    true
  )
)

(define-private (update-validator-stats (validator principal))
  (let ((current-performance (get-validator-performance validator)))
    (map-set validator-performance validator
      {
        validations-count: (+ (get validations-count current-performance) u1),
        first-validation: (if (is-eq (get validations-count current-performance) u0) 
                            stacks-block-height 
                            (get first-validation current-performance)),
        last-validation: stacks-block-height
      }
    )
    true
  )
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) (err u403))
    (asserts! (> amount u0) err-invalid-amount)
    (let ((sender-balance (get-balance sender)))
      (asserts! (>= sender-balance amount) err-insufficient-balance)
      (set-balance sender (- sender-balance amount))
      (set-balance recipient (+ (get-balance recipient) amount))
      (print {action: "transfer", sender: sender, recipient: recipient, amount: amount, memo: memo})
      (ok true)
    )
  )
)

(define-public (mint (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (let ((recipient-balance (get-balance recipient))
          (new-total-supply (+ (var-get total-supply) amount)))
      (var-set total-supply new-total-supply)
      (set-balance recipient (+ recipient-balance amount))
      (print {action: "mint", recipient: recipient, amount: amount})
      (ok true)
    )
  )
)

(define-public (burn (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (let ((sender-balance (get-balance tx-sender)))
      (asserts! (>= sender-balance amount) err-insufficient-balance)
      (var-set total-supply (- (var-get total-supply) amount))
      (set-balance tx-sender (- sender-balance amount))
      (print {action: "burn", sender: tx-sender, amount: amount})
      (ok true)
    )
  )
)

(define-public (set-bridge-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set bridge-paused paused)
    (print {action: "bridge-pause-changed", paused: paused})
    (ok true)
  )
)

(define-public (add-supported-chain (chain-identifier uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set supported-chains chain-identifier true)
    (print {action: "chain-added", chain-identifier: chain-identifier})
    (ok true)
  )
)

(define-public (remove-supported-chain (chain-identifier uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set supported-chains chain-identifier false)
    (print {action: "chain-removed", chain-identifier: chain-identifier})
    (ok true)
  )
)

(define-public (add-validator (validator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set bridge-validators validator true)
    (print {action: "validator-added", validator: validator})
    (ok true)
  )
)

(define-public (remove-validator (validator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set bridge-validators validator false)
    (print {action: "validator-removed", validator: validator})
    (ok true)
  )
)

(define-public (update-bridge-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set bridge-fee new-fee)
    (print {action: "bridge-fee-updated", new-fee: new-fee})
    (ok true)
  )
)

(define-public (update-bridge-limits (min-amount uint) (max-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (< min-amount max-amount) err-invalid-amount)
    (var-set min-bridge-amount min-amount)
    (var-set max-bridge-amount max-amount)
    (print {action: "bridge-limits-updated", min-amount: min-amount, max-amount: max-amount})
    (ok true)
  )
)

(define-public (bridge-lock (amount uint) (recipient (buff 20)) (destination-chain uint))
  (begin
    (asserts! (not (var-get bridge-paused)) err-bridge-paused)
    (asserts! (is-chain-supported destination-chain) err-invalid-chain)
    (asserts! (>= amount (var-get min-bridge-amount)) err-invalid-amount)
    (asserts! (<= amount (var-get max-bridge-amount)) err-invalid-amount)
    (asserts! (> amount u0) err-invalid-amount)
    
    (let ((sender-balance (get-balance tx-sender))
          (total-amount (+ amount (var-get bridge-fee)))
          (tx-hash (keccak256 (concat 
            (concat (unwrap-panic (to-consensus-buff? tx-sender)) (unwrap-panic (to-consensus-buff? amount)))
            (concat recipient (unwrap-panic (to-consensus-buff? destination-chain)))
          ))))
      
      (asserts! (>= sender-balance total-amount) err-insufficient-balance)
      (asserts! (is-none (map-get? bridge-transactions {tx-hash: tx-hash, destination-chain: destination-chain})) err-duplicate-transaction)
      
      (set-balance tx-sender (- sender-balance total-amount))
      (set-balance contract-owner (+ (get-balance contract-owner) (var-get bridge-fee)))
      
      (map-set bridge-transactions 
        {tx-hash: tx-hash, destination-chain: destination-chain}
        {
          sender: tx-sender,
          recipient: recipient,
          amount: amount,
          timestamp: stacks-block-height,
          completed: false
        }
      )
      
      (update-chain-statistics destination-chain amount (var-get bridge-fee))
      
      (print {
        action: "bridge-lock",
        sender: tx-sender,
        recipient: recipient,
        amount: amount,
        destination-chain: destination-chain,
        tx-hash: tx-hash,
        fee: (var-get bridge-fee)
      })
      (ok tx-hash)
    )
  )
)

(define-public (bridge-unlock (tx-hash (buff 32)) (source-chain uint) (recipient principal) (amount uint))
  (begin
    (asserts! (not (var-get bridge-paused)) err-bridge-paused)
    (asserts! (is-validator tx-sender) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    
    (let ((withdrawal-key {recipient: recipient, tx-hash: tx-hash}))
      (asserts! (is-none (map-get? pending-withdrawals withdrawal-key)) err-duplicate-transaction)
      
      (map-set pending-withdrawals withdrawal-key
        {
          amount: amount,
          source-chain: source-chain,
          timestamp: stacks-block-height,
          claimed: false
        }
      )
      
      (map-set validator-signatures {tx-hash: tx-hash, validator: tx-sender} true)
      (update-validator-stats tx-sender)
      
      (print {
        action: "bridge-unlock-validated",
        validator: tx-sender,
        recipient: recipient,
        amount: amount,
        source-chain: source-chain,
        tx-hash: tx-hash
      })
      (ok true)
    )
  )
)

(define-public (claim-bridge-tokens (tx-hash (buff 32)))
  (begin
    (let ((withdrawal-key {recipient: tx-sender, tx-hash: tx-hash}))
      (match (map-get? pending-withdrawals withdrawal-key)
        withdrawal-data
          (begin
            (asserts! (not (get claimed withdrawal-data)) err-duplicate-transaction)
            (asserts! (>= (get timestamp withdrawal-data) (- stacks-block-height u144)) err-transaction-expired)
            
            (map-set pending-withdrawals withdrawal-key
              (merge withdrawal-data {claimed: true})
            )
            
            (let ((recipient-balance (get-balance tx-sender))
                  (claim-amount (get amount withdrawal-data)))
              (var-set total-supply (+ (var-get total-supply) claim-amount))
              (set-balance tx-sender (+ recipient-balance claim-amount))
              
              (print {
                action: "bridge-claim",
                recipient: tx-sender,
                amount: claim-amount,
                tx-hash: tx-hash
              })
              (ok claim-amount)
            )
          )
        err-invalid-recipient
      )
    )
  )
)

(define-public (emergency-withdraw (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (let ((contract-balance (get-balance (as-contract tx-sender))))
      (asserts! (>= contract-balance amount) err-insufficient-balance)
      (as-contract (transfer amount tx-sender recipient none))
    )
  )
)

(map-set token-balances contract-owner u1000000000000)
(map-set supported-chains u1 true)
(map-set supported-chains u56 true)
(map-set supported-chains u137 true)
(map-set bridge-validators contract-owner true)
(var-set bridge-launch-block stacks-block-height)
