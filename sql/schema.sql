-- Practice database of a fictional UAE acquirer. SQLite dialect.
-- Amounts are integers in minor units: 12550 is AED 125.50. Columns: data/README.md

CREATE TABLE merchants (merchant_id TEXT PRIMARY KEY, name TEXT NOT NULL, mcc TEXT NOT NULL, city TEXT, emirate TEXT, channel TEXT,
  pricing_model TEXT, msc_rate_bp INTEGER, markup_bp INTEGER, settlement_cycle TEXT, onboarded_on TEXT);

CREATE TABLE terminals (terminal_id TEXT PRIMARY KEY, merchant_id TEXT NOT NULL REFERENCES merchants, model TEXT, kernel_list TEXT,
  installed_on TEXT, software_updated_on TEXT);

CREATE TABLE card_ranges (bin6 TEXT PRIMARY KEY, brand TEXT, is_jaywan INTEGER, cobadge_partner TEXT, issuer_country TEXT,
  card_type TEXT, product TEXT, note TEXT);

CREATE TABLE interchange_rules (rule_id INTEGER PRIMARY KEY, section TEXT, segment TEXT, mcc TEXT, product TEXT, channel TEXT,
  rate_bp INTEGER, cap_fils INTEGER, fixed_fils INTEGER);

CREATE TABLE authorisations (auth_id INTEGER PRIMARY KEY, mti TEXT, processing_code TEXT, original_auth_id INTEGER REFERENCES authorisations,
  terminal_id TEXT REFERENCES terminals, ts_utc TEXT, pan_token TEXT, masked_pan TEXT, bin6 TEXT, network TEXT, card_type TEXT,
  issuer_country TEXT, entry_mode TEXT, amount INTEGER, currency TEXT, amount_aed INTEGER, response_code TEXT, approval_code TEXT,
  stan TEXT, rrn TEXT);

CREATE TABLE presentments (clearing_id INTEGER PRIMARY KEY, auth_id INTEGER REFERENCES authorisations, terminal_id TEXT, merchant_id TEXT,
  network TEXT, pan_token TEXT, masked_pan TEXT, bin6 TEXT, entry_mode TEXT, processing_code TEXT, amount INTEGER, currency TEXT,
  interchange INTEGER, scheme_fee INTEGER, approval_code TEXT, rrn TEXT, cleared_at_utc TEXT, clearing_date TEXT, settlement_date TEXT);

CREATE TABLE scheme_settlement (network TEXT, settlement_date TEXT, presentment_count INTEGER, gross INTEGER, interchange INTEGER,
  scheme_fees INTEGER, net INTEGER, PRIMARY KEY (network, settlement_date));

CREATE TABLE merchant_payouts (payout_id TEXT PRIMARY KEY, merchant_id TEXT REFERENCES merchants, settlement_date TEXT, payout_date TEXT,
  gross INTEGER, msc INTEGER, chargebacks INTEGER, net INTEGER);

CREATE TABLE disputes (dispute_id TEXT PRIMARY KEY, clearing_id INTEGER REFERENCES presentments, network TEXT, reason_code TEXT,
  stage TEXT, opened_on TEXT, stage_date TEXT, due_by TEXT, amount INTEGER, outcome TEXT);
