-- Wafferly Schema v4 core — Gate D2 identity/provenance successor with Gate D1 safeguards restored.
-- Candidate only. This is not the approved official schema and not a full migration/cutover.
-- Principal is provider-independent; Membership/ACL and joint Account ownership remain deferred.
-- Per-connection setup MUST execute PRAGMA foreign_keys = ON before use.
-- Financial amounts are integer minor units per ADR-081; no REAL money.

PRAGMA foreign_keys = ON;

CREATE TABLE currencies (
  code TEXT PRIMARY KEY NOT NULL
    CHECK (code = upper(code) AND length(code) = 3 AND code GLOB '[A-Z][A-Z][A-Z]'),
  minor_unit_scale INTEGER NOT NULL
    CHECK (typeof(minor_unit_scale) = 'integer' AND minor_unit_scale BETWEEN 0 AND 3),
  input_enabled INTEGER NOT NULL DEFAULT 0
    CHECK (typeof(input_enabled) = 'integer' AND input_enabled IN (0, 1))
);

INSERT INTO currencies(code, minor_unit_scale, input_enabled) VALUES
  ('EGP', 2, 1), ('USD', 2, 1), ('EUR', 2, 1), ('SAR', 2, 1),
  ('AED', 2, 1), ('KWD', 3, 0);

-- Currency code and scale define the interpretation of every stored minor-unit
-- value. They are immutable once seeded; input_enabled may still be toggled.
CREATE TRIGGER currencies_identity_scale_immutable
BEFORE UPDATE OF code, minor_unit_scale ON currencies
WHEN NEW.code IS NOT OLD.code OR NEW.minor_unit_scale IS NOT OLD.minor_unit_scale
BEGIN
  SELECT RAISE(ABORT, 'Currency code and minor-unit scale are immutable');
END;

-- Provider-independent application identity. Provider subjects belong in a
-- future authentication mapping table, never in financial foreign keys.
CREATE TABLE principals (
  principal_id TEXT PRIMARY KEY NOT NULL CHECK (length(trim(principal_id)) > 0),
  created_at_utc TEXT NOT NULL
);

CREATE TABLE books (
  book_id TEXT PRIMARY KEY NOT NULL CHECK (length(trim(book_id)) > 0),
  owner_principal_id TEXT NOT NULL,
  name TEXT NOT NULL CHECK (length(trim(name)) > 0),
  base_currency_code TEXT NOT NULL REFERENCES currencies(code) ON UPDATE RESTRICT ON DELETE RESTRICT,
  time_zone_id TEXT NOT NULL DEFAULT 'Africa/Cairo' CHECK (length(trim(time_zone_id)) > 0),
  created_at_utc TEXT NOT NULL,
  FOREIGN KEY (owner_principal_id) REFERENCES principals(principal_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
);
CREATE INDEX ix_books_owner_principal ON books(owner_principal_id);

CREATE TABLE members (
  book_id TEXT NOT NULL,
  member_id TEXT NOT NULL,
  display_name TEXT NOT NULL CHECK (length(trim(display_name)) > 0),
  lifecycle_state TEXT NOT NULL DEFAULT 'active' CHECK (lifecycle_state IN ('active','archived')),
  PRIMARY KEY (book_id, member_id),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON UPDATE RESTRICT ON DELETE RESTRICT
);

CREATE TABLE chart_accounts (
  chart_account_id TEXT PRIMARY KEY NOT NULL,
  account_class TEXT NOT NULL CHECK (account_class IN ('asset','liability','expense','income','equity','system')),
  normal_side TEXT NOT NULL CHECK (normal_side IN ('debit','credit')),
  is_system INTEGER NOT NULL CHECK (typeof(is_system) = 'integer' AND is_system IN (0,1)),
  CHECK (
    (account_class IN ('asset','expense') AND normal_side = 'debit') OR
    (account_class IN ('liability','income','equity') AND normal_side = 'credit') OR
    account_class = 'system'
  )
);

-- Shared identities only; postings and balances are never stored here.
INSERT INTO chart_accounts(chart_account_id, account_class, normal_side, is_system) VALUES
  ('account_asset', 'asset', 'debit', 0),
  ('account_liability', 'liability', 'credit', 0),
  ('expense', 'expense', 'debit', 1),
  ('income', 'income', 'credit', 1),
  ('opening_balance_equity', 'equity', 'credit', 1),
  ('balance_reconciliation_equity', 'equity', 'credit', 1),
  ('system', 'system', 'debit', 1);

CREATE TRIGGER chart_account_no_update
BEFORE UPDATE ON chart_accounts
BEGIN SELECT RAISE(ABORT, 'shared Chart Account definitions are immutable'); END;
CREATE TRIGGER chart_account_no_delete
BEFORE DELETE ON chart_accounts
BEGIN SELECT RAISE(ABORT, 'shared Chart Account definitions are immutable'); END;

CREATE TABLE accounts (
  book_id TEXT NOT NULL,
  account_id TEXT NOT NULL,
  name TEXT NOT NULL CHECK (length(trim(name)) > 0),
  group_code TEXT NOT NULL CHECK (group_code IN ('liquidity','investments','liabilities','receivable','savings')),
  type_code TEXT NOT NULL CHECK (type_code IN (
    'cash','bank','wallet','debitCard','investment','gold','stocks','certificates',
    'debt','loan','creditCard','installment','lent','rosca','realSaving','savingCircle','moneyBorrowed'
  )),
  nature_code TEXT NOT NULL CHECK (nature_code IN ('asset','liability')),
  currency_code TEXT NOT NULL REFERENCES currencies(code) ON UPDATE RESTRICT ON DELETE RESTRICT,
  account_origin TEXT NOT NULL DEFAULT 'user' CHECK (account_origin IN ('user','system')),
  system_key TEXT,
  ledger_account_id TEXT NOT NULL,
  lifecycle_state TEXT NOT NULL DEFAULT 'active' CHECK (lifecycle_state IN ('active','archived')),
  archived_at_utc TEXT,
  created_at_utc TEXT NOT NULL,
  PRIMARY KEY (book_id, account_id),
  UNIQUE (book_id, account_id, currency_code),
  UNIQUE (book_id, ledger_account_id),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  FOREIGN KEY (book_id, ledger_account_id, nature_code)
    REFERENCES ledger_accounts(book_id, ledger_account_id, linked_account_nature)
    DEFERRABLE INITIALLY DEFERRED,
  CHECK ((account_origin = 'system' AND system_key IS NOT NULL) OR (account_origin = 'user' AND system_key IS NULL)),
  CHECK (system_key IS NULL OR system_key <> 'temp_debt_account' OR
    (account_origin='system' AND group_code='liabilities' AND type_code='debt' AND nature_code='liability')),
  CHECK ((lifecycle_state = 'archived' AND archived_at_utc IS NOT NULL) OR lifecycle_state = 'active'),
  CHECK (
    (group_code = 'liquidity' AND nature_code = 'asset' AND type_code IN ('cash','bank','wallet','debitCard')) OR
    (group_code = 'investments' AND nature_code = 'asset' AND type_code IN ('investment','gold','stocks','certificates')) OR
    (group_code = 'liabilities' AND nature_code = 'liability' AND type_code IN ('debt','loan','creditCard','installment','moneyBorrowed')) OR
    (group_code = 'receivable' AND nature_code = 'asset' AND type_code IN ('lent','rosca','savingCircle')) OR
    (group_code = 'savings' AND nature_code = 'asset' AND type_code = 'realSaving')
  )
);

CREATE UNIQUE INDEX uq_accounts_system_key_per_book
  ON accounts(book_id, system_key) WHERE system_key IS NOT NULL;
CREATE INDEX ix_accounts_book_group_state ON accounts(book_id, group_code, lifecycle_state);

CREATE TABLE ledger_accounts (
  book_id TEXT NOT NULL,
  ledger_account_id TEXT NOT NULL,
  chart_account_id TEXT NOT NULL REFERENCES chart_accounts(chart_account_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  currency_code TEXT NOT NULL REFERENCES currencies(code) ON UPDATE RESTRICT ON DELETE RESTRICT,
  linked_account_id TEXT,
  linked_account_nature TEXT CHECK (linked_account_nature IN ('asset','liability')),
  PRIMARY KEY (book_id, ledger_account_id),
  UNIQUE (book_id, ledger_account_id, linked_account_nature),
  UNIQUE (book_id, linked_account_id),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  FOREIGN KEY (book_id, linked_account_id)
    REFERENCES accounts(book_id, account_id) DEFERRABLE INITIALLY DEFERRED,
  CHECK ((linked_account_id IS NULL AND linked_account_nature IS NULL) OR
         (linked_account_id IS NOT NULL AND linked_account_nature IS NOT NULL))
);
CREATE INDEX ix_ledger_accounts_book_chart_currency
  ON ledger_accounts(book_id, chart_account_id, currency_code);

CREATE TRIGGER ledger_account_mapping_nature_insert
BEFORE INSERT ON ledger_accounts WHEN NEW.linked_account_id IS NOT NULL
BEGIN
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM chart_accounts c
    WHERE c.chart_account_id = NEW.chart_account_id
      AND c.account_class = NEW.linked_account_nature
      AND c.is_system = 0
  ) THEN RAISE(ABORT, 'user Ledger Account must use matching shared asset/liability Chart Account') END;
END;

CREATE TRIGGER account_ledger_currency_insert
BEFORE INSERT ON accounts
BEGIN
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM ledger_accounts la
    WHERE la.book_id=NEW.book_id AND la.ledger_account_id=NEW.ledger_account_id
      AND la.currency_code=NEW.currency_code
  ) THEN RAISE(ABORT, 'Account and Ledger Account currencies must match') END;
