------------------------------------------------------------
-- DROP WALLET FUNCTIONS
------------------------------------------------------------
DROP FUNCTION IF EXISTS get_wallet_details(TEXT);
DROP FUNCTION IF EXISTS get_wallet_holdings(TEXT);
DROP FUNCTION IF EXISTS get_wallet_transactions(TEXT, INT, INT);

------------------------------------------------------------
-- DROP BLOCK FUNCTIONS
------------------------------------------------------------
DROP FUNCTION IF EXISTS get_latest_blocks(INT);
DROP FUNCTION IF EXISTS get_block_details(INT);
DROP FUNCTION IF EXISTS get_block_transactions(INT);

------------------------------------------------------------
-- DROP TOKEN FUNCTIONS
------------------------------------------------------------
DROP FUNCTION IF EXISTS get_token_details(TEXT);
DROP FUNCTION IF EXISTS get_token_holders(TEXT);

------------------------------------------------------------
-- DROP VALIDATOR FUNCTIONS
------------------------------------------------------------
DROP FUNCTION IF EXISTS get_validator_details(INT);
DROP FUNCTION IF EXISTS get_validator_blocks(INT);

------------------------------------------------------------
-- DROP SEARCH FUNCTIONS
------------------------------------------------------------
DROP FUNCTION IF EXISTS search_wallet(TEXT);
DROP FUNCTION IF EXISTS search_transactions(TEXT);



SELECT proname, oidvectortypes(proargtypes) AS args
FROM pg_proc
WHERE pronamespace = 'public'::regnamespace;



SELECT proname, oidvectortypes(proargtypes) AS args
FROM pg_proc
WHERE proname LIKE 'get_wallet_holdings';

