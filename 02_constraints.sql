------------------------------------------------------------
-- FOREIGN KEYS
------------------------------------------------------------

-- Wallets → Users
ALTER TABLE wallets
ADD CONSTRAINT fk_wallet_user
FOREIGN KEY (user_id)
REFERENCES users(user_id)
ON DELETE SET NULL;

-- Token Holdings → Wallets
ALTER TABLE token_holdings
ADD CONSTRAINT fk_holding_wallet
FOREIGN KEY (wallet_id)
REFERENCES wallets(wallet_id)
ON DELETE CASCADE;

-- Token Holdings → Tokens
ALTER TABLE token_holdings
ADD CONSTRAINT fk_holding_token
FOREIGN KEY (token_id)
REFERENCES tokens(token_id)
ON DELETE CASCADE;

-- Transactions → Wallets (from wallet)
ALTER TABLE transactions
ADD CONSTRAINT fk_tx_from_wallet
FOREIGN KEY (from_wallet_id)
REFERENCES wallets(wallet_id)
ON DELETE SET NULL;

-- Transactions → Wallets (to wallet)
ALTER TABLE transactions
ADD CONSTRAINT fk_tx_to_wallet
FOREIGN KEY (to_wallet_id)
REFERENCES wallets(wallet_id)
ON DELETE SET NULL;

-- Transactions → Blocks
ALTER TABLE transactions
ADD CONSTRAINT fk_tx_block
FOREIGN KEY (block_id)
REFERENCES blocks(block_id)
ON DELETE CASCADE;

-- Transactions → Tokens
ALTER TABLE transactions
ADD CONSTRAINT fk_tx_token
FOREIGN KEY (token_id)
REFERENCES tokens(token_id)
ON DELETE SET NULL;

-- Blocks → Validators
ALTER TABLE blocks
ADD CONSTRAINT fk_block_validator
FOREIGN KEY (validator_id)
REFERENCES validators(validator_id)
ON DELETE SET NULL;


------------------------------------------------------------
-- UNIQUE CONSTRAINTS
------------------------------------------------------------

-- Wallet address must be unique
ALTER TABLE wallets
ADD CONSTRAINT unique_wallet_address
UNIQUE (address);

-- Token symbol must be unique
ALTER TABLE tokens
ADD CONSTRAINT unique_token_symbol
UNIQUE (token_symbol);

-- Token name should also be unique
ALTER TABLE tokens
ADD CONSTRAINT unique_token_name
UNIQUE (token_name);

-- Each block hash must be unique
ALTER TABLE blocks
ADD CONSTRAINT unique_block_hash
UNIQUE (block_hash);

-- Transaction hash must be unique
ALTER TABLE transactions
ADD CONSTRAINT unique_tx_hash
UNIQUE (tx_hash);


------------------------------------------------------------
-- CHECK CONSTRAINTS
------------------------------------------------------------

-- Token decimals must be >= 0 and <= 18
ALTER TABLE tokens
ADD CONSTRAINT check_token_decimals
CHECK (decimals >= 0 AND decimals <= 18);

-- Amount in token holdings cannot be negative
ALTER TABLE token_holdings
ADD CONSTRAINT check_holding_amount
CHECK (amount >= 0);

-- Transaction amount must be positive
ALTER TABLE transactions
ADD CONSTRAINT check_tx_amount
CHECK (amount >= 0);

-- Fee must be positive or zero
ALTER TABLE transactions
ADD CONSTRAINT check_tx_fee
CHECK (fee >= 0);


------------------------------------------------------------
-- INDEXES (for SPEED)
------------------------------------------------------------

-- Wallet lookup speed
CREATE INDEX idx_wallet_address ON wallets(address);

-- Token symbol search speed
CREATE INDEX idx_token_symbol ON tokens(token_symbol);

-- Block hash search
CREATE INDEX idx_block_hash ON blocks(block_hash);

-- Wallet-based transaction queries
CREATE INDEX idx_tx_from_wallet ON transactions(from_wallet_id);
CREATE INDEX idx_tx_to_wallet   ON transactions(to_wallet_id);

-- Transaction hash search
CREATE INDEX idx_tx_hash ON transactions(tx_hash);

-- Block timestamp search
CREATE INDEX idx_block_timestamp ON blocks(timestamp);

-- Transaction timestamp search
CREATE INDEX idx_tx_timestamp ON transactions(timestamp);