END;

CREATE TRIGGER account_ledger_currency_update
BEFORE UPDATE OF currency_code, ledger_account_id ON accounts
BEGIN
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM ledger_accounts la
    WHERE la.book_id=NEW.book_id AND la.ledger_account_id=NEW.ledger_account_id
      AND la.currency_code=NEW.currency_code
  ) THEN RAISE(ABORT, 'Account and Ledger Account currencies must match') END;
END;

CREATE TRIGGER account_classification_immutable_after_post
BEFORE UPDATE OF group_code, type_code, nature_code, currency_code, ledger_account_id ON accounts
WHEN EXISTS (
  SELECT 1 FROM ledger_entries e JOIN journals j
    ON j.book_id=e.book_id AND j.journal_id=e.journal_id
  WHERE e.book_id=OLD.book_id AND e.ledger_account_id=OLD.ledger_account_id
    AND j.status='posted'
)
BEGIN SELECT RAISE(ABORT, 'posted Account classification is immutable'); END;

-- System Account identity is immutable from creation, not only after posting.
-- Account ownership/member columns were intentionally removed in the D2 model.
CREATE TRIGGER account_system_identity_immutable
BEFORE UPDATE OF account_origin, system_key ON accounts
WHEN NEW.account_origin IS NOT OLD.account_origin OR NEW.system_key IS NOT OLD.system_key
BEGIN
  SELECT RAISE(ABORT, 'Account system identity is immutable');
END;

CREATE TRIGGER system_account_classification_immutable
BEFORE UPDATE OF group_code, type_code, nature_code, currency_code, ledger_account_id ON accounts
WHEN OLD.account_origin='system' AND (
  NEW.group_code IS NOT OLD.group_code OR NEW.type_code IS NOT OLD.type_code OR
  NEW.nature_code IS NOT OLD.nature_code OR NEW.currency_code IS NOT OLD.currency_code OR
  NEW.ledger_account_id IS NOT OLD.ledger_account_id
)
BEGIN
  SELECT RAISE(ABORT, 'System Account classification and ledger mapping are immutable');
END;

CREATE TRIGGER ledger_account_mapping_update_guard
BEFORE UPDATE OF chart_account_id, currency_code, linked_account_id, linked_account_nature ON ledger_accounts
BEGIN
  SELECT CASE WHEN NEW.linked_account_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM chart_accounts c
    WHERE c.chart_account_id=NEW.chart_account_id
      AND c.account_class=NEW.linked_account_nature AND c.is_system=0
  ) THEN RAISE(ABORT, 'user Ledger Account must use matching shared asset/liability Chart Account') END;
  SELECT CASE WHEN EXISTS (
    SELECT 1 FROM accounts a
    WHERE a.book_id=OLD.book_id AND a.ledger_account_id=OLD.ledger_account_id
      AND (a.currency_code<>NEW.currency_code OR a.account_id IS NOT NEW.linked_account_id
        OR a.nature_code IS NOT NEW.linked_account_nature)
  ) THEN RAISE(ABORT, 'Ledger Account mapping cannot diverge from its Account') END;
  SELECT CASE WHEN EXISTS (
    SELECT 1 FROM ledger_entries e JOIN journals j
      ON j.book_id=e.book_id AND j.journal_id=e.journal_id
    WHERE e.book_id=OLD.book_id AND e.ledger_account_id=OLD.ledger_account_id
      AND j.status='posted'
  ) THEN RAISE(ABORT, 'Ledger Account mapping is immutable after posted history') END;
END;

