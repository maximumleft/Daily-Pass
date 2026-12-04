PRAGMA journal_mode=WAL;
CREATE TABLE IF NOT EXISTS subscriber (
    id TEXT PRIMARY KEY, state TEXT NOT NULL, changed TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS notification (
    subscriber TEXT NOT NULL, event TEXT NOT NULL, at TEXT NOT NULL,
    PRIMARY KEY (subscriber, event, at)
);
CREATE TABLE IF NOT EXISTS attempt (
    id INTEGER PRIMARY KEY, subscriber TEXT NOT NULL, day TEXT NOT NULL, sequence INTEGER NOT NULL,
    externalTrxId TEXT NOT NULL, referenceId TEXT, status TEXT NOT NULL, started TEXT NOT NULL,
    retryAt REAL, receipt TEXT, UNIQUE(subscriber, day, sequence)
);
CREATE INDEX IF NOT EXISTS attempts_by_subscriber ON attempt(subscriber, day, id);
CREATE TABLE IF NOT EXISTS job (id TEXT PRIMARY KEY, day TEXT NOT NULL, state TEXT NOT NULL);
