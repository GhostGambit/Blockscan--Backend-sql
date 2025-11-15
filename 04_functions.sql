------------------------------------------------------------
-- WALLET FUNCTIONS
------------------------------------------------------------

------------------------------------------------------------
-- 1) get_wallet_details
------------------------------------------------------------
CREATE OR REPLACE FUNCTION get_wallet_details(wallet_in TEXT)
RETURNS TABLE (
    wallet_id INT,
    address TEXT,
    username TEXT,
    total_token_balance NUMERIC,
    total_transactions INT,
    created_at TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        w.wallet_id,
        w.address,
        w.username,
        w.total_token_balance,
        w.total_transactions,
        w.created_at
    FROM wallet_overview w
    WHERE w.address = wallet_in;
END;
$$ LANGUAGE plpgsql;



------------------------------------------------------------
-- 2) get_wallet_holdings
------------------------------------------------------------
CREATE OR REPLACE FUNCTION get_wallet_holdings(wallet_in TEXT)
RETURNS TABLE (
    address TEXT,
    token_symbol TEXT,
    token_name TEXT,
    decimals INT,
    amount NUMERIC
)
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        w.address,
        t.token_symbol,
        t.token_name,
        t.decimals,
        th.amount
    FROM token_holdings th
    JOIN wallets w ON th.wallet_id = w.wallet_id
    JOIN tokens t ON th.token_id = t.token_id
    WHERE w.address = wallet_in;
END;
$$ LANGUAGE plpgsql;



