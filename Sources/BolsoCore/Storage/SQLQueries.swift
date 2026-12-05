import Foundation

/// Centraliza todos os comandos SQL utilizados pelo armazenamento.
enum SQLQueries {
    enum Database {
        static let enableWAL = "PRAGMA journal_mode = WAL;"
        static let synchronousNormal = "PRAGMA synchronous = NORMAL;"
        static let foreignKeysOn = "PRAGMA foreign_keys = ON;"
        static let beginTransaction = "BEGIN IMMEDIATE;"
        static let commit = "COMMIT;"
        static let rollback = "ROLLBACK;"
    }

    enum Schema {
        static let migrate = """
        CREATE TABLE IF NOT EXISTS items (
            id            INTEGER PRIMARY KEY AUTOINCREMENT,
            hash          TEXT NOT NULL UNIQUE,
            kind          TEXT NOT NULL CHECK (kind IN ('text','image')),
            text          TEXT,
            preview       TEXT,
            search_text   TEXT,
            image_file    TEXT,
            thumb         BLOB,
            image_width   INTEGER,
            image_height  INTEGER,
            byte_size     INTEGER NOT NULL DEFAULT 0,
            favorite      INTEGER NOT NULL DEFAULT 0,
            source_app    TEXT,
            created_at    REAL NOT NULL,
            updated_at    REAL NOT NULL
        );

        CREATE INDEX IF NOT EXISTS idx_items_updated ON items(updated_at DESC);
        CREATE INDEX IF NOT EXISTS idx_items_kind    ON items(kind);
        CREATE INDEX IF NOT EXISTS idx_items_fav     ON items(favorite);

        CREATE TABLE IF NOT EXISTS tags (
            id          INTEGER PRIMARY KEY AUTOINCREMENT,
            name        TEXT NOT NULL UNIQUE COLLATE NOCASE,
            search_name TEXT NOT NULL UNIQUE
        );

        CREATE TABLE IF NOT EXISTS item_tags (
            item_id INTEGER NOT NULL REFERENCES items(id) ON DELETE CASCADE,
            tag_id  INTEGER NOT NULL REFERENCES tags(id)  ON DELETE CASCADE,
            PRIMARY KEY (item_id, tag_id)
        );

        CREATE TABLE IF NOT EXISTS meta (
            key   TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );

        PRAGMA user_version = 1;
        """
    }

    enum Items {
        private static let summarySelect = """
        SELECT i.id, i.kind, i.preview, i.image_file, i.thumb, i.image_width, i.image_height,
               i.byte_size, i.favorite, i.source_app, i.created_at, i.updated_at,
               (SELECT GROUP_CONCAT(t.name, char(31))
                  FROM item_tags it
                  JOIN tags t ON t.id = it.tag_id
                 WHERE it.item_id = i.id)
          FROM items i
        """

        private static let searchCondition = """
        (i.search_text LIKE ? ESCAPE '\\' OR EXISTS (
            SELECT 1 FROM item_tags it
            JOIN tags t ON t.id = it.tag_id
            WHERE it.item_id = i.id AND t.search_name LIKE ? ESCAPE '\\'
        ))
        """

        static let summaryByID = "\(summarySelect) WHERE i.id = ? LIMIT 1;"

        static let insert = """
        INSERT INTO items
            (hash, kind, text, preview, search_text, image_file, thumb,
             image_width, image_height, byte_size, favorite, source_app, created_at, updated_at)
        VALUES
            (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?);
        """

        static let updateRecency = """
        UPDATE items SET updated_at = ?, source_app = COALESCE(?, source_app) WHERE id = ?;
        """

        static let touch = "UPDATE items SET updated_at = ? WHERE id = ?;"
        static let contentByID = "SELECT kind, text, image_file FROM items WHERE id = ? LIMIT 1;"
        static let count = "SELECT COUNT(*) FROM items;"
        static let setFavorite = "UPDATE items SET favorite = ? WHERE id = ?;"
        static let imageFileByID = "SELECT image_file FROM items WHERE id = ? LIMIT 1;"
        static let deleteByID = "DELETE FROM items WHERE id = ?;"
        static let idByHash = "SELECT id FROM items WHERE hash = ? LIMIT 1;"
        static let allImageFiles = "SELECT image_file FROM items WHERE image_file IS NOT NULL;"

        static let prunable = """
        SELECT id, image_file
          FROM items
         WHERE favorite = 0
           AND id NOT IN (
               SELECT id FROM items ORDER BY updated_at DESC, id DESC LIMIT ?
           );
        """

        static func summaries(filter: ItemFilter, favoritesOnly: Bool, termCount: Int) -> String {
            var conditions: [String] = []

            if favoritesOnly {
                conditions.append("i.favorite = 1")
            }
            if let kind = filter.kind {
                conditions.append("i.kind = '\(kind.rawValue)'")
            }
            conditions.append(contentsOf: Array(repeating: searchCondition, count: termCount))

            let whereClause = conditions.isEmpty ? "" : "WHERE " + conditions.joined(separator: " AND ")
            return "\(summarySelect) \(whereClause) ORDER BY i.updated_at DESC, i.id DESC LIMIT ?;"
        }

        static func imageFilesForCleanup(keepingFavorites: Bool) -> String {
            if keepingFavorites {
                return "SELECT image_file FROM items WHERE favorite = 0 AND image_file IS NOT NULL;"
            }
            return allImageFiles
        }

        static func deleteHistory(keepingFavorites: Bool) -> String {
            keepingFavorites ? "DELETE FROM items WHERE favorite = 0;" : "DELETE FROM items;"
        }
    }

    enum Tags {
        static let forItem = """
        SELECT t.name
          FROM item_tags it
          JOIN tags t ON t.id = it.tag_id
         WHERE it.item_id = ?
         ORDER BY t.name COLLATE NOCASE;
        """

        static let all = "SELECT name FROM tags ORDER BY name COLLATE NOCASE;"
        static let deleteForItem = "DELETE FROM item_tags WHERE item_id = ?;"
        static let insertItemTag = "INSERT OR IGNORE INTO item_tags (item_id, tag_id) VALUES (?, ?);"
        static let deleteItemTagByName = """
        DELETE FROM item_tags
         WHERE item_id = ?
           AND tag_id IN (SELECT id FROM tags WHERE search_name = ?);
        """

        static let upsert = "INSERT OR IGNORE INTO tags (name, search_name) VALUES (?, ?);"
        static let idBySearchName = "SELECT id FROM tags WHERE search_name = ? LIMIT 1;"
        static let deleteOrphans = "DELETE FROM tags WHERE id NOT IN (SELECT tag_id FROM item_tags);"
    }
}
