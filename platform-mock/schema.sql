PRAGMA journal_mode=WAL;
CREATE TABLE IF NOT EXISTS subscription (subscriber TEXT PRIMARY KEY, state TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS debit (
    externalTrxId TEXT PRIMARY KEY, subscriber TEXT NOT NULL, amount TEXT NOT NULL,
    referenceId TEXT NOT NULL UNIQUE, at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS debits_by_settlement_day ON debit(subscriber, substr(at, 1, 10));
CREATE TABLE IF NOT EXISTS request (
    id INTEGER PRIMARY KEY, subscriber TEXT NOT NULL, externalTrxId TEXT NOT NULL, status TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS received_by_subscriber ON request(subscriber) WHERE status='RECEIVED';
CREATE TABLE IF NOT EXISTS sms (
    id INTEGER PRIMARY KEY, subscriber TEXT NOT NULL, message TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS behavior (
    subscriber TEXT PRIMARY KEY, codes TEXT NOT NULL, hold INTEGER NOT NULL, fault TEXT NOT NULL
);
