-- ============================================
-- Core catalog: artists, albums, tracks
-- ============================================

CREATE TABLE artists (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT NOT NULL,
    sort_name   TEXT,              -- for alphabetical sorting ("Beatles, The")
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE albums (
    id              BIGSERIAL PRIMARY KEY,
    title           TEXT NOT NULL,
    artist_id       BIGINT REFERENCES artists(id) ON DELETE SET NULL,
    year            SMALLINT,
    cover_art_path  TEXT,          -- local path / iCloud id / NAS path / URL
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_albums_artist ON albums(artist_id);

CREATE TABLE genres (
    id      SERIAL PRIMARY KEY,
    name    TEXT NOT NULL UNIQUE
);

CREATE TABLE tracks (
    id              BIGSERIAL PRIMARY KEY,
    title           TEXT NOT NULL,
    album_id        BIGINT REFERENCES albums(id) ON DELETE SET NULL,
    artist_id       BIGINT REFERENCES artists(id) ON DELETE SET NULL,
    genre_id        INT REFERENCES genres(id) ON DELETE SET NULL,
    track_number    SMALLINT,
    duration_ms     INTEGER NOT NULL,

    -- storage abstraction: today = device/iCloud, tomorrow = NAS
    storage_type    TEXT NOT NULL CHECK (storage_type IN ('local', 'icloud', 'nas', 'url')),
    storage_path    TEXT NOT NULL,     -- file path, iCloud identifier, or NAS URI
    file_format     TEXT,              -- mp3, flac, aac, etc.
    file_size_bytes BIGINT,

    added_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_tracks_album  ON tracks(album_id);
CREATE INDEX idx_tracks_artist ON tracks(artist_id);

-- ============================================
-- Users (single row today, ready for more)
-- ============================================

CREATE TABLE users (
    id              BIGSERIAL PRIMARY KEY,
    username        TEXT NOT NULL UNIQUE,
    email           TEXT NOT NULL UNIQUE,
    password_hash   TEXT NOT NULL,      -- store a bcrypt/argon2 hash, never the raw password
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- who "owns" / has added which tracks to their library
CREATE TABLE user_library (
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    track_id    BIGINT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
    added_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, track_id)
);

-- ============================================
-- Playlists
-- ============================================

CREATE TABLE playlists (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name        TEXT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE playlist_tracks (
    playlist_id BIGINT NOT NULL REFERENCES playlists(id) ON DELETE CASCADE,
    track_id    BIGINT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
    position    INTEGER NOT NULL,   -- ordering within the playlist
    added_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (playlist_id, track_id)
);

CREATE INDEX idx_playlist_tracks_position ON playlist_tracks(playlist_id, position);

-- ============================================
-- Play history (powers "recently played", stats, etc.)
-- ============================================

CREATE TABLE play_history (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    track_id    BIGINT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
    played_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_play_history_user_time ON play_history(user_id, played_at DESC);