-- Data model of an acquirer: Tidewell Payments, a fictional company.
-- 37 tables, 3 views, 24 triggers. https://elikalinn.com/resources/acquirer-system-specification/
--
-- Load it:            sqlite3 acquirer.db < acquirer-spec-data-model.sql
-- Add the example:    sqlite3 acquirer.db < acquirer-spec-sample-data.sql
-- In DB Browser for SQLite: new database, tab Execute SQL, open the file, run it, write changes.
-- Needs SQLite 3.15 or later. Tested with 3.49.
--
-- Amounts are whole numbers of minor units: 24500 is AED 245.00.
-- Columns that end in _utc are UTC. Dates without a time are business dates in Dubai.
-- Card numbers are not in this database. Names of fields are neutral, not those of a network's format.
-- The database refuses forbidden changes of state itself. To load many finished rows from
-- another system, drop the triggers whose names end in _first_state and create them again afterwards.
-- Free to use and change, with attribution to elikalinn.com.

PRAGMA foreign_keys = ON;


-- ============================================================================
-- 1. Merchants and terminals: who may accept cards, where, on what terms
-- ============================================================================

-- Merchant. A company that has a contract with Tidewell, or has asked for one
-- Owner: Merchant onboarding. Kept: 5 years after the relationship ends. Card data: No; personal data.
CREATE TABLE merchants (
  merchant_id TEXT PRIMARY KEY NOT NULL,                                          -- Number of the merchant, never reused
  legal_name TEXT NOT NULL,                                                       -- Name on the trade licence
  trading_name TEXT NOT NULL,                                                     -- Name customers know
  trade_licence_no TEXT NOT NULL UNIQUE,                                          -- Licence number, as text
  licence_expires_on TEXT NOT NULL CHECK (date(licence_expires_on) = licence_expires_on), -- A licence that has expired stops new contracts, not payouts already earned
  tax_registration_no TEXT,                                                       -- VAT registration number, 15 digits as text; empty if not registered
  risk_class TEXT NOT NULL CHECK (risk_class IN ('low', 'medium', 'high')),       -- Result of underwriting
  status TEXT NOT NULL CHECK (status IN ('application', 'approved', 'declined', 'active', 'suspended', 'terminated', 'closed')), -- Life cycle of the merchant
  applied_on TEXT NOT NULL CHECK (date(applied_on) = applied_on),                 -- Date of the complete application
  onboarded_on TEXT CHECK (date(onboarded_on) = onboarded_on),                    -- Date of the first active day
  terminated_on TEXT CHECK (date(terminated_on) = terminated_on),                 -- Date of the decision to end the relationship
  termination_reason TEXT,                                                        -- Contractual ground, never a suspicion report
  network_lists_reported_on TEXT CHECK (date(network_lists_reported_on) = network_lists_reported_on)  -- Date of the entry in the networks' lists of terminated merchants
);

-- Outlet. A shop or a web shop of a merchant
-- Owner: Merchant onboarding. Kept: 5 years after the relationship ends. Card data: No.
CREATE TABLE outlets (
  outlet_id TEXT PRIMARY KEY NOT NULL,                          -- Number of the outlet
  merchant_id TEXT NOT NULL REFERENCES merchants,               -- Whose outlet it is
  name TEXT NOT NULL,                                           -- Name of the outlet
  descriptor TEXT NOT NULL,                                     -- Name the cardholder will read on the statement
  mcc TEXT NOT NULL,                                            -- Merchant category code, 4 digits, as text
  channel TEXT NOT NULL CHECK (channel IN ('pos', 'ecom')),     -- Till or web shop. A shop with both has two outlets
  city TEXT NOT NULL,                                           -- City
  emirate TEXT NOT NULL,                                        -- One of the seven emirates
  opened_on TEXT NOT NULL CHECK (date(opened_on) = opened_on),  -- First day
  closed_on TEXT CHECK (date(closed_on) = closed_on)            -- Last day; empty while open
);

-- Contract. One version of the agreement with a merchant
-- Owner: Legal and sales. Kept: 5 years after the relationship ends. Card data: No.
CREATE TABLE contracts (
  contract_id TEXT PRIMARY KEY NOT NULL,                                          -- Number of this version
  merchant_id TEXT NOT NULL REFERENCES merchants,                                 -- The merchant
  version_no INTEGER NOT NULL,                                                    -- 1, 2, 3 … A change is a new version, never an edit
  price_plan_id TEXT NOT NULL REFERENCES price_plans,                             -- Prices of this version
  settlement_cycle TEXT NOT NULL CHECK (settlement_cycle IN ('S+0', 'S+1')),      -- Paid on the day the network settles, or one business day later
  reserve_bp INTEGER NOT NULL CHECK (reserve_bp BETWEEN 0 AND 10000),             -- Share of each payout kept as rolling reserve; 0 for none
  reserve_days INTEGER NOT NULL,                                                  -- How long each reserved amount is kept
  refund_limit INTEGER NOT NULL CHECK (typeof(refund_limit) IN ('integer', 'null')), -- A refund above this amount needs a second person
  signed_on TEXT NOT NULL CHECK (date(signed_on) = signed_on),                    -- Date of the last signature
  valid_from TEXT NOT NULL CHECK (date(valid_from) = valid_from),                 -- First business date
  valid_to TEXT CHECK (date(valid_to) = valid_to),                                -- Last business date; empty for the current version
  UNIQUE (merchant_id, version_no),
  CHECK (valid_to IS NULL OR valid_to >= valid_from)
);

-- Price plan. A named set of prices for merchants
-- Owner: Pricing. Kept: 5 years after the relationship ends. Card data: No.
CREATE TABLE price_plans (
  price_plan_id TEXT PRIMARY KEY NOT NULL,                                   -- Number of the plan
  name TEXT NOT NULL,                                                        -- Name used in offers
  pricing_model TEXT NOT NULL CHECK (pricing_model IN ('blended', 'ic++')),  -- One rate for all cards, or interchange plus scheme fee plus markup
  valid_from TEXT NOT NULL CHECK (date(valid_from) = valid_from),            -- First business date
  valid_to TEXT CHECK (date(valid_to) = valid_to),                           -- Last business date
  approved_by TEXT NOT NULL REFERENCES users                                 -- Who approved it
);

-- Price rate. One line of a price plan
-- Owner: Pricing. Kept: 5 years after the relationship ends. Card data: No.
CREATE TABLE price_rates (
  price_rate_id TEXT PRIMARY KEY NOT NULL,                                        -- Number of the line
  price_plan_id TEXT NOT NULL REFERENCES price_plans,                             -- The plan
  card_type TEXT NOT NULL CHECK (card_type IN ('debit', 'prepaid', 'credit', 'any')), -- Card type the line is for
  channel TEXT NOT NULL CHECK (channel IN ('pos', 'ecom', 'any')),                -- Channel the line is for
  msc_rate_bp INTEGER CHECK (msc_rate_bp BETWEEN 0 AND 10000),                    -- Blended merchant service charge, 140 = 1.40%
  markup_bp INTEGER CHECK (markup_bp BETWEEN 0 AND 10000),                        -- Markup for ic++; empty for blended
  fixed_fee INTEGER NOT NULL CHECK (typeof(fixed_fee) IN ('integer', 'null')),    -- Fixed amount for each transaction; 0 for none
  UNIQUE (price_plan_id, card_type, channel)
);

