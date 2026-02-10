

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
(define-constant err-insufficient-signatures (err u109))
(define-constant err-already-signed (err u110))
(define-constant err-invalid-threshold (err u111))
(define-constant err-insufficient-allowance (err u112))

(define-data-var bridge-paused bool false)
(define-data-var total-supply uint u1000000000000)
(define-data-var token-name (string-ascii 32) "CrossBridge Token")
(define-data-var token-symbol (string-ascii 10) "CBT")
(define-data-var token-decimals uint u6)
(define-data-var bridge-fee uint u1000)
(define-data-var fee-recipient principal contract-owner)
(define-data-var min-bridge-amount uint u100000)
(define-data-var max-bridge-amount uint u100000000000)

(define-map token-balances principal uint)
(define-map allowances {owner: principal, spender: principal} uint)
(define-map supported-chains uint bool)
(define-map chain-fees uint uint)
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
(define-data-var validation-threshold uint u2)
(define-data-var active-validator-count uint u0)

(define-map transaction-signatures
  (buff 32)
  {
    signature-count: uint,
    validators: (list 10 principal)
  }
)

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

(define-read-only (get-allowance (owner principal) (spender principal))
  (default-to u0 (map-get? allowances {owner: owner, spender: spender}))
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

(define-read-only (get-effective-fee (chain-identifier uint))
  (default-to (var-get bridge-fee) (map-get? chain-fees chain-identifier))
)

(define-read-only (get-fee-recipient)
  (var-get fee-recipient)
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

(define-read-only (get-validation-threshold)
  (var-get validation-threshold)
)

(define-read-only (get-active-validator-count)
  (var-get active-validator-count)
)

(define-read-only (get-transaction-signatures (tx-hash (buff 32)))
  (default-to 
    {signature-count: u0, validators: (list)}
    (map-get? transaction-signatures tx-hash)
  )
)

(define-read-only (has-validator-signed (tx-hash (buff 32)) (validator principal))
  (default-to false (map-get? validator-signatures {tx-hash: tx-hash, validator: validator}))
)

(define-read-only (is-transaction-approved (tx-hash (buff 32)))
  (let ((sig-data (get-transaction-signatures tx-hash)))
    (>= (get signature-count sig-data) (var-get validation-threshold))
  )
)

(define-read-only (preview-bridge-lock (amount uint) (recipient (buff 20)) (destination-chain uint))
  (let (
        (paused (var-get bridge-paused))
        (chain-supported (is-chain-supported destination-chain))
        (min-amt (var-get min-bridge-amount))
        (max-amt (var-get max-bridge-amount))
        (valid-amount (and (> amount u0) (>= amount min-amt) (<= amount max-amt)))
        (sender tx-sender)
        (sender-balance (get-balance sender))
        (fee (default-to (var-get bridge-fee) (map-get? chain-fees destination-chain)))
        (total (+ amount fee))
        (hash (keccak256
                (concat
                  (concat (unwrap-panic (to-consensus-buff? sender)) (unwrap-panic (to-consensus-buff? amount)))
                  (concat recipient (unwrap-panic (to-consensus-buff? destination-chain)))
                )
              ))
       )
    {
      can-lock: (and (not paused) chain-supported valid-amount (>= sender-balance total)),
      fee: fee,
      total: total,
      tx-hash: hash
    }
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

(define-public (approve (spender principal) (amount uint))
  (begin
    (map-set allowances {owner: tx-sender, spender: spender} amount)
    (print {action: "approve", owner: tx-sender, spender: spender, amount: amount})
    (ok true)
  )
)

(define-public (transfer-from (amount uint) (owner principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (let ((owner-balance (get-balance owner))
          (allowance-key {owner: owner, spender: tx-sender})
          (current-allowance (default-to u0 (map-get? allowances allowance-key))))
      (asserts! (>= current-allowance amount) err-insufficient-allowance)
      (asserts! (>= owner-balance amount) err-insufficient-balance)
      (map-set allowances allowance-key (- current-allowance amount))
      (set-balance owner (- owner-balance amount))
      (set-balance recipient (+ (get-balance recipient) amount))
      (print {action: "transfer-from", spender: tx-sender, owner: owner, recipient: recipient, amount: amount, memo: memo})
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
    (let ((was-validator (is-validator validator)))
      (map-set bridge-validators validator true)
      (if (not was-validator)
        (var-set active-validator-count (+ (var-get active-validator-count) u1))
        true
      )
      (print {action: "validator-added", validator: validator})
      (ok true)
    )
  )
)

(define-public (remove-validator (validator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (let ((was-validator (is-validator validator)))
      (map-set bridge-validators validator false)
      (if was-validator
        (var-set active-validator-count (- (var-get active-validator-count) u1))
        true
      )
      (print {action: "validator-removed", validator: validator})
      (ok true)
    )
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

(define-public (set-chain-fee (chain-identifier uint) (fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set chain-fees chain-identifier fee)
    (print {action: "chain-fee-updated", chain-identifier: chain-identifier, fee: fee})
    (ok true)
  )
)

(define-public (set-fee-recipient (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set fee-recipient recipient)
    (print {action: "fee-recipient-updated", recipient: recipient})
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

(define-public (set-validation-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-threshold u0) err-invalid-threshold)
    (asserts! (<= new-threshold (var-get active-validator-count)) err-invalid-threshold)
    (var-set validation-threshold new-threshold)
    (print {action: "threshold-updated", new-threshold: new-threshold})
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
          (chain-fee (default-to (var-get bridge-fee) (map-get? chain-fees destination-chain)))
          (total-amount (+ amount chain-fee))
          (tx-hash (keccak256 (concat 
            (concat (unwrap-panic (to-consensus-buff? tx-sender)) (unwrap-panic (to-consensus-buff? amount)))
            (concat recipient (unwrap-panic (to-consensus-buff? destination-chain)))
          ))))
      
      (asserts! (>= sender-balance total-amount) err-insufficient-balance)
      (asserts! (is-none (map-get? bridge-transactions {tx-hash: tx-hash, destination-chain: destination-chain})) err-duplicate-transaction)
      
      (set-balance tx-sender (- sender-balance total-amount))
      (set-balance (var-get fee-recipient) (+ (get-balance (var-get fee-recipient)) chain-fee))
      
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
      
      (update-chain-statistics destination-chain amount chain-fee)
      
      (print {
        action: "bridge-lock",
        sender: tx-sender,
        recipient: recipient,
        amount: amount,
        destination-chain: destination-chain,
        tx-hash: tx-hash,
        fee: chain-fee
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
    (asserts! (not (has-validator-signed tx-hash tx-sender)) err-already-signed)
    
    (let ((withdrawal-key {recipient: recipient, tx-hash: tx-hash})
          (current-sigs (get-transaction-signatures tx-hash))
          (current-count (get signature-count current-sigs))
          (current-validators (get validators current-sigs))
          (new-count (+ current-count u1))
          (new-validators (unwrap! (as-max-len? (append current-validators tx-sender) u10) err-invalid-threshold)))
      
      (if (is-eq current-count u0)
        (map-set pending-withdrawals withdrawal-key
          {
            amount: amount,
            source-chain: source-chain,
            timestamp: stacks-block-height,
            claimed: false
          }
        )
        true
      )
      
      (map-set validator-signatures {tx-hash: tx-hash, validator: tx-sender} true)
      (map-set transaction-signatures tx-hash
        {
          signature-count: new-count,
          validators: new-validators
        }
      )
      (update-validator-stats tx-sender)
      
      (print {
        action: "bridge-unlock-validated",
        validator: tx-sender,
        recipient: recipient,
        amount: amount,
        source-chain: source-chain,
        tx-hash: tx-hash,
        signatures: new-count,
        threshold: (var-get validation-threshold)
      })
      (ok true)
    )
  )
)

(define-public (claim-bridge-tokens (tx-hash (buff 32)))
  (begin
    (asserts! (is-transaction-approved tx-hash) err-insufficient-signatures)
    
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
                  (claim-amount (get amount withdrawal-data))
                  (sig-data (get-transaction-signatures tx-hash)))
              (var-set total-supply (+ (var-get total-supply) claim-amount))
              (set-balance tx-sender (+ recipient-balance claim-amount))
              
              (print {
                action: "bridge-claim",
                recipient: tx-sender,
                amount: claim-amount,
                tx-hash: tx-hash,
                signatures: (get signature-count sig-data),
                validators: (get validators sig-data)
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
(var-set active-validator-count u1)