CREATE TABLE transactions (
  book_id TEXT NOT NULL,
  transaction_id TEXT NOT NULL,
  operation_namespace TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  transaction_type TEXT NOT NULL CHECK (transaction_type IN (
    'expense','income','transfer','credit_card_charge','initial_balance',
    'balance_reconciliation','debt','balance_adjustment'
  )),
  source_code TEXT NOT NULL,
  from_account_id TEXT,
  to_account_id TEXT,
  amount_minor INTEGER NOT NULL CHECK (
    typeof(amount_minor) = 'integer' AND amount_minor BETWEEN -9000000000000000 AND 9000000000000000 AND amount_minor > 0
  ),
  currency_code TEXT NOT NULL REFERENCES currencies(code) ON UPDATE RESTRICT ON DELETE RESTRICT,
  category_id TEXT,
  subcategory_id TEXT,
  payment_method TEXT,
  note TEXT,
  is_exceptional INTEGER NOT NULL DEFAULT 0 CHECK (typeof(is_exceptional) = 'integer' AND is_exceptional IN (0,1)),
  actor_member_id TEXT,
  initiated_by_principal_id TEXT NOT NULL,
  commitment_id TEXT,
  schedule_rule_id TEXT,
  occurrence_id TEXT,
  origin_reference TEXT,
  occurred_at_utc TEXT NOT NULL,
  local_date TEXT NOT NULL CHECK (length(local_date) = 10 AND local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  time_zone_id TEXT NOT NULL CHECK (length(trim(time_zone_id)) > 0),
  created_at_utc TEXT NOT NULL,
  posting_state TEXT NOT NULL DEFAULT 'draft' CHECK (posting_state IN ('draft','posted')),
  PRIMARY KEY (book_id, transaction_id),
  UNIQUE (book_id, operation_namespace, operation_id),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  FOREIGN KEY (book_id, from_account_id) REFERENCES accounts(book_id, account_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  FOREIGN KEY (book_id, to_account_id) REFERENCES accounts(book_id, account_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  FOREIGN KEY (book_id, actor_member_id) REFERENCES members(book_id, member_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  FOREIGN KEY (initiated_by_principal_id) REFERENCES principals(principal_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CHECK (
    (transaction_type = 'expense' AND from_account_id IS NOT NULL AND to_account_id IS NULL) OR
    (transaction_type = 'income' AND from_account_id IS NULL AND to_account_id IS NOT NULL) OR
    (transaction_type = 'transfer' AND from_account_id IS NOT NULL AND to_account_id IS NOT NULL AND from_account_id <> to_account_id) OR
    (transaction_type = 'credit_card_charge' AND from_account_id IS NULL AND to_account_id IS NOT NULL) OR
    (transaction_type IN ('initial_balance','balance_reconciliation') AND from_account_id IS NULL AND to_account_id IS NULL) OR
    transaction_type IN ('debt','balance_adjustment')
  )
);
CREATE INDEX ix_transactions_book_date ON transactions(book_id, local_date, occurred_at_utc);
CREATE INDEX ix_transactions_book_account_date ON transactions(book_id, from_account_id, local_date, occurred_at_utc);
CREATE INDEX ix_transactions_book_category_date ON transactions(book_id, category_id, local_date);
CREATE INDEX ix_transactions_initiator_date ON transactions(book_id, initiated_by_principal_id, local_date);
CREATE INDEX ix_transactions_occurrence ON transactions(book_id, schedule_rule_id, occurrence_id)
  WHERE occurrence_id IS NOT NULL;

CREATE TRIGGER transaction_account_currency_insert
BEFORE INSERT ON transactions
BEGIN
  SELECT CASE WHEN NEW.from_account_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.from_account_id AND a.currency_code=NEW.currency_code
  ) THEN RAISE(ABORT, 'source Account currency mismatch') END;
  SELECT CASE WHEN NEW.to_account_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.to_account_id AND a.currency_code=NEW.currency_code
  ) THEN RAISE(ABORT, 'destination Account currency mismatch') END;
  SELECT CASE WHEN NEW.transaction_type='expense' AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.from_account_id
      AND a.group_code IN ('liquidity','savings') AND a.nature_code='asset'
  ) THEN RAISE(ABORT, 'ordinary Expense source must be liquidity or real savings asset') END;
  SELECT CASE WHEN NEW.transaction_type='income' AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.to_account_id AND a.nature_code='asset'
  ) THEN RAISE(ABORT, 'Income destination must be an asset') END;
  SELECT CASE WHEN NEW.transaction_type='credit_card_charge' AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.to_account_id AND a.nature_code='liability' AND a.type_code='creditCard'
  ) THEN RAISE(ABORT, 'Card Charge destination must be a credit-card liability') END;
END;

CREATE TRIGGER transaction_insert_must_be_draft
BEFORE INSERT ON transactions
WHEN NEW.posting_state <> 'draft'
BEGIN
  SELECT RAISE(ABORT, 'Transaction must be inserted as draft and posted through the validated transition');
END;

CREATE TRIGGER transaction_account_currency_and_semantics_update
BEFORE UPDATE OF transaction_type, from_account_id, to_account_id, currency_code, amount_minor ON transactions
WHEN OLD.posting_state='draft'
BEGIN
  SELECT CASE WHEN NEW.from_account_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.from_account_id AND a.currency_code=NEW.currency_code
  ) THEN RAISE(ABORT, 'source Account currency mismatch') END;
  SELECT CASE WHEN NEW.to_account_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.to_account_id AND a.currency_code=NEW.currency_code
  ) THEN RAISE(ABORT, 'destination Account currency mismatch') END;
  SELECT CASE WHEN NEW.transaction_type='expense' AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.from_account_id
      AND a.group_code IN ('liquidity','savings') AND a.nature_code='asset'
  ) THEN RAISE(ABORT, 'ordinary Expense source must be liquidity or real savings asset') END;
  SELECT CASE WHEN NEW.transaction_type='income' AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.to_account_id AND a.nature_code='asset'
  ) THEN RAISE(ABORT, 'Income destination must be an asset') END;
  SELECT CASE WHEN NEW.transaction_type='credit_card_charge' AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.book_id=NEW.book_id AND a.account_id=NEW.to_account_id AND a.nature_code='liability' AND a.type_code='creditCard'
  ) THEN RAISE(ABORT, 'Card Charge destination must be a credit-card liability') END;
END;

-- Once a posted Journal exists, the event's meaning/provenance cannot change
-- while its Transaction is awaiting the final posted-state transition.
CREATE TRIGGER transaction_frozen_after_journal_post
BEFORE UPDATE OF book_id, transaction_id, operation_namespace, operation_id,
  transaction_type, source_code, from_account_id, to_account_id, amount_minor,
  currency_code, category_id, subcategory_id, payment_method, note,
  is_exceptional, actor_member_id, initiated_by_principal_id, commitment_id, schedule_rule_id,
  occurrence_id, origin_reference, occurred_at_utc, local_date, time_zone_id,
  created_at_utc ON transactions