-- Merchant bank account. An account to which payouts go
-- Owner: Merchant settlement. Kept: 5 years after the relationship ends. Card data: No; personal data.
CREATE TABLE merchant_bank_accounts (
  bank_account_id TEXT PRIMARY KEY NOT NULL,                                   -- Number of the record
  merchant_id TEXT NOT NULL REFERENCES merchants,                              -- The merchant
  iban TEXT NOT NULL,                                                          -- IBAN without spaces
  account_name TEXT NOT NULL,                                                  -- Must agree with the legal name
  status TEXT NOT NULL CHECK (status IN ('proposed', 'confirmed', 'closed')),  -- Only a confirmed account is paid
  proposed_by TEXT NOT NULL REFERENCES users,                                  -- Who entered it
  confirmed_by TEXT REFERENCES users,                                          -- Who called the merchant back; never the same person
  valid_from TEXT NOT NULL CHECK (date(valid_from) = valid_from),              -- First payout date
  valid_to TEXT CHECK (date(valid_to) = valid_to),                             -- Last payout date
  CHECK (confirmed_by IS NULL OR confirmed_by <> proposed_by),
  CHECK (status <> 'confirmed' OR confirmed_by IS NOT NULL)
);

-- Terminal. A logical terminal (TID) that belongs to one outlet. The device behind it is in the terminal ledger
-- Owner: Terminal operations. Kept: 5 years after the relationship ends. Card data: No.
CREATE TABLE terminals (
  terminal_id TEXT PRIMARY KEY NOT NULL,                                          -- TID, 8 characters, never reused
  outlet_id TEXT NOT NULL REFERENCES outlets,                                     -- Where it takes payments
  model TEXT NOT NULL CHECK (model IN ('P1', 'P2', 'P3', 'S1', 'ECOM')),          -- Android, countertop, portable, SoftPOS, payment page
  serial_no TEXT,                                                                 -- Serial number of the device now behind the TID; empty for SoftPOS and web
  software_version TEXT,                                                          -- Version last reported by the device
  parameter_version TEXT,                                                         -- Parameter set last confirmed by the device
  status TEXT NOT NULL CHECK (status IN ('registered', 'ready', 'active', 'suspended', 'closed')), -- Life cycle of the terminal
  installed_on TEXT CHECK (date(installed_on) = installed_on),                    -- Date of the first approved test transaction
  closed_on TEXT CHECK (date(closed_on) = closed_on)                              -- Date after the last batch was accepted
);


-- ============================================================================
-- 2. Payments: what the customer did at the till or in the web shop
-- ============================================================================

-- Card range. A range of card numbers with the same issuer and product
-- Owner: Reference data. Kept: Until replaced, plus 5 years. Card data: No.
CREATE TABLE card_ranges (
  bin6 TEXT PRIMARY KEY NOT NULL,                                               -- First six digits. A production table holds ranges of other lengths and finds the longest match
  brand TEXT NOT NULL CHECK (brand IN ('Visa', 'Mastercard', 'Jaywan')),        -- Brand on the card
  is_jaywan INTEGER NOT NULL CHECK (is_jaywan IN (0, 1)),                       -- 1 if the card can be processed by Jaywan
  cobadge_partner TEXT CHECK (cobadge_partner IN ('Visa', 'Mastercard')),       -- Second brand on a co-badged card
  issuer_country TEXT NOT NULL,                                                 -- ISO 3166 alpha-3
  card_type TEXT NOT NULL CHECK (card_type IN ('debit', 'prepaid', 'credit')),  -- Card type
  product TEXT NOT NULL,                                                        -- Product, as the interchange rule needs it
  source TEXT NOT NULL                                                          -- File and date the range came from
);

-- Card token. The value that stands for a card number. The number itself is in the vault, outside this database
-- Owner: Payment security. Kept: Until expiry of the card, or 13 months unused. Card data: Masked number only.
CREATE TABLE card_tokens (
  pan_token TEXT PRIMARY KEY NOT NULL,                                            -- Tidewell's token; no way back to the card number without the vault
  bin6 TEXT NOT NULL REFERENCES card_ranges,                                      -- First six digits
  masked_pan TEXT NOT NULL,                                                       -- First six and last four digits, the rest as asterisks
  expiry TEXT NOT NULL,                                                           -- YYYY-MM
  kind TEXT NOT NULL CHECK (kind IN ('card', 'network_token')),                   -- Whether the vault holds a card number or a token of the network
  created_at_utc TEXT NOT NULL CHECK (datetime(created_at_utc) = created_at_utc), -- First use
  deleted_at_utc TEXT CHECK (datetime(deleted_at_utc) = deleted_at_utc)           -- Set when the vault deleted the number
);

-- Payment. What the shop asked for: one order, one amount, one result
-- Owner: Payment operations. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE payments (
  payment_id TEXT PRIMARY KEY NOT NULL,                                           -- Number the merchant sees; same form as in the gateway API
  terminal_id TEXT NOT NULL REFERENCES terminals,                                 -- Terminal or payment page
  merchant_reference TEXT NOT NULL,                                               -- The shop's order or receipt number; not unique by itself
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Amount asked
  currency TEXT NOT NULL CHECK (currency IN ('AED', 'SAR', 'QAR', 'USD', 'KWD', 'BHD', 'OMR')), -- Currency of the amount, as in the gateway API
  capture_mode TEXT NOT NULL CHECK (capture_mode IN ('automatic', 'manual')),     -- Capture at once, or when the shop says so
  amount_captured INTEGER NOT NULL CHECK (typeof(amount_captured) IN ('integer', 'null')), -- Sum of the captures
  amount_released INTEGER NOT NULL CHECK (typeof(amount_released) IN ('integer', 'null')), -- Part that will never be captured
  amount_refunded INTEGER NOT NULL CHECK (typeof(amount_refunded) IN ('integer', 'null')), -- Sum of refunds the issuer has accepted
  status TEXT NOT NULL CHECK (status IN ('processing', 'authorised', 'declined', 'partially_captured', 'captured', 'voided', 'expired', 'partially_refunded', 'refunded')), -- Life cycle of the payment
  created_at_utc TEXT NOT NULL CHECK (datetime(created_at_utc) = created_at_utc), -- When the request arrived
  expires_at_utc TEXT CHECK (datetime(expires_at_utc) = expires_at_utc),          -- When an approval without capture ends
  CHECK (amount > 0),
  CHECK (amount_captured + amount_released <= amount),
  CHECK (amount_refunded <= amount_captured)
);

