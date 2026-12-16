-- Swaraga database schema (SQLite)
-- Source of truth in the Laravel application: API/database/migrations.
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    email_verified_at DATETIME,
    password VARCHAR(255) NOT NULL,
    remember_token VARCHAR(100),
    created_at DATETIME,
    updated_at DATETIME
);

CREATE TABLE IF NOT EXISTS password_reset_tokens (
    email VARCHAR(255) PRIMARY KEY,
    token VARCHAR(255) NOT NULL,
    created_at DATETIME
);

CREATE TABLE IF NOT EXISTS sessions (
    id VARCHAR(255) PRIMARY KEY,
    user_id INTEGER,
    ip_address VARCHAR(45),
    user_agent TEXT,
    payload TEXT NOT NULL,
    last_activity INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS sessions_user_id_index ON sessions(user_id);
CREATE INDEX IF NOT EXISTS sessions_last_activity_index ON sessions(last_activity);

CREATE TABLE IF NOT EXISTS cache (
    key VARCHAR(255) PRIMARY KEY,
    value TEXT NOT NULL,
    expiration INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS cache_expiration_index ON cache(expiration);

CREATE TABLE IF NOT EXISTS cache_locks (
    key VARCHAR(255) PRIMARY KEY,
    owner VARCHAR(255) NOT NULL,
    expiration INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS cache_locks_expiration_index ON cache_locks(expiration);

CREATE TABLE IF NOT EXISTS jobs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    queue VARCHAR(255) NOT NULL,
    payload TEXT NOT NULL,
    attempts INTEGER NOT NULL,
    reserved_at INTEGER,
    available_at INTEGER NOT NULL,
    created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS jobs_queue_index ON jobs(queue);

CREATE TABLE IF NOT EXISTS job_batches (
    id VARCHAR(255) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    total_jobs INTEGER NOT NULL,
    pending_jobs INTEGER NOT NULL,
    failed_jobs INTEGER NOT NULL,
    failed_job_ids TEXT NOT NULL,
    options TEXT,
    cancelled_at INTEGER,
    created_at INTEGER NOT NULL,
    finished_at INTEGER
);

CREATE TABLE IF NOT EXISTS failed_jobs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    uuid VARCHAR(255) NOT NULL UNIQUE,
    connection TEXT NOT NULL,
    queue TEXT NOT NULL,
    payload TEXT NOT NULL,
    exception TEXT NOT NULL,
    failed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS failed_jobs_connection_queue_failed_at_index
    ON failed_jobs(connection, queue, failed_at);

CREATE TABLE IF NOT EXISTS personal_access_tokens (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tokenable_type VARCHAR(255) NOT NULL,
    tokenable_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    token VARCHAR(64) NOT NULL UNIQUE,
    abilities TEXT,
    last_used_at DATETIME,
    expires_at DATETIME,
    created_at DATETIME,
    updated_at DATETIME
);
CREATE INDEX IF NOT EXISTS personal_access_tokens_tokenable_type_tokenable_id_index
    ON personal_access_tokens(tokenable_type, tokenable_id);
CREATE INDEX IF NOT EXISTS personal_access_tokens_expires_at_index
    ON personal_access_tokens(expires_at);

CREATE TABLE IF NOT EXISTS provinces (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(255) NOT NULL UNIQUE,
    island VARCHAR(255),
    created_at DATETIME,
    updated_at DATETIME
);

CREATE TABLE IF NOT EXISTS dances (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    province_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    level VARCHAR(255) NOT NULL,
    total_duration VARCHAR(255) NOT NULL,
    bpm INTEGER NOT NULL DEFAULT 100,
    thumbnail_url VARCHAR(255) NOT NULL,
    video_url VARCHAR(255),
    pose_json_url VARCHAR(255),
    credit_author VARCHAR(255),
    credit_license VARCHAR(100),
    credit_license_url VARCHAR(500),
    credit_source_url VARCHAR(500),
    created_at DATETIME,
    updated_at DATETIME,
    FOREIGN KEY (province_id) REFERENCES provinces(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS dances_province_id_index ON dances(province_id);

CREATE TABLE IF NOT EXISTS dance_steps (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    dance_id INTEGER NOT NULL,
    step_number INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    duration VARCHAR(255) NOT NULL,
    focus_note TEXT NOT NULL,
    start_second INTEGER,
    end_second INTEGER,
    created_at DATETIME,
    updated_at DATETIME,
    FOREIGN KEY (dance_id) REFERENCES dances(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS dance_steps_dance_id_index ON dance_steps(dance_id);

CREATE TABLE IF NOT EXISTS user_dance_progress (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    dance_id INTEGER NOT NULL,
    dance_step_id INTEGER NOT NULL,
    is_completed INTEGER NOT NULL DEFAULT 0,
    completed_at DATETIME,
    created_at DATETIME,
    updated_at DATETIME,
    UNIQUE(user_id, dance_step_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (dance_id) REFERENCES dances(id) ON DELETE CASCADE,
    FOREIGN KEY (dance_step_id) REFERENCES dance_steps(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS user_dance_progress_user_id_index ON user_dance_progress(user_id);
CREATE INDEX IF NOT EXISTS user_dance_progress_dance_id_index ON user_dance_progress(dance_id);
CREATE INDEX IF NOT EXISTS user_dance_progress_dance_step_id_index ON user_dance_progress(dance_step_id);

CREATE TABLE IF NOT EXISTS archives (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    province_id INTEGER NOT NULL,
    category VARCHAR(255) NOT NULL,
    title VARCHAR(255) NOT NULL,
    subtitle TEXT NOT NULL,
    read_time VARCHAR(255) NOT NULL,
    instrument_name VARCHAR(255) NOT NULL,
    instrument_duration VARCHAR(255) NOT NULL,
    audio_url VARCHAR(255),
    quote TEXT NOT NULL,
    paragraphs TEXT NOT NULL,
    image_url VARCHAR(255) NOT NULL,
    credit_author VARCHAR(255),
    credit_license VARCHAR(100),
    credit_license_url VARCHAR(500),
    credit_source_url VARCHAR(500),
    created_at DATETIME,
    updated_at DATETIME,
    FOREIGN KEY (province_id) REFERENCES provinces(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS archives_province_id_index ON archives(province_id);

CREATE TABLE IF NOT EXISTS user_bookmarks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    archive_id INTEGER NOT NULL,
    created_at DATETIME,
    updated_at DATETIME,
    UNIQUE(user_id, archive_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (archive_id) REFERENCES archives(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS user_bookmarks_user_id_index ON user_bookmarks(user_id);
CREATE INDEX IF NOT EXISTS user_bookmarks_archive_id_index ON user_bookmarks(archive_id);