WHEN EXISTS (
  SELECT 1 FROM journals j
  WHERE j.book_id=OLD.book_id AND j.transaction_id=OLD.transaction_id AND j.status='posted'
)
BEGIN
  SELECT RAISE(ABORT, 'Transaction event data is immutable after its Journal is posted');
END;

CREATE TRIGGER transaction_immutable_when_posted
BEFORE UPDATE ON transactions WHEN OLD.posting_state='posted'
BEGIN SELECT RAISE(ABORT, 'posted Transaction is immutable'); END;
CREATE TRIGGER transaction_no_delete_when_posted
BEFORE DELETE ON transactions WHEN OLD.posting_state='posted'
BEGIN SELECT RAISE(ABORT, 'posted Transaction cannot be hard-deleted'); END;

CREATE TABLE opening_balance_details (
  book_id TEXT NOT NULL,
  transaction_id TEXT NOT NULL,
  account_id TEXT NOT NULL,
  amount_minor INTEGER NOT NULL CHECK (
    typeof(amount_minor)='integer' AND amount_minor BETWEEN -9000000000000000 AND 9000000000000000 AND amount_minor > 0
  ),
  currency_code TEXT NOT NULL REFERENCES currencies(code) ON UPDATE RESTRICT ON DELETE RESTRICT,
  effective_at_utc TEXT NOT NULL,
  local_date TEXT NOT NULL CHECK (length(local_date)=10 AND local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  time_zone_id TEXT NOT NULL CHECK (length(trim(time_zone_id)) > 0),
  PRIMARY KEY (book_id, transaction_id),
  FOREIGN KEY (book_id, transaction_id) REFERENCES transactions(book_id, transaction_id) ON DELETE RESTRICT,
  FOREIGN KEY (book_id, account_id) REFERENCES accounts(book_id, account_id) ON DELETE RESTRICT
);

CREATE TABLE reconciliation_details (
  book_id TEXT NOT NULL,
  transaction_id TEXT NOT NULL,
  target_account_id TEXT NOT NULL,
  observed_minor INTEGER NOT NULL CHECK (typeof(observed_minor)='integer' AND observed_minor BETWEEN -9000000000000000 AND 9000000000000000),
  reference_minor INTEGER NOT NULL CHECK (typeof(reference_minor)='integer' AND reference_minor BETWEEN -9000000000000000 AND 9000000000000000),
  difference_minor INTEGER NOT NULL CHECK (typeof(difference_minor)='integer' AND difference_minor BETWEEN -9000000000000000 AND 9000000000000000),
  currency_code TEXT NOT NULL REFERENCES currencies(code) ON UPDATE RESTRICT ON DELETE RESTRICT,
  reason_code TEXT NOT NULL CHECK (length(trim(reason_code)) > 0),
  PRIMARY KEY (book_id, transaction_id),
  FOREIGN KEY (book_id, transaction_id) REFERENCES transactions(book_id, transaction_id) ON DELETE RESTRICT,
  FOREIGN KEY (book_id, target_account_id) REFERENCES accounts(book_id, account_id) ON DELETE RESTRICT,
  CHECK (observed_minor - reference_minor = difference_minor),
  CHECK (difference_minor <> 0)
);

CREATE TRIGGER opening_balance_currency_guard
BEFORE INSERT ON opening_balance_details
BEGIN
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM transactions t JOIN accounts a ON a.book_id=t.book_id AND a.account_id=NEW.account_id
    WHERE t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      AND t.transaction_type='initial_balance' AND t.currency_code=NEW.currency_code
      AND a.currency_code=NEW.currency_code AND t.amount_minor=NEW.amount_minor
      AND t.local_date=NEW.local_date AND t.time_zone_id=NEW.time_zone_id
  ) THEN RAISE(ABORT, 'Opening Balance detail does not match transaction/account snapshot') END;
END;

CREATE TRIGGER reconciliation_currency_guard
BEFORE INSERT ON reconciliation_details
BEGIN
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM transactions t JOIN accounts a ON a.book_id=t.book_id AND a.account_id=NEW.target_account_id
    WHERE t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      AND t.transaction_type='balance_reconciliation' AND t.currency_code=NEW.currency_code
      AND a.currency_code=NEW.currency_code
  ) THEN RAISE(ABORT, 'Reconciliation detail does not match transaction/account currency') END;
END;

CREATE TRIGGER opening_details_immutable_after_post
BEFORE UPDATE ON opening_balance_details
WHEN EXISTS (SELECT 1 FROM transactions t WHERE t.book_id=OLD.book_id
  AND t.transaction_id=OLD.transaction_id AND t.posting_state='posted')
BEGIN SELECT RAISE(ABORT, 'posted Opening Balance details are immutable'); END;
CREATE TRIGGER opening_details_no_delete_after_post
BEFORE DELETE ON opening_balance_details
WHEN EXISTS (SELECT 1 FROM transactions t WHERE t.book_id=OLD.book_id
  AND t.transaction_id=OLD.transaction_id AND t.posting_state='posted')
BEGIN SELECT RAISE(ABORT, 'posted Opening Balance details cannot be deleted'); END;
CREATE TRIGGER reconciliation_details_immutable_after_post
BEFORE UPDATE ON reconciliation_details
WHEN EXISTS (SELECT 1 FROM transactions t WHERE t.book_id=OLD.book_id
  AND t.transaction_id=OLD.transaction_id AND t.posting_state='posted')
BEGIN SELECT RAISE(ABORT, 'posted Reconciliation details are immutable'); END;
CREATE TRIGGER reconciliation_details_no_delete_after_post
BEFORE DELETE ON reconciliation_details
WHEN EXISTS (SELECT 1 FROM transactions t WHERE t.book_id=OLD.book_id
  AND t.transaction_id=OLD.transaction_id AND t.posting_state='posted')
BEGIN SELECT RAISE(ABORT, 'posted Reconciliation details cannot be deleted'); END;