-- Payment attempt. One try to get the payment approved, with one card over one network
-- Owner: Payment operations. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE payment_attempts (
  attempt_id TEXT PRIMARY KEY NOT NULL,                                           -- Number of the attempt
  payment_id TEXT NOT NULL REFERENCES payments,                                   -- The payment
  attempt_no INTEGER NOT NULL,                                                    -- 1, 2, 3 …
  reason TEXT NOT NULL CHECK (reason IN ('first', 'step_up', 'after_timeout', 'after_decline')), -- Why there is an attempt
  pan_token TEXT NOT NULL REFERENCES card_tokens,                                 -- The card; may differ between attempts
  network TEXT NOT NULL CHECK (network IN ('Visa', 'Mastercard', 'Jaywan')),      -- Network this attempt took
  entry_mode TEXT NOT NULL CHECK (entry_mode IN ('chip', 'contactless', 'magstripe', 'ecom')), -- How the card was read
  outcome TEXT CHECK (outcome IN ('approved', 'declined', 'timed_out', 'not_sent')), -- Empty while the answer is awaited
  started_at_utc TEXT NOT NULL CHECK (datetime(started_at_utc) = started_at_utc), -- Start
  finished_at_utc TEXT CHECK (datetime(finished_at_utc) = finished_at_utc),       -- End
  UNIQUE (payment_id, attempt_no)
);

-- Authorisation. One request to the issuer and its answer
-- Owner: Authorisation host. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE authorisations (
  auth_id INTEGER PRIMARY KEY,                                                -- Number of the message pair
  attempt_id TEXT REFERENCES payment_attempts,                                -- Set for a purchase
  refund_id TEXT REFERENCES refunds,                                          -- Set for a refund. Exactly one of the two is set
  mti TEXT NOT NULL CHECK (mti IN ('0100')),                                  -- Message type of the request
  processing_code TEXT NOT NULL CHECK (processing_code IN ('00', '20')),      -- 00 purchase, 20 refund
  terminal_id TEXT NOT NULL REFERENCES terminals,                             -- Terminal in the message
  network TEXT NOT NULL CHECK (network IN ('Visa', 'Mastercard', 'Jaywan')),  -- Network the message went to
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),      -- Amount asked
  currency TEXT NOT NULL,                                                     -- Currency
  stan TEXT NOT NULL,                                                         -- System trace audit number, 6 digits
  rrn TEXT NOT NULL,                                                          -- Retrieval reference number, 12 digits
  ts_utc TEXT NOT NULL CHECK (datetime(ts_utc) = ts_utc),                     -- When the request left the host
  answered_at_utc TEXT CHECK (datetime(answered_at_utc) = answered_at_utc),   -- Empty after a time-out
  response_code TEXT,                                                         -- Two characters; empty after a time-out
  approval_code TEXT,                                                         -- Six characters when approved
  answered_by TEXT CHECK (answered_by IN ('issuer', 'network')),              -- Who decided: the issuer, or the network in its place
  network_transaction_id TEXT,                                                -- Reference given by the network; later messages must carry it
  CHECK ((attempt_id IS NULL) <> (refund_id IS NULL)),
  CHECK (length(rrn) = 12),
  CHECK (length(stan) = 6)
);

-- Reversal. The message that cancels an authorisation in full or in part before clearing
-- Owner: Authorisation host. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE reversals (
  reversal_id TEXT PRIMARY KEY NOT NULL,                                          -- Number of the reversal
  auth_id INTEGER NOT NULL REFERENCES authorisations,                             -- What is cancelled
  kind TEXT NOT NULL CHECK (kind IN ('full', 'partial')),                         -- Whole amount or a part
  reason TEXT NOT NULL CHECK (reason IN ('timeout', 'void', 'expired', 'remainder')), -- Why
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Amount given back to the cardholder's limit
  created_at_utc TEXT NOT NULL CHECK (datetime(created_at_utc) = created_at_utc), -- When it entered the store-and-forward queue
  times_sent INTEGER NOT NULL,                                                    -- Number of sendings
  acknowledged_at_utc TEXT CHECK (datetime(acknowledged_at_utc) = acknowledged_at_utc), -- Until this is set, the message is sent again
  CHECK (amount > 0)
);

-- Capture. The decision to take the money, for the whole payment or a part
-- Owner: Payment operations. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE captures (
  capture_id TEXT PRIMARY KEY NOT NULL,                                           -- Number the merchant sees
  payment_id TEXT NOT NULL REFERENCES payments,                                   -- The payment
  part_no INTEGER NOT NULL,                                                       -- 1, 2, 3 … for goods sent in parts
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Amount taken
  batch_no TEXT,                                                                  -- Number of the terminal batch; empty for the web
  captured_at_utc TEXT NOT NULL CHECK (datetime(captured_at_utc) = captured_at_utc), -- When
  UNIQUE (payment_id, part_no),
  CHECK (amount > 0)
);

-- Refund. Money back to the cardholder after capture
-- Owner: Payment operations. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE refunds (
  refund_id TEXT PRIMARY KEY NOT NULL,                                            -- Number the merchant sees
  payment_id TEXT NOT NULL REFERENCES payments,                                   -- The payment
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Amount
  reason TEXT,                                                                    -- The shop's words
  status TEXT NOT NULL CHECK (status IN ('requested', 'awaiting_approval', 'authorised', 'submitted', 'settled', 'cancelled', 'failed')), -- Life cycle of the refund
  requested_by TEXT NOT NULL REFERENCES users,                                    -- Person or API key
  approved_by TEXT REFERENCES users,                                              -- Second person, if the limit of the contract asks for one
  requested_at_utc TEXT NOT NULL CHECK (datetime(requested_at_utc) = requested_at_utc), -- When
  CHECK (amount > 0),
  CHECK (approved_by IS NULL OR approved_by <> requested_by)
);

-- Idempotency key. The shop's own number for an operation, so that a repeat does nothing new
-- Owner: Merchant API. Kept: 72 hours. Card data: No.
CREATE TABLE idempotency_keys (
  merchant_id TEXT NOT NULL REFERENCES merchants,                                 -- Whose key it is
  idempotency_key TEXT NOT NULL,                                                  -- Value sent by the shop
  operation TEXT NOT NULL,                                                        -- Method and path
  request_sha256 TEXT NOT NULL,                                                   -- Same key with another body is refused
  response_status INTEGER,                                                        -- Stored answer; only 2xx is stored
  entity_id TEXT,                                                                 -- What the operation created
  created_at_utc TEXT NOT NULL CHECK (datetime(created_at_utc) = created_at_utc), -- First use
  expires_at_utc TEXT NOT NULL CHECK (datetime(expires_at_utc) = expires_at_utc), -- When the key is forgotten
  PRIMARY KEY (merchant_id, idempotency_key)
);


-- ============================================================================
-- 3. Clearing and money: what was claimed from the networks, posted and paid out
-- ============================================================================

-- Clearing batch. One file of clearing records for one network
-- Owner: Clearing. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE clearing_batches (
  clearing_batch_id TEXT PRIMARY KEY NOT NULL,                                    -- Number of the file
  network TEXT NOT NULL CHECK (network IN ('Visa', 'Mastercard', 'Jaywan')),      -- Receiver
  file_sequence INTEGER NOT NULL,                                                 -- Unique for each network, so the same file cannot leave twice
  clearing_date TEXT NOT NULL CHECK (date(clearing_date) = clearing_date),        -- Business date of the file
  record_count INTEGER NOT NULL,                                                  -- Number of records
  total_amount INTEGER NOT NULL CHECK (typeof(total_amount) IN ('integer', 'null')), -- Sales plus refunds, without sign, as a control total
  status TEXT NOT NULL CHECK (status IN ('built', 'sent', 'accepted', 'rejected')), -- Answer of the network
  sent_at_utc TEXT CHECK (datetime(sent_at_utc) = sent_at_utc),                   -- When it left
  UNIQUE (network, file_sequence)
);

