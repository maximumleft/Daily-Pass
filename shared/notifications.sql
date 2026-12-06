CREATE TABLE IF NOT EXISTS notification (
    subscriber TEXT NOT NULL, event TEXT NOT NULL, at TEXT NOT NULL,
    PRIMARY KEY (subscriber, event, at)
);
CREATE INDEX IF NOT EXISTS notifications_by_second ON notification(subscriber, substr(at, 1, 19) DESC);
CREATE TABLE IF NOT EXISTS subscription_period (
    subscriber TEXT PRIMARY KEY, requestId TEXT NOT NULL, startedAt TEXT
);
