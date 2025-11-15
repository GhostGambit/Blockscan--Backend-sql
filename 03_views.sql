------------------------------------------------------------
-- WALLET OVERVIEW VIEW
------------------------------------------------------------
-- Shows wallet info + user + total tokens + total tx count
CREATE OR REPLACE VIEW wallet_overview AS
SELECT 
    w.wallet_id,
    w.address,
    u.username,
    COALESCE(SUM(th.amount), 0) AS total_token_balance,
    (
        SELECT COUNT(*)
        FROM transactions t
        WHERE t.from_wallet_id = w.wallet_id 
           OR t.to_wallet_id = w.wallet_id
    ) AS total_transactions,
    w.created_at
FROM wallets w
LEFT JOIN users u ON w.user_id = u.user_id
LEFT JOIN token_holdings th ON th.wallet_id = w.wallet_id
GROUP BY w.wallet_id, u.username;


------------------------------------------------------------
-- WALLET HOLDINGS VIEW
------------------------------------------------------------
-- Shows wallet → token → amount
CREATE OR REPLACE VIEW wallet_holdings_view AS
SELECT 
    w.address AS wallet_address,
    t.token_symbol,
    t.token_name,
    t.decimals,
    th.amount
FROM token_holdings th
JOIN wallets w ON th.wallet_id = w.wallet_id
JOIN tokens t ON th.token_id = t.token_id;


------------------------------------------------------------
-- TRANSACTION VIEW (FULLY RESOLVED VIEW)
------------------------------------------------------------
-- Shows all tx fields + from/to wallet addresses + token info
CREATE OR REPLACE VIEW transaction_view AS
SELECT 
    tx.transaction_id,
    tx.tx_hash,
    wf.address AS from_address,
    wt.address AS to_address,
    b.block_hash,
    tkn.token_symbol,
    tkn.token_name,
    tx.amount,
    tx.fee,
    tx.timestamp
FROM transactions tx
LEFT JOIN wallets wf ON tx.from_wallet_id = wf.wallet_id
LEFT JOIN wallets wt ON tx.to_wallet_id = wt.wallet_id
LEFT JOIN blocks b ON tx.block_id = b.block_id
LEFT JOIN tokens tkn ON tx.token_id = tkn.token_id;


------------------------------------------------------------
-- BLOCK OVERVIEW VIEW
------------------------------------------------------------
-- Shows blocks + validator name + tx count
CREATE OR REPLACE VIEW block_overview AS
SELECT 
    b.block_id,
    b.block_hash,
    b.previous_hash,
    v.validator_name,
    (
        SELECT COUNT(*)
        FROM transactions t
        WHERE t.block_id = b.block_id
    ) AS total_transactions,
    b.timestamp
FROM blocks b
LEFT JOIN validators v ON b.validator_id = v.validator_id;


------------------------------------------------------------
-- TOKEN OVERVIEW VIEW
------------------------------------------------------------
-- Shows tokens + number of holders + total supply + market-like data
CREATE OR REPLACE VIEW token_overview AS
SELECT 
    t.token_id,
    t.token_symbol,
    t.token_name,
    t.decimals,
    t.total_supply,
    (
        SELECT COUNT(DISTINCT wallet_id)
        FROM token_holdings th
        WHERE th.token_id = t.token_id
    ) AS total_holders,
    (
        SELECT COALESCE(SUM(amount),0)
        FROM token_holdings th
        WHERE th.token_id = t.token_id
    ) AS circulating_supply,
    t.created_at
FROM tokens t;


------------------------------------------------------------
-- VALIDATOR OVERVIEW VIEW
------------------------------------------------------------
-- Shows validator ranking + block count + commission
CREATE OR REPLACE VIEW validator_overview AS
SELECT 
    v.validator_id,
    v.validator_name,
    v.commission,
    (
        SELECT COUNT(*)
        FROM blocks b
        WHERE b.validator_id = v.validator_id
    ) AS total_blocks_produced,
    v.created_at
FROM validators v;