-- Clearing record. The claim for one capture, or the credit for one refund
-- Owner: Clearing. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE presentments (
  clearing_id INTEGER PRIMARY KEY,                                                -- Number of the record
  clearing_batch_id TEXT NOT NULL REFERENCES clearing_batches,                    -- The file
  capture_id TEXT REFERENCES captures,                                            -- Set for a sale
  refund_id TEXT REFERENCES refunds,                                              -- Set for a refund. Exactly one of the two is set
  terminal_id TEXT NOT NULL REFERENCES terminals,                                 -- Terminal
  network TEXT NOT NULL CHECK (network IN ('Visa', 'Mastercard', 'Jaywan')),      -- Network; must be the one that authorised
  processing_code TEXT NOT NULL CHECK (processing_code IN ('00', '20')),          -- 00 sale, 20 refund. The amount is positive in both
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Amount
  currency TEXT NOT NULL CHECK (currency IN ('AED')),                             -- Currency
  arn TEXT NOT NULL UNIQUE,                                                       -- Acquirer reference number, 23 digits, new for every record
  approval_code TEXT NOT NULL,                                                    -- From the authorisation
  rrn TEXT NOT NULL,                                                              -- From the authorisation. Parts of one order share it
  interchange INTEGER CHECK (typeof(interchange) IN ('integer', 'null')),         -- Reported by the network; empty if not reported
  scheme_fee INTEGER CHECK (typeof(scheme_fee) IN ('integer', 'null')),           -- Reported by the network; empty if not reported
  record_status TEXT NOT NULL CHECK (record_status IN ('sent', 'accepted', 'rejected')), -- Answer of the network
  reject_reason TEXT,                                                             -- Only for rejected
  clearing_date TEXT NOT NULL CHECK (date(clearing_date) = clearing_date),        -- Business date it was sent for
  settlement_date TEXT CHECK (date(settlement_date) = settlement_date),           -- Business date the network settles it
  CHECK ((capture_id IS NULL) <> (refund_id IS NULL)),
  CHECK (amount > 0),
  CHECK (length(arn) = 23),
  CHECK (record_status <> 'rejected' OR reject_reason IS NOT NULL)
);

-- Network settlement. What one network pays or takes on one business day
-- Owner: Treasury. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE scheme_settlement (
  network TEXT NOT NULL CHECK (network IN ('Visa', 'Mastercard', 'Jaywan')),      -- Network
  settlement_date TEXT NOT NULL CHECK (date(settlement_date) = settlement_date),  -- Business date
  presentment_count INTEGER NOT NULL,                                             -- Accepted records
  gross INTEGER NOT NULL CHECK (typeof(gross) IN ('integer', 'null')),            -- Sales minus refunds
  interchange INTEGER NOT NULL CHECK (typeof(interchange) IN ('integer', 'null')), -- Paid on sales minus returned on refunds
  scheme_fees INTEGER NOT NULL CHECK (typeof(scheme_fees) IN ('integer', 'null')), -- Fees taken out of the settlement
  disputes INTEGER NOT NULL CHECK (typeof(disputes) IN ('integer', 'null')),      -- Chargebacks as minus, second presentments as plus
  net INTEGER NOT NULL CHECK (typeof(net) IN ('integer', 'null')),                -- gross − interchange − scheme_fees + disputes; the database checks it
  received_on TEXT CHECK (date(received_on) = received_on),                       -- Date of the bank entry
  bank_reference TEXT,                                                            -- Reference on the bank statement
  PRIMARY KEY (network, settlement_date),
  CHECK (net = gross - interchange - scheme_fees + disputes)
);

-- Calendar day. Whether a date is a business day for the banks or for a network
-- Owner: Head of reconciliation. Kept: Until replaced, plus 5 years. Card data: No.
CREATE TABLE calendar_days (
  calendar TEXT NOT NULL CHECK (calendar IN ('UAE banks', 'Visa', 'Mastercard', 'Jaywan')), -- Whose calendar
  calendar_date TEXT NOT NULL CHECK (date(calendar_date) = calendar_date),        -- The date
  is_business_day INTEGER NOT NULL CHECK (is_business_day IN (0, 1)),             -- 1 or 0
  certainty TEXT NOT NULL CHECK (certainty IN ('expected', 'announced')),         -- A holiday that depends on the moon is expected until it is announced
  source TEXT NOT NULL,                                                           -- Where the date was announced
  changed_by TEXT NOT NULL REFERENCES users,                                      -- Who entered it
  PRIMARY KEY (calendar, calendar_date)
);

-- Fee. One charge to a merchant, before VAT
-- Owner: Pricing. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE fees (
  fee_id TEXT PRIMARY KEY NOT NULL,                                               -- Number of the charge
  merchant_id TEXT NOT NULL REFERENCES merchants,                                 -- Who pays
  fee_type TEXT NOT NULL CHECK (fee_type IN ('msc', 'dispute_handling', 'terminal_rent')), -- What for
  clearing_id INTEGER REFERENCES presentments,                                    -- The record, for a service charge
  dispute_id TEXT REFERENCES disputes,                                            -- The case, for a handling fee
  price_rate_id TEXT REFERENCES price_rates,                                      -- The price used
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Charge without VAT
  currency TEXT NOT NULL CHECK (currency IN ('AED')),                             -- Currency
  charged_on TEXT NOT NULL CHECK (date(charged_on) = charged_on),                 -- Business date
  payout_id TEXT REFERENCES merchant_payouts,                                     -- Payout that deducted it
  tax_invoice_id TEXT REFERENCES tax_invoices                                     -- Invoice that shows it
);

-- Payout. What Tidewell pays one merchant for one settlement date
-- Owner: Merchant settlement. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE merchant_payouts (
  payout_id TEXT PRIMARY KEY NOT NULL,                                            -- Number the merchant sees
  merchant_id TEXT NOT NULL REFERENCES merchants,                                 -- Who is paid
  bank_account_id TEXT REFERENCES merchant_bank_accounts,                         -- Account used; empty until release
  settlement_date TEXT NOT NULL CHECK (date(settlement_date) = settlement_date),  -- Network business date of the records
  payout_date TEXT NOT NULL CHECK (date(payout_date) = payout_date),              -- Business date of the bank transfer
  gross INTEGER NOT NULL CHECK (typeof(gross) IN ('integer', 'null')),            -- Sales minus refunds
  msc INTEGER NOT NULL CHECK (typeof(msc) IN ('integer', 'null')),                -- Service charges
  other_fees INTEGER NOT NULL CHECK (typeof(other_fees) IN ('integer', 'null')),  -- Other charges
  vat INTEGER NOT NULL CHECK (typeof(vat) IN ('integer', 'null')),                -- VAT on msc and other_fees, rounded once for the payout
  chargebacks INTEGER NOT NULL CHECK (typeof(chargebacks) IN ('integer', 'null')), -- Disputes debited minus disputes given back
  reserve INTEGER NOT NULL CHECK (typeof(reserve) IN ('integer', 'null')),        -- Kept as reserve minus reserve set free
  brought_forward INTEGER NOT NULL CHECK (typeof(brought_forward) IN ('integer', 'null')), -- Zero or a negative rest of an earlier payout
  net INTEGER NOT NULL CHECK (typeof(net) IN ('integer', 'null')),                -- gross − msc − other_fees − vat − chargebacks − reserve + brought_forward; the database checks it
  status TEXT NOT NULL CHECK (status IN ('calculated', 'held', 'released', 'sent', 'confirmed', 'returned', 'carried_forward')), -- Life cycle of the payout
  hold_reason TEXT,                                                               -- Required while held
  replaces_payout_id TEXT REFERENCES merchant_payouts,                            -- The returned payout this one replaces
  bank_reference TEXT,                                                            -- Reference in the payment file
  CHECK (net = gross - msc - other_fees - vat - chargebacks - reserve + brought_forward),
  CHECK (brought_forward <= 0),
  CHECK (status <> 'held' OR hold_reason IS NOT NULL),
  CHECK (status NOT IN ('released', 'sent', 'confirmed') OR net > 0)
);