CREATE TABLE financial_corrections (
  book_id TEXT NOT NULL,
  correction_id TEXT NOT NULL,
  original_transaction_id TEXT NOT NULL,
  replacement_transaction_id TEXT NOT NULL,
  reason_code TEXT NOT NULL,
  initiated_by_principal_id TEXT NOT NULL,
  occurred_at_utc TEXT NOT NULL,
  local_date TEXT NOT NULL CHECK (length(local_date)=10 AND local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  time_zone_id TEXT NOT NULL,
  operation_namespace TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  PRIMARY KEY (book_id, correction_id),
  UNIQUE (book_id, original_transaction_id),
  UNIQUE (book_id, replacement_transaction_id),
  UNIQUE (book_id, operation_namespace, operation_id),
  CHECK (original_transaction_id <> replacement_transaction_id),
  FOREIGN KEY (book_id, original_transaction_id) REFERENCES transactions(book_id, transaction_id) ON DELETE RESTRICT,
  FOREIGN KEY (book_id, replacement_transaction_id) REFERENCES transactions(book_id, transaction_id) ON DELETE RESTRICT,
  FOREIGN KEY (initiated_by_principal_id) REFERENCES principals(principal_id) ON UPDATE RESTRICT ON DELETE RESTRICT
);

CREATE TABLE financial_invalidations (
  book_id TEXT NOT NULL,
  invalidation_id TEXT NOT NULL,
  original_transaction_id TEXT NOT NULL,
  reason_code TEXT NOT NULL,
  initiated_by_principal_id TEXT NOT NULL,
  occurred_at_utc TEXT NOT NULL,
  local_date TEXT NOT NULL CHECK (length(local_date)=10 AND local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  time_zone_id TEXT NOT NULL,
  operation_namespace TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  PRIMARY KEY (book_id, invalidation_id),
  UNIQUE (book_id, original_transaction_id),
  UNIQUE (book_id, operation_namespace, operation_id),
  FOREIGN KEY (book_id, original_transaction_id) REFERENCES transactions(book_id, transaction_id) ON DELETE RESTRICT,
  FOREIGN KEY (initiated_by_principal_id) REFERENCES principals(principal_id) ON UPDATE RESTRICT ON DELETE RESTRICT
);

CREATE TRIGGER correction_terminal_source_guard
BEFORE INSERT ON financial_corrections
BEGIN
  SELECT CASE WHEN EXISTS (SELECT 1 FROM financial_invalidations i
    WHERE i.book_id=NEW.book_id AND i.original_transaction_id=NEW.original_transaction_id)
    THEN RAISE(ABORT, 'original Transaction already invalidated') END;
END;
CREATE TRIGGER invalidation_terminal_source_guard
BEFORE INSERT ON financial_invalidations
BEGIN
  SELECT CASE WHEN EXISTS (SELECT 1 FROM financial_corrections c
    WHERE c.book_id=NEW.book_id AND c.original_transaction_id=NEW.original_transaction_id)
    THEN RAISE(ABORT, 'original Transaction already corrected') END;
END;

CREATE TRIGGER financial_corrections_no_update
BEFORE UPDATE ON financial_corrections
BEGIN SELECT RAISE(ABORT, 'Financial Corrections are append-only'); END;
CREATE TRIGGER financial_corrections_no_delete
BEFORE DELETE ON financial_corrections
BEGIN SELECT RAISE(ABORT, 'Financial Corrections are append-only'); END;
CREATE TRIGGER financial_invalidations_no_update
BEFORE UPDATE ON financial_invalidations
BEGIN SELECT RAISE(ABORT, 'Financial Invalidations are append-only'); END;
CREATE TRIGGER financial_invalidations_no_delete
BEFORE DELETE ON financial_invalidations
BEGIN SELECT RAISE(ABORT, 'Financial Invalidations are append-only'); END;

CREATE TABLE journals (
  book_id TEXT NOT NULL,
  journal_id TEXT NOT NULL,
  transaction_id TEXT NOT NULL,
  correction_id TEXT,
  invalidation_id TEXT,
  journal_role TEXT NOT NULL CHECK (journal_role IN ('primary','reversal','replacement')),
  status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','posted')),
  occurred_at_utc TEXT NOT NULL,
  local_date TEXT NOT NULL CHECK (length(local_date)=10 AND local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  time_zone_id TEXT NOT NULL,
  created_at_utc TEXT NOT NULL,
  PRIMARY KEY (book_id, journal_id),
  FOREIGN KEY (book_id, transaction_id) REFERENCES transactions(book_id, transaction_id) ON DELETE RESTRICT,
  FOREIGN KEY (book_id, correction_id) REFERENCES financial_corrections(book_id, correction_id) ON DELETE RESTRICT,
  FOREIGN KEY (book_id, invalidation_id) REFERENCES financial_invalidations(book_id, invalidation_id) ON DELETE RESTRICT,
  CHECK ((journal_role='primary' AND correction_id IS NULL AND invalidation_id IS NULL) OR
         (journal_role='reversal' AND ((correction_id IS NOT NULL) <> (invalidation_id IS NOT NULL))) OR
         (journal_role='replacement' AND correction_id IS NOT NULL AND invalidation_id IS NULL))
);

CREATE TRIGGER journal_insert_must_be_draft
BEFORE INSERT ON journals
WHEN NEW.status <> 'draft'
BEGIN
  SELECT RAISE(ABORT, 'Journal must be inserted as draft and posted through the validated transition');
END;
CREATE UNIQUE INDEX uq_journal_primary_per_transaction
  ON journals(book_id, transaction_id) WHERE journal_role='primary';
CREATE UNIQUE INDEX uq_journal_correction_role
  ON journals(book_id, correction_id, journal_role) WHERE correction_id IS NOT NULL;
CREATE UNIQUE INDEX uq_journal_invalidation_role
  ON journals(book_id, invalidation_id, journal_role) WHERE invalidation_id IS NOT NULL;

CREATE TABLE ledger_entries (
  book_id TEXT NOT NULL,
  journal_id TEXT NOT NULL,
  entry_id TEXT NOT NULL,
  line_number INTEGER NOT NULL CHECK (typeof(line_number)='integer' AND line_number BETWEEN 0 AND 999),
  ledger_account_id TEXT NOT NULL,
  entry_side TEXT NOT NULL CHECK (entry_side IN ('debit','credit')),
  amount_minor INTEGER NOT NULL CHECK (
    typeof(amount_minor)='integer' AND amount_minor BETWEEN -9000000000000000 AND 9000000000000000 AND amount_minor > 0
  ),
  currency_code TEXT NOT NULL REFERENCES currencies(code) ON UPDATE RESTRICT ON DELETE RESTRICT,
  occurred_at_utc TEXT NOT NULL,
  local_date TEXT NOT NULL CHECK (length(local_date)=10 AND local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  time_zone_id TEXT NOT NULL,
  PRIMARY KEY (book_id, entry_id),
  UNIQUE (book_id, journal_id, line_number),
  FOREIGN KEY (book_id, journal_id) REFERENCES journals(book_id, journal_id) ON DELETE RESTRICT,
  FOREIGN KEY (book_id, ledger_account_id) REFERENCES ledger_accounts(book_id, ledger_account_id) ON DELETE RESTRICT
);
CREATE INDEX ix_ledger_entries_book_account_date
  ON ledger_entries(book_id, ledger_account_id, currency_code, local_date, occurred_at_utc);
CREATE INDEX ix_ledger_entries_journal ON ledger_entries(book_id, journal_id, line_number);

CREATE TRIGGER ledger_entry_draft_only_insert
BEFORE INSERT ON ledger_entries
BEGIN
  SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM journals j
    WHERE j.book_id=NEW.book_id AND j.journal_id=NEW.journal_id AND j.status='draft')
    THEN RAISE(ABORT, 'Ledger Entries may only be added to a draft Journal') END;
  SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM ledger_accounts la
    WHERE la.book_id=NEW.book_id AND la.ledger_account_id=NEW.ledger_account_id AND la.currency_code=NEW.currency_code)
    THEN RAISE(ABORT, 'Ledger Account book/currency mismatch') END;
  SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM journals j JOIN transactions t
    ON t.book_id=j.book_id AND t.transaction_id=j.transaction_id
    WHERE j.book_id=NEW.book_id AND j.journal_id=NEW.journal_id
      AND t.occurred_at_utc=NEW.occurred_at_utc AND t.local_date=NEW.local_date AND t.time_zone_id=NEW.time_zone_id
      AND j.occurred_at_utc=NEW.occurred_at_utc AND j.local_date=NEW.local_date AND j.time_zone_id=NEW.time_zone_id)
    THEN RAISE(ABORT, 'Transaction, Journal and Ledger date snapshot mismatch') END;
END;

CREATE TRIGGER ledger_entry_immutable_after_post_insert
BEFORE UPDATE ON ledger_entries
BEGIN
  SELECT CASE WHEN EXISTS (SELECT 1 FROM journals j
    WHERE j.book_id=OLD.book_id AND j.journal_id=OLD.journal_id AND j.status='posted')
    THEN RAISE(ABORT, 'posted Ledger Entry is immutable') END;
END;
CREATE TRIGGER ledger_entry_immutable_after_post_delete
BEFORE DELETE ON ledger_entries
BEGIN
  SELECT CASE WHEN EXISTS (SELECT 1 FROM journals j
    WHERE j.book_id=OLD.book_id AND j.journal_id=OLD.journal_id AND j.status='posted')
    THEN RAISE(ABORT, 'posted Ledger Entry cannot be deleted') END;
END;

CREATE TRIGGER ledger_entry_draft_only_update_validation
BEFORE UPDATE ON ledger_entries
BEGIN
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM journals j WHERE j.book_id=NEW.book_id AND j.journal_id=NEW.journal_id AND j.status='draft'
  ) THEN RAISE(ABORT, 'Ledger Entries may only be updated inside a draft Journal') END;
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM ledger_accounts la WHERE la.book_id=NEW.book_id
      AND la.ledger_account_id=NEW.ledger_account_id AND la.currency_code=NEW.currency_code
  ) THEN RAISE(ABORT, 'Ledger Account book/currency mismatch') END;
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM journals j JOIN transactions t
      ON t.book_id=j.book_id AND t.transaction_id=j.transaction_id
    WHERE j.book_id=NEW.book_id AND j.journal_id=NEW.journal_id
      AND t.occurred_at_utc=NEW.occurred_at_utc AND t.local_date=NEW.local_date AND t.time_zone_id=NEW.time_zone_id
      AND j.occurred_at_utc=NEW.occurred_at_utc AND j.local_date=NEW.local_date AND j.time_zone_id=NEW.time_zone_id
  ) THEN RAISE(ABORT, 'Transaction, Journal and Ledger date snapshot mismatch') END;
