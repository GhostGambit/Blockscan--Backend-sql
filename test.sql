SELECT * FROM users;
SELECT * FROM wallets;
SELECT * FROM tokens;
SELECT * FROM validators;
SELECT * FROM blocks;
SELECT * FROM token_holdings;
SELECT * FROM transactions;


-- Wallet overview
SELECT * FROM wallet_overview;

-- Wallet holdings view
SELECT * FROM wallet_holdings_view;

-- Transaction view
SELECT * FROM transaction_view;

-- Block overview
SELECT * FROM block_overview;

-- Token overview
SELECT * FROM token_overview;

-- Validator overview
SELECT * FROM validator_overview;


SELECT * FROM get_wallet_details('WALLET_ALICE');

SELECT * FROM get_wallet_holdings('WALLET_ALICE');

SELECT * FROM get_wallet_transactions('WALLET_ALICE', 20, 0);