-- Statement. All movements of a merchant in one period
-- Owner: Merchant settlement. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE statements (
  statement_id TEXT PRIMARY KEY NOT NULL,                                         -- Number the merchant sees
  merchant_id TEXT NOT NULL REFERENCES merchants,                                 -- The merchant
  period_from TEXT NOT NULL CHECK (date(period_from) = period_from),              -- First payout date
  period_to TEXT NOT NULL CHECK (date(period_to) = period_to),                    -- Last payout date
  opening_balance INTEGER NOT NULL CHECK (typeof(opening_balance) IN ('integer', 'null')), -- Owed to the merchant at the start; negative if the merchant owes
  closing_balance INTEGER NOT NULL CHECK (typeof(closing_balance) IN ('integer', 'null')), -- Opening balance plus all lines
  version_no INTEGER NOT NULL,                                                    -- A corrected statement is a new version
  published_at_utc TEXT CHECK (datetime(published_at_utc) = published_at_utc),    -- When the merchant could see it
  UNIQUE (merchant_id, period_from, version_no)
);

-- Statement line. One movement on a statement
-- Owner: Merchant settlement. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE statement_lines (
  statement_line_id INTEGER PRIMARY KEY,                                          -- Number of the line
  statement_id TEXT NOT NULL REFERENCES statements,                               -- The statement
  line_no INTEGER NOT NULL,                                                       -- Order on the page
  payout_id TEXT NOT NULL REFERENCES merchant_payouts,                            -- Payout the line belongs to
  line_type TEXT NOT NULL CHECK (line_type IN ('sales', 'refunds', 'msc', 'other_fees', 'vat', 'chargebacks', 'reserve', 'payout', 'payout_returned')), -- Kind of movement
  booked_on TEXT NOT NULL CHECK (date(booked_on) = booked_on),                    -- Business date
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Plus for the merchant, minus against
  description TEXT NOT NULL,                                                      -- Words the merchant reads
  UNIQUE (statement_id, line_no)
);

-- Tax invoice. The VAT invoice or credit note for the fees of a month
-- Owner: Finance. Kept: 5 years after the tax period (tax rules); the tax team confirms. Card data: No.
CREATE TABLE tax_invoices (
  tax_invoice_id TEXT PRIMARY KEY NOT NULL,                                       -- Number of the document; no gaps
  merchant_id TEXT NOT NULL REFERENCES merchants,                                 -- Customer
  kind TEXT NOT NULL CHECK (kind IN ('tax_invoice', 'tax_credit_note')),          -- Type of document
  period_from TEXT NOT NULL CHECK (date(period_from) = period_from),              -- First day
  period_to TEXT NOT NULL CHECK (date(period_to) = period_to),                    -- Last day
  taxable_amount INTEGER NOT NULL CHECK (typeof(taxable_amount) IN ('integer', 'null')), -- Fees without VAT
  vat_amount INTEGER NOT NULL CHECK (typeof(vat_amount) IN ('integer', 'null')),  -- Sum of the VAT of the payouts
  issued_on TEXT NOT NULL CHECK (date(issued_on) = issued_on),                    -- Date of issue
  corrects_invoice_id TEXT REFERENCES tax_invoices                                -- For a credit note
);

-- Ledger account. An account of the merchant ledger
-- Owner: Financial control. Kept: Permanent. Card data: No.
CREATE TABLE ledger_accounts (
  account_code TEXT PRIMARY KEY NOT NULL,                                         -- Four digits
  name TEXT NOT NULL,                                                             -- Name
  account_type TEXT NOT NULL CHECK (account_type IN ('asset', 'liability', 'income', 'expense')), -- Class
  network TEXT CHECK (network IN ('Visa', 'Mastercard', 'Jaywan')),               -- For the transit account of a network
  must_clear INTEGER NOT NULL CHECK (must_clear IN (0, 1)),                       -- 1 for a transit account: every amount in it must leave
  max_age_days INTEGER,                                                           -- Business days before an open item is reported
  owner_role TEXT NOT NULL                                                        -- Team that explains the balance
);

-- Ledger journal. A group of entries that belongs together and balances
-- Owner: Financial control. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE ledger_journals (
  journal_id TEXT PRIMARY KEY NOT NULL,                                  -- Number of the journal
  event_id TEXT REFERENCES events,                                       -- What caused it
  booking_date TEXT NOT NULL CHECK (date(booking_date) = booking_date),  -- Business date
  description TEXT NOT NULL,                                             -- Words for a reader
  reverses_journal_id TEXT REFERENCES ledger_journals,                   -- Set if this journal corrects another one
  posted_at_utc TEXT CHECK (datetime(posted_at_utc) = posted_at_utc)     -- Empty while entries are added. Once set, nothing changes
);

-- Ledger entry. One side of a posting
-- Owner: Financial control. Kept: 5 years after the transaction. Card data: No.
CREATE TABLE ledger_entries (
  entry_id INTEGER PRIMARY KEY,                                           -- Number of the entry
  journal_id TEXT NOT NULL REFERENCES ledger_journals,                    -- The journal
  account_code TEXT NOT NULL REFERENCES ledger_accounts,                  -- The account
  side TEXT NOT NULL CHECK (side IN ('D', 'C')),                          -- Debit or credit
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),  -- Always above zero
  currency TEXT NOT NULL CHECK (currency IN ('AED')),                     -- Currency
  merchant_id TEXT REFERENCES merchants,                                  -- Merchant, for merchant accounts
  reference TEXT NOT NULL,                                                -- What the amount waits for: network and settlement date, merchant and settlement date, payout or dispute
  CHECK (amount > 0)
);


-- ============================================================================
-- 4. Disputes and control: what was challenged, by which rule, and who did what
-- ============================================================================

