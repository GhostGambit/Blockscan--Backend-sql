------------------------------------------------------------
-- SAMPLE DATA FOR TESTING SOLCHAIN
------------------------------------------------------------

-- Clear existing data (optional, for clean testing)
TRUNCATE TABLE transactions RESTART IDENTITY CASCADE;
TRUNCATE TABLE blocks RESTART IDENTITY CASCADE;
TRUNCATE TABLE token_holdings RESTART IDENTITY CASCADE;
TRUNCATE TABLE wallets RESTART IDENTITY CASCADE;
TRUNCATE TABLE tokens RESTART IDENTITY CASCADE;
TRUNCATE TABLE validators RESTART IDENTITY CASCADE;
TRUNCATE TABLE users RESTART IDENTITY CASCADE;

------------------------------------------------------------
-- USERS
------------------------------------------------------------
INSERT INTO users (username, email)
VALUES 
    ('alice', 'alice@example.com'),
    ('bob', 'bob@example.com'),
    ('charlie', 'charlie@example.com');

------------------------------------------------------------
-- WALLETS
------------------------------------------------------------
INSERT INTO wallets (address, user_id)
VALUES
    ('WALLET_ALICE',  (SELECT user_id FROM users WHERE username = 'alice')),
    ('WALLET_BOB',    (SELECT user_id FROM users WHERE username = 'bob')),
    ('WALLET_CHARLIE',(SELECT user_id FROM users WHERE username = 'charlie'));

------------------------------------------------------------
-- TOKENS
------------------------------------------------------------
INSERT INTO tokens (token_name, token_symbol, decimals, total_supply)
VALUES
    ('Solana', 'SOL', 9, 500000000),
    ('USD Coin', 'USDC', 6, 1000000000),
    ('Meme Token', 'MEME', 9, 100000000);

------------------------------------------------------------
-- VALIDATORS
------------------------------------------------------------
INSERT INTO validators (validator_name, commission)
VALUES
    ('Validator One', 5.00),
    ('Validator Two', 3.50);

------------------------------------------------------------
-- BLOCKS
------------------------------------------------------------
INSERT INTO blocks (previous_hash, block_hash, validator_id, timestamp)
VALUES
    (NULL, 'BLOCK_HASH_1', (SELECT validator_id FROM validators WHERE validator_name = 'Validator One'), NOW() - INTERVAL '10 minutes'),
    ('BLOCK_HASH_1', 'BLOCK_HASH_2', (SELECT validator_id FROM validators WHERE validator_name = 'Validator One'), NOW() - INTERVAL '5 minutes'),
    ('BLOCK_HASH_2', 'BLOCK_HASH_3', (SELECT validator_id FROM validators WHERE validator_name = 'Validator Two'), NOW());

------------------------------------------------------------
-- TOKEN HOLDINGS
------------------------------------------------------------
-- Alice holds some SOL and USDC
INSERT INTO token_holdings (wallet_id, token_id, amount)
VALUES
    ((SELECT wallet_id FROM wallets WHERE address = 'WALLET_ALICE'),
     (SELECT token_id FROM tokens WHERE token_symbol = 'SOL'),
     15.25),
    ((SELECT wallet_id FROM wallets WHERE address = 'WALLET_ALICE'),
     (SELECT token_id FROM tokens WHERE token_symbol = 'USDC'),
     250.75),

-- Bob holds MEME
    ((SELECT wallet_id FROM wallets WHERE address = 'WALLET_BOB'),
     (SELECT token_id FROM tokens WHERE token_symbol = 'MEME'),
     10000),

-- Charlie holds SOL
    ((SELECT wallet_id FROM wallets WHERE address = 'WALLET_CHARLIE'),
     (SELECT token_id FROM tokens WHERE token_symbol = 'SOL'),
     3.5);

------------------------------------------------------------
-- TRANSACTIONS
------------------------------------------------------------
-- Alice sends SOL to Bob in block 2
INSERT INTO transactions (tx_hash, from_wallet_id, to_wallet_id, block_id, token_id, amount, fee, timestamp)
VALUES
    ('TX_HASH_1',
     (SELECT wallet_id FROM wallets WHERE address = 'WALLET_ALICE'),
     (SELECT wallet_id FROM wallets WHERE address = 'WALLET_BOB'),
     (SELECT block_id FROM blocks WHERE block_hash = 'BLOCK_HASH_2'),
     (SELECT token_id FROM tokens WHERE token_symbol = 'SOL'),
     2.5,
     0.001,
     NOW() - INTERVAL '4 minutes'),

-- Bob sends MEME to Charlie in block 3
    ('TX_HASH_2',
     (SELECT wallet_id FROM wallets WHERE address = 'WALLET_BOB'),
     (SELECT wallet_id FROM wallets WHERE address = 'WALLET_CHARLIE'),
     (SELECT block_id FROM blocks WHERE block_hash = 'BLOCK_HASH_3'),
     (SELECT token_id FROM tokens WHERE token_symbol = 'MEME'),
     500,
     0.01,
     NOW() - INTERVAL '2 minutes'),

-- Alice receives USDC from outside in block 3
    ('TX_HASH_3',
     NULL,
     (SELECT wallet_id FROM wallets WHERE address = 'WALLET_ALICE'),
     (SELECT block_id FROM blocks WHERE block_hash = 'BLOCK_HASH_3'),
     (SELECT token_id FROM tokens WHERE token_symbol = 'USDC'),
     100,
     0.005,
     NOW() - INTERVAL '1 minute');