------------------------------------------------------------
-- 3) get_wallet_transactions
------------------------------------------------------------
CREATE OR REPLACE FUNCTION get_wallet_transactions(
    wallet_in TEXT,
    limit_in INT DEFAULT 20,
    offset_in INT DEFAULT 0
)
RETURNS TABLE (
    transaction_id INT,
    tx_hash TEXT,
    from_address TEXT,
    to_address TEXT,
    block_hash TEXT,
    token_symbol TEXT,
    token_name TEXT,
    amount NUMERIC,
    fee NUMERIC,
    txn_timestamp TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        t.transaction_id,
        t.tx_hash,
        t.from_address,
        t.to_address,
        t.block_hash,
        t.token_symbol,
        t.token_name,
        t.amount,
        t.fee,
        t.timestamp AS txn_timestamp
    FROM transaction_view t
    WHERE t.from_address = wallet_in
       OR t.to_address = wallet_in
    ORDER BY t.timestamp DESC
    LIMIT limit_in OFFSET offset_in;
END;
$$ LANGUAGE plpgsql;




------------------------------------------------------------
-- BLOCK FUNCTIONS
------------------------------------------------------------

-- 4. LATEST BLOCKS
CREATE OR REPLACE FUNCTION get_latest_blocks(limit_in INT)
RETURNS TABLE (
    block_id INT,
    block_hash TEXT,
    previous_hash TEXT,
    validator_name TEXT,
    total_transactions INT,
    block_timestamp TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT *
    FROM block_overview
    ORDER BY block_timestamp DESC
    LIMIT limit_in;
END;
$$ LANGUAGE plpgsql;



-- 5. BLOCK DETAILS (single block)
CREATE OR REPLACE FUNCTION get_block_details(block_id_in INT)
RETURNS TABLE (
    block_id INT,
    block_hash TEXT,
    previous_hash TEXT,
    validator_name TEXT,
    total_transactions INT,
    block_timestamp TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT *
    FROM block_overview
    WHERE block_id = block_id_in;
END;
$$ LANGUAGE plpgsql;



-- 6. BLOCK → ALL TRANSACTIONS
CREATE OR REPLACE FUNCTION get_block_transactions(block_id_in INT)
RETURNS TABLE (
    transaction_id INT,
    tx_hash TEXT,
    from_address TEXT,
    to_address TEXT,
    block_hash TEXT,
    token_symbol TEXT,
    token_name TEXT,
    amount NUMERIC,
    fee NUMERIC,
    txn_timestamp TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT *
    FROM transaction_view
    WHERE block_hash = (
        SELECT block_hash FROM blocks WHERE block_id = block_id_in
    )
    ORDER BY txn_timestamp DESC;
END;
$$ LANGUAGE plpgsql;




------------------------------------------------------------
-- TOKEN FUNCTIONS
------------------------------------------------------------

-- 7. TOKEN DETAILS
CREATE OR REPLACE FUNCTION get_token_details(symbol_in TEXT)
RETURNS TABLE (
    token_id INT,
    token_symbol TEXT,
    token_name TEXT,
    decimals INT,
    total_supply NUMERIC,
    total_holders INT,
    circulating_supply NUMERIC,
    created_at TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT *
    FROM token_overview
    WHERE token_symbol = symbol_in;
END;
$$ LANGUAGE plpgsql;



-- 8. TOKEN HOLDERS LIST
CREATE OR REPLACE FUNCTION get_token_holders(symbol_in TEXT)
RETURNS TABLE (
    address TEXT,
    token_symbol TEXT,
    token_name TEXT,
    decimals INT,
    amount NUMERIC
)
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        w.address,
        t.token_symbol,
        t.token_name,
        t.decimals,
        th.amount
    FROM token_holdings th
    JOIN wallets w ON th.wallet_id = w.wallet_id
    JOIN tokens t ON th.token_id = t.token_id
    WHERE t.token_symbol = symbol_in
    ORDER BY th.amount DESC;
END;
$$ LANGUAGE plpgsql;




------------------------------------------------------------
-- VALIDATOR FUNCTIONS
------------------------------------------------------------

-- 9. VALIDATOR DETAILS
CREATE OR REPLACE FUNCTION get_validator_details(validator_id_in INT)
RETURNS TABLE (
    validator_id INT,
    validator_name TEXT,
    commission NUMERIC,
    total_blocks_produced INT,
    created_at TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT *
    FROM validator_overview
    WHERE validator_id = validator_id_in;
END;
$$ LANGUAGE plpgsql;



-- 10. VALIDATOR → BLOCKS
CREATE OR REPLACE FUNCTION get_validator_blocks(validator_id_in INT)
RETURNS TABLE (
    block_id INT,
    block_hash TEXT,
    previous_hash TEXT,
    validator_name TEXT,
    total_transactions INT,
    block_timestamp TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT *
    FROM block_overview
    WHERE validator_name = (
        SELECT validator_name FROM validators WHERE validator_id = validator_id_in
    )
    ORDER BY block_timestamp DESC;
END;
$$ LANGUAGE plpgsql;




------------------------------------------------------------
-- SEARCH FUNCTIONS
------------------------------------------------------------



------------------------------------------------------------
-- 4) search_wallet
------------------------------------------------------------
CREATE OR REPLACE FUNCTION search_wallet(query_in TEXT)
RETURNS TABLE (
    address TEXT,
    username TEXT,
    total_token_balance NUMERIC,
    total_transactions INT
)
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        w.address,
        w.username,
        w.total_token_balance,
        w.total_transactions
    FROM wallet_overview w
    WHERE w.address ILIKE '%' || query_in || '%';
END;
$$ LANGUAGE plpgsql;



------------------------------------------------------------
-- 5) search_transactions
------------------------------------------------------------
CREATE OR REPLACE FUNCTION search_transactions(query_in TEXT)
RETURNS TABLE (
    tx_hash TEXT,
    from_address TEXT,
    to_address TEXT,
    token_symbol TEXT,
    amount NUMERIC,
    txn_timestamp TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        t.tx_hash,
        t.from_address,
        t.to_address,
        t.token_symbol,
        t.amount,
        t.timestamp AS txn_timestamp
    FROM transaction_view t
    WHERE t.tx_hash ILIKE '%' || query_in || '%';
END;
$$ LANGUAGE plpgsql;