-- Dispute. One case on one clearing record
-- Owner: Disputes team. Kept: 5 years after closing. Card data: No.
CREATE TABLE disputes (
  dispute_id TEXT PRIMARY KEY NOT NULL,                                           -- Number the merchant sees
  clearing_id INTEGER NOT NULL REFERENCES presentments,                           -- The disputed record
  network TEXT NOT NULL CHECK (network IN ('Visa', 'Mastercard', 'Jaywan')),      -- Network that sent the case
  reason_code TEXT,                                                               -- Code of the network; empty for Jaywan, whose codes are not public
  rule_version_id TEXT NOT NULL REFERENCES rule_versions,                         -- Edition of the time limits used for this case
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Disputed amount; may be less than the sale
  currency TEXT NOT NULL CHECK (currency IN ('AED')),                             -- Currency
  stage TEXT NOT NULL CHECK (stage IN ('chargeback', 'pre-arbitration', 'arbitration')), -- How far the case has gone at the network
  status TEXT NOT NULL CHECK (status IN ('received', 'action_required', 'in_review', 'responded', 'won', 'lost', 'accepted')), -- Who has to act now, or the result
  opened_on TEXT NOT NULL CHECK (date(opened_on) = opened_on),                    -- Processing date of the first message; day zero of the clock
  due_by TEXT NOT NULL CHECK (date(due_by) = due_by),                             -- Last day for Tidewell's answer at the network, in calendar days
  merchant_due_by TEXT CHECK (date(merchant_due_by) = merchant_due_by),           -- Last day for the merchant; always before due_by
  assigned_to TEXT REFERENCES users,                                              -- Analyst
  closed_on TEXT CHECK (date(closed_on) = closed_on),                             -- Date of the result
  CHECK (amount > 0),
  CHECK (merchant_due_by IS NULL OR merchant_due_by < due_by)
);

-- Dispute message. One step of a case, sent or received
-- Owner: Disputes team. Kept: 5 years after closing. Card data: No.
CREATE TABLE dispute_messages (
  dispute_message_id TEXT PRIMARY KEY NOT NULL,                                   -- Number of the step
  dispute_id TEXT NOT NULL REFERENCES disputes,                                   -- The case
  direction TEXT NOT NULL CHECK (direction IN ('in', 'out')),                     -- From or to the network
  kind TEXT NOT NULL CHECK (kind IN ('chargeback', 'second_presentment', 'pre_arbitration', 'pre_arbitration_response', 'arbitration', 'ruling')), -- Neutral name; each network has its own word
  processing_date TEXT NOT NULL CHECK (date(processing_date) = processing_date),  -- Day zero of the next clock
  amount INTEGER NOT NULL CHECK (typeof(amount) IN ('integer', 'null')),          -- Amount moved by the step; 0 if none
  network_reference TEXT NOT NULL                                                 -- Case number at the network
);

-- Evidence document. A file that supports the answer
-- Owner: Disputes team. Kept: 5 years after closing. Card data: Risk: uploaded documents.
CREATE TABLE evidence_documents (
  evidence_id TEXT PRIMARY KEY NOT NULL,                                          -- Number the merchant sees
  dispute_id TEXT NOT NULL REFERENCES disputes,                                   -- The case
  evidence_type TEXT NOT NULL CHECK (evidence_type IN ('receipt', 'delivery_proof', 'refund_proof', 'terms', 'translation', 'other')), -- Kind of document
  file_name TEXT NOT NULL,                                                        -- Name as uploaded
  media_type TEXT NOT NULL CHECK (media_type IN ('application/pdf', 'image/jpeg', 'image/png')), -- Allowed formats
  size_bytes INTEGER NOT NULL,                                                    -- Up to 10 MB
  sha256 TEXT NOT NULL,                                                           -- Proves that the file did not change
  scan_result TEXT NOT NULL CHECK (scan_result IN ('pending', 'clean', 'card_number_found', 'malware')), -- Only clean files can be sent
  uploaded_by TEXT NOT NULL REFERENCES users,                                     -- Who
  uploaded_at_utc TEXT NOT NULL CHECK (datetime(uploaded_at_utc) = uploaded_at_utc), -- When
  submitted_at_utc TEXT CHECK (datetime(submitted_at_utc) = submitted_at_utc),    -- When it went out with the answer; afterwards nothing changes
  CHECK (size_bytes BETWEEN 1 AND 10485760),
  CHECK (submitted_at_utc IS NULL OR scan_result = 'clean')
);

-- Rule version. A dated edition of rules or parameters
-- Owner: Owner of the rule set. Kept: 5 years after the last use. Card data: No.
CREATE TABLE rule_versions (
  rule_version_id TEXT PRIMARY KEY NOT NULL,                                      -- Number
  rule_set TEXT NOT NULL CHECK (rule_set IN ('interchange', 'dispute_time_limits', 'vat', 'payout_policy')), -- What it contains
  version TEXT NOT NULL,                                                          -- Name of the edition
  valid_from TEXT NOT NULL CHECK (date(valid_from) = valid_from),                 -- First business date
  valid_to TEXT CHECK (date(valid_to) = valid_to),                                -- Last business date
  source TEXT NOT NULL,                                                           -- Document it was taken from
  content TEXT NOT NULL CHECK (json_valid(content)),                              -- The values
  entered_by TEXT NOT NULL REFERENCES users,                                      -- Who typed it
  approved_by TEXT REFERENCES users,                                              -- Who checked it; never the same person
  UNIQUE (rule_set, version),
  CHECK (approved_by IS NULL OR approved_by <> entered_by)
);

-- User. A person or a program that acts in the system
-- Owner: Access management. Kept: 5 years after the account is closed. Card data: No; personal data.
CREATE TABLE users (
  user_id TEXT PRIMARY KEY NOT NULL,                                              -- Number, never reused
  user_type TEXT NOT NULL CHECK (user_type IN ('staff', 'merchant', 'program')),  -- Whose user
  display_name TEXT NOT NULL,                                                     -- Name or name of the API key
  role TEXT NOT NULL,                                                             -- One role; rights are listed for each role
  merchant_id TEXT REFERENCES merchants,                                          -- For users of a merchant
  status TEXT NOT NULL CHECK (status IN ('active', 'locked', 'closed')),          -- State of the account
  created_on TEXT NOT NULL CHECK (date(created_on) = created_on)                  -- Date
);

-- Audit record. Who changed what, when, from which value to which
-- Owner: Internal audit. Kept: 5 years; the last three months at hand. Card data: No.
CREATE TABLE audit_records (
  audit_id INTEGER PRIMARY KEY,                            -- Number
  at_utc TEXT NOT NULL CHECK (datetime(at_utc) = at_utc),  -- When
  user_id TEXT NOT NULL REFERENCES users,                  -- Who
  action TEXT NOT NULL,                                    -- What
  table_name TEXT NOT NULL,                                -- Where
  entity_id TEXT NOT NULL,                                 -- Which row
  old_value TEXT,                                          -- Before
  new_value TEXT                                           -- After
);

-- Event. A fact that other parts of the system must know
-- Owner: Architecture. Kept: 13 months. Card data: No.
CREATE TABLE events (
  event_id TEXT PRIMARY KEY NOT NULL,                                             -- Number; the receiver uses it to ignore a repeat
  event_type TEXT NOT NULL,                                                       -- One of the 30 types of the catalogue
  entity_table TEXT NOT NULL,                                                     -- Table of the changed row
  entity_id TEXT NOT NULL,                                                        -- Key of the changed row
  occurred_at_utc TEXT NOT NULL CHECK (datetime(occurred_at_utc) = occurred_at_utc), -- When it happened, not when it was sent
  data TEXT NOT NULL CHECK (json_valid(data)),                                    -- Fields listed in the catalogue
  published_at_utc TEXT CHECK (datetime(published_at_utc) = published_at_utc)     -- When the event queue took it
);

