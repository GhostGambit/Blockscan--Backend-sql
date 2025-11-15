------------------------------------------------------------
-- USERS TABLE
------------------------------------------------------------
CREATE TABLE users (
    user_id        SERIAL PRIMARY KEY,
    username       VARCHAR(50) NOT NULL,
    email          VARCHAR(100),
    created_at     TIMESTAMP DEFAULT NOW()
);

------------------------------------------------------------
-- WALLETS TABLE
------------------------------------------------------------
CREATE TABLE wallets (
    wallet_id      SERIAL PRIMARY KEY,
    address        VARCHAR(200) NOT NULL,
    user_id        INT,                    -- FK later
    created_at     TIMESTAMP DEFAULT NOW()
);

------------------------------------------------------------
-- TOKENS TABLE
------------------------------------------------------------
CREATE TABLE tokens (
    token_id       SERIAL PRIMARY KEY,
    token_name     VARCHAR(100) NOT NULL,
    token_symbol   VARCHAR(20)  NOT NULL,
    decimals       INT DEFAULT 9,
    total_supply   NUMERIC(38,0),
    created_at     TIMESTAMP DEFAULT NOW()
);

------------------------------------------------------------
-- TOKEN HOLDINGS TABLE
------------------------------------------------------------
CREATE TABLE token_holdings (
    holding_id     SERIAL PRIMARY KEY,
    wallet_id      INT NOT NULL,           -- FK later
    token_id       INT NOT NULL,           -- FK later
    amount         NUMERIC(38,10) DEFAULT 0,
    updated_at     TIMESTAMP DEFAULT NOW()
);

------------------------------------------------------------
-- VALIDATORS TABLE
------------------------------------------------------------
CREATE TABLE validators (
    validator_id   SERIAL PRIMARY KEY,
    validator_name VARCHAR(100) NOT NULL,
    commission     NUMERIC(5,2),
    created_at     TIMESTAMP DEFAULT NOW()
);

------------------------------------------------------------
-- BLOCKS TABLE
------------------------------------------------------------
CREATE TABLE blocks (
    block_id       SERIAL PRIMARY KEY,
    previous_hash  VARCHAR(256),
    block_hash     VARCHAR(256),
    validator_id   INT,                    -- FK later
    timestamp      TIMESTAMP DEFAULT NOW()
);

------------------------------------------------------------
-- TRANSACTIONS TABLE
------------------------------------------------------------
CREATE TABLE transactions (
    transaction_id     SERIAL PRIMARY KEY,
    tx_hash            VARCHAR(200) NOT NULL,
    from_wallet_id     INT,                -- FK later
    to_wallet_id       INT,                -- FK later
    block_id           INT,                -- FK later
    token_id           INT,                -- FK later
    amount             NUMERIC(38,10),
    fee                NUMERIC(38,10),
    timestamp          TIMESTAMP DEFAULT NOW()
);