END;

-- At most 1000 lines (line_number 0..999), each at most 9e15 minor
-- units. Therefore each debit/credit integer SUM is bounded by 9e18, below
-- SQLite's signed 64-bit maximum. Account-history balances are NOT summed in
-- SQL; repositories use checked BigInt accumulation per ADR-081.

CREATE TRIGGER journal_posting_validation
BEFORE UPDATE OF status ON journals WHEN OLD.status='draft' AND NEW.status='posted'
BEGIN
  SELECT CASE WHEN (SELECT count(*) FROM ledger_entries e
    WHERE e.book_id=NEW.book_id AND e.journal_id=NEW.journal_id) < 2
    THEN RAISE(ABORT, 'Journal requires at least two Ledger Entries') END;
  SELECT CASE WHEN EXISTS (
    SELECT currency_code FROM ledger_entries e
    WHERE e.book_id=NEW.book_id AND e.journal_id=NEW.journal_id
    GROUP BY currency_code
    HAVING sum(CASE WHEN entry_side='debit' THEN amount_minor ELSE 0 END) <>
           sum(CASE WHEN entry_side='credit' THEN amount_minor ELSE 0 END)
  ) THEN RAISE(ABORT, 'Journal must balance by currency') END;
  SELECT CASE WHEN NEW.journal_role='primary' AND NOT EXISTS (
    SELECT 1 FROM transactions t WHERE t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      AND t.posting_state='draft' AND t.occurred_at_utc=NEW.occurred_at_utc
      AND t.local_date=NEW.local_date AND t.time_zone_id=NEW.time_zone_id
  ) THEN RAISE(ABORT, 'Primary Journal requires matching draft Transaction') END;
  SELECT CASE WHEN NEW.journal_role='reversal' AND NOT EXISTS (
    SELECT 1 FROM financial_invalidations i JOIN transactions t
      ON t.book_id=i.book_id AND t.transaction_id=i.original_transaction_id
    WHERE i.book_id=NEW.book_id AND i.invalidation_id=NEW.invalidation_id
      AND t.transaction_id=NEW.transaction_id AND t.posting_state='posted'
  ) AND NOT EXISTS (
    SELECT 1 FROM financial_corrections c JOIN transactions t
      ON t.book_id=c.book_id AND t.transaction_id=c.original_transaction_id
    WHERE c.book_id=NEW.book_id AND c.correction_id=NEW.correction_id
      AND t.transaction_id=NEW.transaction_id AND t.posting_state='posted'
  ) THEN RAISE(ABORT, 'Reversal Journal must reference posted original Transaction') END;
  SELECT CASE WHEN NEW.journal_role='replacement' AND NOT EXISTS (
    SELECT 1 FROM financial_corrections c JOIN transactions t
      ON t.book_id=c.book_id AND t.transaction_id=c.replacement_transaction_id
    WHERE c.book_id=NEW.book_id AND c.correction_id=NEW.correction_id
      AND t.transaction_id=NEW.transaction_id AND t.posting_state='draft'
  ) THEN RAISE(ABORT, 'Replacement Journal must reference replacement Transaction') END;
  SELECT CASE WHEN NEW.journal_role='primary' AND EXISTS (
    SELECT 1 FROM transactions t WHERE t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      AND t.transaction_type='expense'
  ) AND (
    NOT EXISTS (SELECT 1 FROM ledger_entries e JOIN ledger_accounts la
      ON la.book_id=e.book_id AND la.ledger_account_id=e.ledger_account_id
      JOIN chart_accounts c ON c.chart_account_id=la.chart_account_id
      JOIN transactions t ON t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      WHERE e.book_id=NEW.book_id AND e.journal_id=NEW.journal_id AND e.entry_side='debit'
        AND c.chart_account_id='expense' AND e.amount_minor=t.amount_minor AND e.currency_code=t.currency_code)
    OR NOT EXISTS (SELECT 1 FROM ledger_entries e JOIN ledger_accounts la
      ON la.book_id=e.book_id AND la.ledger_account_id=e.ledger_account_id
      JOIN accounts a ON a.book_id=la.book_id AND a.account_id=la.linked_account_id
      JOIN transactions t ON t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      WHERE e.book_id=NEW.book_id AND e.journal_id=NEW.journal_id AND e.entry_side='credit'
        AND a.account_id=t.from_account_id AND e.amount_minor=t.amount_minor AND e.currency_code=t.currency_code)
  ) THEN RAISE(ABORT, 'Expense Journal must debit Expense and credit its source Account') END;
  SELECT CASE WHEN NEW.journal_role='primary' AND EXISTS (
    SELECT 1 FROM transactions t WHERE t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      AND t.transaction_type='initial_balance'
  ) AND NOT EXISTS (
    SELECT 1 FROM opening_balance_details d JOIN accounts a
      ON a.book_id=d.book_id AND a.account_id=d.account_id
    JOIN ledger_accounts user_la ON user_la.book_id=a.book_id AND user_la.ledger_account_id=a.ledger_account_id
    JOIN ledger_accounts equity_la ON equity_la.book_id=d.book_id AND equity_la.currency_code=d.currency_code
    JOIN chart_accounts equity_ca ON equity_ca.chart_account_id=equity_la.chart_account_id
      AND equity_ca.chart_account_id='opening_balance_equity'
    WHERE d.book_id=NEW.book_id AND d.transaction_id=NEW.transaction_id
      AND EXISTS (SELECT 1 FROM ledger_entries e WHERE e.book_id=NEW.book_id AND e.journal_id=NEW.journal_id
        AND e.ledger_account_id=user_la.ledger_account_id AND e.amount_minor=d.amount_minor
        AND e.currency_code=d.currency_code
        AND e.entry_side=CASE WHEN a.nature_code='asset' THEN 'debit' ELSE 'credit' END)
      AND EXISTS (SELECT 1 FROM ledger_entries e WHERE e.book_id=NEW.book_id AND e.journal_id=NEW.journal_id
        AND e.ledger_account_id=equity_la.ledger_account_id AND e.amount_minor=d.amount_minor
        AND e.currency_code=d.currency_code
        AND e.entry_side=CASE WHEN a.nature_code='asset' THEN 'credit' ELSE 'debit' END)
  ) THEN RAISE(ABORT, 'Opening Balance Journal direction/details mismatch') END;
  SELECT CASE WHEN NEW.journal_role='primary' AND EXISTS (
    SELECT 1 FROM transactions t WHERE t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      AND t.transaction_type='balance_reconciliation'
  ) AND NOT EXISTS (
    SELECT 1 FROM reconciliation_details d JOIN accounts a
      ON a.book_id=d.book_id AND a.account_id=d.target_account_id
    JOIN ledger_accounts user_la ON user_la.book_id=a.book_id AND user_la.ledger_account_id=a.ledger_account_id
    JOIN chart_accounts user_ca ON user_ca.chart_account_id=user_la.chart_account_id
    JOIN ledger_accounts equity_la ON equity_la.book_id=d.book_id AND equity_la.currency_code=d.currency_code
    JOIN chart_accounts equity_ca ON equity_ca.chart_account_id=equity_la.chart_account_id
      AND equity_ca.chart_account_id='balance_reconciliation_equity'
    WHERE d.book_id=NEW.book_id AND d.transaction_id=NEW.transaction_id
      AND EXISTS (SELECT 1 FROM ledger_entries e WHERE e.book_id=NEW.book_id AND e.journal_id=NEW.journal_id
        AND e.ledger_account_id=user_la.ledger_account_id AND e.amount_minor=abs(d.difference_minor)
        AND e.currency_code=d.currency_code AND e.entry_side=
          CASE WHEN d.difference_minor>0 THEN user_ca.normal_side
            WHEN user_ca.normal_side='debit' THEN 'credit' ELSE 'debit' END)
      AND EXISTS (SELECT 1 FROM ledger_entries e WHERE e.book_id=NEW.book_id AND e.journal_id=NEW.journal_id
        AND e.ledger_account_id=equity_la.ledger_account_id AND e.amount_minor=abs(d.difference_minor)
        AND e.currency_code=d.currency_code AND e.entry_side=
          CASE WHEN d.difference_minor>0 THEN
            CASE WHEN user_ca.normal_side='debit' THEN 'credit' ELSE 'debit' END
            ELSE user_ca.normal_side END)
  ) THEN RAISE(ABORT, 'Reconciliation Journal direction/details mismatch') END;