-- Webhook endpoint. An address of a merchant that receives messages
-- Owner: Merchant API. Kept: Until deleted, plus 13 months. Card data: No.
CREATE TABLE webhook_endpoints (
  webhook_endpoint_id TEXT PRIMARY KEY NOT NULL,                                  -- Number the merchant sees
  merchant_id TEXT NOT NULL REFERENCES merchants,                                 -- Whose address
  url TEXT NOT NULL,                                                              -- https only
  event_types TEXT NOT NULL CHECK (json_valid(event_types)),                      -- Types the merchant wants
  secret_reference TEXT NOT NULL,                                                 -- Place of the secret in the key store, never the secret
  status TEXT NOT NULL CHECK (status IN ('active', 'paused', 'deleted')),         -- Paused by the merchant, or by Tidewell after a day of failures
  created_at_utc TEXT NOT NULL CHECK (datetime(created_at_utc) = created_at_utc), -- When
  CHECK (url LIKE 'https://%')
);

-- Webhook message. One event on its way to one address
-- Owner: Merchant API. Kept: 13 months. Card data: No.
CREATE TABLE webhook_messages (
  webhook_message_id TEXT PRIMARY KEY NOT NULL,                                   -- Same in every repeat, so that the shop can ignore a copy
  webhook_endpoint_id TEXT NOT NULL REFERENCES webhook_endpoints,                 -- Where to
  event_id TEXT NOT NULL REFERENCES events,                                       -- What
  status TEXT NOT NULL CHECK (status IN ('waiting', 'delivered', 'failed')),      -- Failed after 24 hours without a 2xx answer
  attempts INTEGER NOT NULL,                                                      -- Number of sendings
  last_answer INTEGER,                                                            -- Last HTTP status
  next_attempt_at_utc TEXT CHECK (datetime(next_attempt_at_utc) = next_attempt_at_utc), -- Next sending
  UNIQUE (webhook_endpoint_id, event_id)
);


-- ============================================================================
-- Rules that need an index
-- ============================================================================

-- Refuses: two approved attempts for one payment
CREATE UNIQUE INDEX ux_one_approved_attempt ON payment_attempts(payment_id) WHERE outcome = 'approved';

-- Refuses: a capture cleared twice
CREATE UNIQUE INDEX ux_one_record_per_capture ON presentments(capture_id) WHERE capture_id IS NOT NULL AND record_status <> 'rejected';

-- Refuses: a refund cleared twice
CREATE UNIQUE INDEX ux_one_record_per_refund ON presentments(refund_id) WHERE refund_id IS NOT NULL AND record_status <> 'rejected';

-- Refuses: two payouts of a merchant for one settlement date
CREATE UNIQUE INDEX ux_one_payout_per_day ON merchant_payouts(merchant_id, settlement_date) WHERE replaces_payout_id IS NULL;

-- Refuses: two current contracts of a merchant
CREATE UNIQUE INDEX ux_one_current_contract ON contracts(merchant_id) WHERE valid_to IS NULL;


-- ============================================================================
-- Changes of state: the allowed pairs of file acquirer-spec-life-cycles.xlsx
-- ============================================================================

CREATE TRIGGER trg_payments_first_state BEFORE INSERT ON payments
WHEN NEW.status <> 'processing'
BEGIN SELECT RAISE(ABORT, 'payments: a new row starts as processing'); END;

CREATE TRIGGER trg_payments_transition BEFORE UPDATE OF status ON payments
WHEN NEW.status <> OLD.status AND (OLD.status, NEW.status) NOT IN (VALUES
    ('processing', 'authorised'),
    ('processing', 'declined'),
    ('authorised', 'voided'),
    ('authorised', 'expired'),
    ('authorised', 'partially_captured'),
    ('authorised', 'captured'),
    ('partially_captured', 'captured'),
    ('captured', 'partially_refunded'),
    ('captured', 'refunded'),
    ('partially_refunded', 'refunded'))
BEGIN SELECT RAISE(ABORT, 'payments: this change of state is not allowed'); END;

CREATE TRIGGER trg_refunds_first_state BEFORE INSERT ON refunds
WHEN NEW.status <> 'requested'
BEGIN SELECT RAISE(ABORT, 'refunds: a new row starts as requested'); END;

CREATE TRIGGER trg_refunds_transition BEFORE UPDATE OF status ON refunds
WHEN NEW.status <> OLD.status AND (OLD.status, NEW.status) NOT IN (VALUES
    ('requested', 'awaiting_approval'),
    ('requested', 'authorised'),
    ('requested', 'failed'),
    ('awaiting_approval', 'authorised'),
    ('awaiting_approval', 'cancelled'),
    ('awaiting_approval', 'failed'),
    ('authorised', 'submitted'),
    ('submitted', 'authorised'),
    ('submitted', 'settled'))
BEGIN SELECT RAISE(ABORT, 'refunds: this change of state is not allowed'); END;

CREATE TRIGGER trg_merchant_payouts_first_state BEFORE INSERT ON merchant_payouts
WHEN NEW.status <> 'calculated'
BEGIN SELECT RAISE(ABORT, 'merchant_payouts: a new row starts as calculated'); END;

CREATE TRIGGER trg_merchant_payouts_transition BEFORE UPDATE OF status ON merchant_payouts
WHEN NEW.status <> OLD.status AND (OLD.status, NEW.status) NOT IN (VALUES
    ('calculated', 'held'),
    ('calculated', 'released'),
    ('calculated', 'carried_forward'),
    ('held', 'released'),
    ('released', 'held'),
    ('released', 'sent'),
    ('sent', 'confirmed'),
    ('sent', 'returned'),
    ('confirmed', 'returned'))
BEGIN SELECT RAISE(ABORT, 'merchant_payouts: this change of state is not allowed'); END;

CREATE TRIGGER trg_disputes_first_state BEFORE INSERT ON disputes
WHEN NEW.status <> 'received'
BEGIN SELECT RAISE(ABORT, 'disputes: a new row starts as received'); END;

CREATE TRIGGER trg_disputes_transition BEFORE UPDATE OF status ON disputes
WHEN NEW.status <> OLD.status AND (OLD.status, NEW.status) NOT IN (VALUES
    ('received', 'action_required'),
    ('received', 'in_review'),
    ('action_required', 'in_review'),
    ('in_review', 'action_required'),
    ('action_required', 'accepted'),
    ('in_review', 'accepted'),
    ('in_review', 'responded'),
    ('in_review', 'lost'),
    ('responded', 'in_review'),
    ('responded', 'won'),
    ('responded', 'lost'))
BEGIN SELECT RAISE(ABORT, 'disputes: this change of state is not allowed'); END;

CREATE TRIGGER trg_terminals_first_state BEFORE INSERT ON terminals
WHEN NEW.status <> 'registered'
BEGIN SELECT RAISE(ABORT, 'terminals: a new row starts as registered'); END;

CREATE TRIGGER trg_terminals_transition BEFORE UPDATE OF status ON terminals
WHEN NEW.status <> OLD.status AND (OLD.status, NEW.status) NOT IN (VALUES
    ('registered', 'ready'),
    ('registered', 'closed'),
    ('ready', 'active'),
    ('ready', 'closed'),
    ('active', 'suspended'),
    ('suspended', 'active'),
    ('active', 'closed'),
    ('suspended', 'closed'))
BEGIN SELECT RAISE(ABORT, 'terminals: this change of state is not allowed'); END;

CREATE TRIGGER trg_merchants_first_state BEFORE INSERT ON merchants
WHEN NEW.status <> 'application'
BEGIN SELECT RAISE(ABORT, 'merchants: a new row starts as application'); END;

CREATE TRIGGER trg_merchants_transition BEFORE UPDATE OF status ON merchants
WHEN NEW.status <> OLD.status AND (OLD.status, NEW.status) NOT IN (VALUES
    ('application', 'approved'),
    ('application', 'declined'),
    ('approved', 'active'),
    ('approved', 'declined'),
    ('active', 'suspended'),
    ('suspended', 'active'),
    ('active', 'terminated'),
    ('suspended', 'terminated'),
    ('terminated', 'closed'))
BEGIN SELECT RAISE(ABORT, 'merchants: this change of state is not allowed'); END;


-- ============================================================================
-- Limits, ledger, audit, evidence
-- ============================================================================

-- Refuses: captures above the approved amount
CREATE TRIGGER trg_capture_limit BEFORE INSERT ON captures
WHEN NEW.amount + (SELECT COALESCE(SUM(amount), 0) FROM captures WHERE payment_id = NEW.payment_id)
   > (SELECT amount - amount_released FROM payments WHERE payment_id = NEW.payment_id)
BEGIN SELECT RAISE(ABORT, 'captures: more than the approved amount'); END;

-- Refuses: refunds above the captured amount
CREATE TRIGGER trg_refund_limit BEFORE INSERT ON refunds
WHEN NEW.amount + (SELECT COALESCE(SUM(amount), 0) FROM refunds WHERE payment_id = NEW.payment_id AND status NOT IN ('cancelled', 'failed'))
   > (SELECT amount_captured FROM payments WHERE payment_id = NEW.payment_id)
BEGIN SELECT RAISE(ABORT, 'refunds: more than was captured'); END;

-- Refuses: an entry added to a posted journal
CREATE TRIGGER trg_entry_only_open_journal BEFORE INSERT ON ledger_entries
WHEN (SELECT posted_at_utc FROM ledger_journals WHERE journal_id = NEW.journal_id) IS NOT NULL
BEGIN SELECT RAISE(ABORT, 'ledger: the journal is posted'); END;

-- Refuses: a journal posted before its entries exist
CREATE TRIGGER trg_journal_starts_open BEFORE INSERT ON ledger_journals
WHEN NEW.posted_at_utc IS NOT NULL
BEGIN SELECT RAISE(ABORT, 'ledger: add the entries first, then post'); END;

-- Refuses: posting a journal whose debits and credits differ
CREATE TRIGGER trg_journal_balances BEFORE UPDATE ON ledger_journals
WHEN OLD.posted_at_utc IS NOT NULL
  OR (SELECT COUNT(*) FROM ledger_entries WHERE journal_id = OLD.journal_id) < 2
  OR (SELECT SUM(CASE side WHEN 'D' THEN amount ELSE -amount END) FROM ledger_entries WHERE journal_id = OLD.journal_id) <> 0
BEGIN SELECT RAISE(ABORT, 'ledger: journal is posted already or does not balance'); END;

-- Refuses: deleting a journal
CREATE TRIGGER trg_journal_no_delete BEFORE DELETE ON ledger_journals
BEGIN SELECT RAISE(ABORT, 'ledger: nothing is deleted'); END;

-- Refuses: changing a ledger entry
CREATE TRIGGER trg_entry_no_update BEFORE UPDATE ON ledger_entries
BEGIN SELECT RAISE(ABORT, 'ledger: correct with a new journal'); END;

-- Refuses: deleting a ledger entry
CREATE TRIGGER trg_entry_no_delete BEFORE DELETE ON ledger_entries
BEGIN SELECT RAISE(ABORT, 'ledger: nothing is deleted'); END;

-- Refuses: changing an audit record
CREATE TRIGGER trg_audit_no_update BEFORE UPDATE ON audit_records
BEGIN SELECT RAISE(ABORT, 'audit: records do not change'); END;

-- Refuses: deleting an audit record
CREATE TRIGGER trg_audit_no_delete BEFORE DELETE ON audit_records
BEGIN SELECT RAISE(ABORT, 'audit: records are not deleted here'); END;

-- Refuses: evidence for a case that is answered or closed
CREATE TRIGGER trg_evidence_open_case BEFORE INSERT ON evidence_documents
WHEN (SELECT status FROM disputes WHERE dispute_id = NEW.dispute_id) NOT IN ('action_required', 'in_review')
BEGIN SELECT RAISE(ABORT, 'evidence: the case does not accept documents now'); END;

-- Refuses: changing evidence that was sent
CREATE TRIGGER trg_evidence_locked BEFORE UPDATE ON evidence_documents
WHEN OLD.submitted_at_utc IS NOT NULL
BEGIN SELECT RAISE(ABORT, 'evidence: already sent'); END;


-- ============================================================================
-- Views
-- ============================================================================

-- Balance of every ledger account. The last column must add up to zero over all accounts.
CREATE VIEW v_trial_balance AS
SELECT a.account_code, a.name, a.account_type,
       COALESCE(SUM(CASE WHEN e.side = 'D' THEN e.amount END), 0) AS debits,
       COALESCE(SUM(CASE WHEN e.side = 'C' THEN e.amount END), 0) AS credits,
       COALESCE(SUM(CASE e.side WHEN 'D' THEN e.amount WHEN 'C' THEN -e.amount END), 0) AS balance
FROM ledger_accounts a LEFT JOIN ledger_entries e USING (account_code)
GROUP BY a.account_code;

-- What still waits on a transit account, with its reference. Every row needs an owner and a date.
CREATE VIEW v_open_transit_items AS
SELECT e.account_code, a.name, e.reference, MIN(j.booking_date) AS since,
       SUM(CASE WHEN e.side = 'D' THEN e.amount ELSE -e.amount END) AS balance, a.owner_role
FROM ledger_entries e JOIN ledger_accounts a USING (account_code) JOIN ledger_journals j USING (journal_id)
WHERE a.must_clear = 1
GROUP BY e.account_code, e.reference
HAVING balance <> 0;

-- Payout against accepted clearing records of the same settlement date. difference must be 0.
CREATE VIEW v_payout_check AS
SELECT p.payout_id, p.merchant_id, p.settlement_date, p.gross,
       COALESCE((SELECT SUM(CASE r.processing_code WHEN '00' THEN r.amount ELSE -r.amount END)
                 FROM presentments r JOIN terminals t USING (terminal_id) JOIN outlets o USING (outlet_id)
                 WHERE o.merchant_id = p.merchant_id AND r.settlement_date = p.settlement_date
                   AND r.record_status = 'accepted'), 0) - p.gross AS difference
FROM merchant_payouts p
WHERE p.replaces_payout_id IS NULL;