END;

CREATE TRIGGER transaction_post_requires_journal
BEFORE UPDATE OF posting_state ON transactions WHEN OLD.posting_state='draft' AND NEW.posting_state='posted'
BEGIN
  SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM journals j
    WHERE j.book_id=NEW.book_id AND j.transaction_id=NEW.transaction_id AND j.status='posted'
      AND (j.journal_role='primary' OR j.journal_role='replacement'))
    THEN RAISE(ABORT, 'Transaction cannot post without a posted primary/replacement Journal') END;
END;

CREATE TRIGGER posted_journal_immutable
BEFORE UPDATE ON journals WHEN OLD.status='posted'
BEGIN SELECT RAISE(ABORT, 'posted Journal is immutable'); END;
CREATE TRIGGER posted_journal_no_delete
BEFORE DELETE ON journals WHEN OLD.status='posted'
BEGIN SELECT RAISE(ABORT, 'posted Journal cannot be deleted'); END;

CREATE TABLE financial_idempotency_receipts (
  book_id TEXT NOT NULL,
  operation_namespace TEXT NOT NULL,
  idempotency_key TEXT NOT NULL,
  initiated_by_principal_id TEXT NOT NULL,
  request_fingerprint TEXT NOT NULL CHECK (length(trim(request_fingerprint)) > 0),
  result_type TEXT NOT NULL CHECK (result_type = 'operationSucceeded'),
  completed_at_utc TEXT NOT NULL,
  PRIMARY KEY (book_id, operation_namespace, idempotency_key),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE RESTRICT,
  FOREIGN KEY (initiated_by_principal_id) REFERENCES principals(principal_id) ON UPDATE RESTRICT ON DELETE RESTRICT
);

CREATE TABLE idempotency_transactions (
  book_id TEXT NOT NULL,
  operation_namespace TEXT NOT NULL,
  idempotency_key TEXT NOT NULL,
  ordinal INTEGER NOT NULL CHECK (typeof(ordinal)='integer' AND ordinal >= 0),
  transaction_id TEXT NOT NULL,
  PRIMARY KEY (book_id, operation_namespace, idempotency_key, ordinal),
  FOREIGN KEY (book_id, operation_namespace, idempotency_key)
    REFERENCES financial_idempotency_receipts(book_id, operation_namespace, idempotency_key) ON DELETE RESTRICT,
  FOREIGN KEY (book_id, transaction_id) REFERENCES transactions(book_id, transaction_id) ON DELETE RESTRICT
);

CREATE TABLE idempotency_mutations (
  book_id TEXT NOT NULL,
  operation_namespace TEXT NOT NULL,
  idempotency_key TEXT NOT NULL,
  ordinal INTEGER NOT NULL CHECK (typeof(ordinal)='integer' AND ordinal >= 0),
  mutation_id TEXT NOT NULL,
  PRIMARY KEY (book_id, operation_namespace, idempotency_key, ordinal),
  FOREIGN KEY (book_id, operation_namespace, idempotency_key)
    REFERENCES financial_idempotency_receipts(book_id, operation_namespace, idempotency_key) ON DELETE RESTRICT
);

CREATE TABLE idempotency_balance_changes (
  book_id TEXT NOT NULL,
  operation_namespace TEXT NOT NULL,
  idempotency_key TEXT NOT NULL,
  ordinal INTEGER NOT NULL CHECK (typeof(ordinal)='integer' AND ordinal >= 0),
  account_id TEXT NOT NULL,
  currency_code TEXT NOT NULL REFERENCES currencies(code),
  balance_change_minor INTEGER NOT NULL CHECK (
    typeof(balance_change_minor)='integer' AND balance_change_minor BETWEEN -9000000000000000 AND 9000000000000000
  ),
  PRIMARY KEY (book_id, operation_namespace, idempotency_key, ordinal),
  FOREIGN KEY (book_id, operation_namespace, idempotency_key)
    REFERENCES financial_idempotency_receipts(book_id, operation_namespace, idempotency_key) ON DELETE RESTRICT,
  FOREIGN KEY (book_id, account_id, currency_code) REFERENCES accounts(book_id, account_id, currency_code) ON DELETE RESTRICT
);

CREATE TRIGGER receipt_requires_posted_transaction_insert
BEFORE INSERT ON idempotency_transactions
BEGIN
  SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM transactions t
    WHERE t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id AND t.posting_state='posted')
    THEN RAISE(ABORT, 'idempotency result may only reference a posted Transaction') END;
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1 FROM transactions t JOIN financial_idempotency_receipts r
      ON r.book_id=NEW.book_id AND r.operation_namespace=NEW.operation_namespace
     AND r.idempotency_key=NEW.idempotency_key
    WHERE t.book_id=NEW.book_id AND t.transaction_id=NEW.transaction_id
      AND t.initiated_by_principal_id=r.initiated_by_principal_id
  ) THEN RAISE(ABORT, 'idempotency receipt initiator must match result Transaction initiator') END;
END;

CREATE TABLE schedule_occurrence_keys (
  book_id TEXT NOT NULL,
  schedule_rule_id TEXT NOT NULL,
  canonical_slot_key TEXT NOT NULL,
  slot_time_zone_id TEXT NOT NULL,
  occurrence_id TEXT NOT NULL,
  PRIMARY KEY (book_id, occurrence_id),
  UNIQUE (book_id, schedule_rule_id, canonical_slot_key),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE RESTRICT
);

CREATE TRIGGER idempotency_receipt_no_update
BEFORE UPDATE ON financial_idempotency_receipts
BEGIN SELECT RAISE(ABORT, 'Idempotency receipts are immutable'); END;
CREATE TRIGGER idempotency_receipt_no_delete
BEFORE DELETE ON financial_idempotency_receipts
BEGIN SELECT RAISE(ABORT, 'Idempotency receipts are durable'); END;

CREATE TRIGGER idempotency_transaction_no_update
BEFORE UPDATE ON idempotency_transactions
BEGIN SELECT RAISE(ABORT, 'Idempotency results are immutable'); END;
CREATE TRIGGER idempotency_transaction_no_delete
BEFORE DELETE ON idempotency_transactions
BEGIN SELECT RAISE(ABORT, 'Idempotency results are durable'); END;
CREATE TRIGGER idempotency_mutation_no_update
BEFORE UPDATE ON idempotency_mutations
BEGIN SELECT RAISE(ABORT, 'Idempotency results are immutable'); END;
CREATE TRIGGER idempotency_mutation_no_delete
BEFORE DELETE ON idempotency_mutations
BEGIN SELECT RAISE(ABORT, 'Idempotency results are durable'); END;
CREATE TRIGGER idempotency_balance_change_no_update
BEFORE UPDATE ON idempotency_balance_changes
BEGIN SELECT RAISE(ABORT, 'Idempotency results are immutable'); END;
CREATE TRIGGER idempotency_balance_change_no_delete
BEFORE DELETE ON idempotency_balance_changes
BEGIN SELECT RAISE(ABORT, 'Idempotency results are durable'); END;

-- A Journal can be finalized immediately before its Transaction's final state
-- transition, but the UnitOfWork must commit both together. This view prevents
-- a prematurely committed posted Journal with a still-draft Transaction from
-- affecting any balance read in the meantime.
CREATE VIEW posted_ledger_entries AS
SELECT e.*
FROM ledger_entries e
JOIN journals j
  ON j.book_id=e.book_id AND j.journal_id=e.journal_id AND j.status='posted'
JOIN transactions t
  ON t.book_id=j.book_id AND t.transaction_id=j.transaction_id AND t.posting_state='posted';

-- Balance calculation contract (repository uses checked BigInt, not SUM/REAL):
-- read posted ledger_entries joined to posted journals and the Book Account's
-- mapped ledger_accounts row, filter by book_id and currency_code, accumulate
-- debit/credit separately with checked BigInt, then apply chart_accounts.normal_side.
-- Validate final supported range per ADR-081. Draft/unposted journals never count.
