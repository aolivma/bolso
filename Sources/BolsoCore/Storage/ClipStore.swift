import Foundation
import CryptoKit

public extension Notification.Name {
    static let clipStoreDidChange = Notification.Name("com.bolso.clipStoreDidChange")
}

public final class ClipStore {
    private let database: SQLiteDatabase
    public let imagesDirectory: URL
    public private(set) var historyLimit: Int

    private static let tagSeparator = "\u{1F}"

    public init(databaseURL: URL, imagesDirectory: URL, historyLimit: Int = 500) throws {
        try FileManager.default.createDirectory(
            at: databaseURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try FileManager.default.createDirectory(at: imagesDirectory, withIntermediateDirectories: true)
        self.imagesDirectory = imagesDirectory
        self.historyLimit = max(500, historyLimit)
        self.database = try SQLiteDatabase(path: databaseURL.path)
        try migrate()
        try pruneIfNeeded()
        try? cleanupOrphanImages()
    }

    // MARK: - Schema

    private func migrate() throws {
        try database.execute(SQLQueries.Schema.migrate)
    }

    // MARK: - Captura

    @discardableResult
    public func captureText(_ text: String, sourceApp: String? = nil) throws -> ClipItemSummary? {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        guard text.utf8.count <= 5_000_000 else { return nil }

        let hash = Self.sha256(Data(text.utf8))
        return try upsert(
            hash: hash,
            kind: .text,
            text: text,
            preview: TextNormalizer.preview(text),
            searchText: TextNormalizer.normalize(text),
            imageFileName: nil,
            thumbnail: nil,
            width: 0,
            height: 0,
            byteSize: text.utf8.count,
            sourceApp: sourceApp,
            imageData: nil
        )
    }

    @discardableResult
    public func captureImage(_ processed: ProcessedImage, sourceApp: String? = nil) throws -> ClipItemSummary? {
        let hash = Self.sha256(processed.pngData)
        let fileName = "\(hash).png"
        return try upsert(
            hash: hash,
            kind: .image,
            text: nil,
            preview: CoreStrings.Clip.imagePreview(width: processed.width, height: processed.height),
            searchText: CoreStrings.Clip.imageSearchKeyword,
            imageFileName: fileName,
            thumbnail: processed.thumbnail,
            width: processed.width,
            height: processed.height,
            byteSize: processed.pngData.count,
            sourceApp: sourceApp,
            imageData: processed.pngData
        )
    }

    private func upsert(
        hash: String,
        kind: ItemKind,
        text: String?,
        preview: String,
        searchText: String,
        imageFileName: String?,
        thumbnail: Data?,
        width: Int,
        height: Int,
        byteSize: Int,
        sourceApp: String?,
        imageData: Data?
    ) throws -> ClipItemSummary? {
        let now = Date().timeIntervalSince1970

        if let existingID = try findItemID(hash: hash) {
            let statement = try database.prepare(SQLQueries.Items.updateRecency)
            statement.bind(1, now)
            statement.bind(2, sourceApp)
            statement.bind(3, existingID)
            try statement.step()

            if let imageData, let imageFileName {
                let url = imagesDirectory.appendingPathComponent(imageFileName)
                if !FileManager.default.fileExists(atPath: url.path) {
                    try imageData.write(to: url, options: .atomic)
                }
            }

            notifyChange()
            return try summary(id: existingID)
        }

        var insertedID: Int64 = 0
        try database.transaction {
            if let imageData, let imageFileName {
                let url = imagesDirectory.appendingPathComponent(imageFileName)
                try imageData.write(to: url, options: .atomic)
            }

            let statement = try database.prepare(SQLQueries.Items.insert)
            statement.bind(1, hash)
            statement.bind(2, kind.rawValue)
            statement.bind(3, text)
            statement.bind(4, preview)
            statement.bind(5, searchText)
            statement.bind(6, imageFileName)
            statement.bind(7, thumbnail)
            statement.bind(8, width)
            statement.bind(9, height)
            statement.bind(10, byteSize)
            statement.bind(11, sourceApp)
            statement.bind(12, now)
            statement.bind(13, now)
            try statement.step()
            insertedID = database.lastInsertRowID

            try pruneIfNeeded()
        }

        notifyChange()
        return try summary(id: insertedID)
    }

    public func touch(id: Int64) throws {
        let statement = try database.prepare(SQLQueries.Items.touch)
        statement.bind(1, Date().timeIntervalSince1970)
        statement.bind(2, id)
        try statement.step()
        notifyChange()
    }

    // MARK: - Consultas

    public func summaries(
        filter: ItemFilter = .all,
        query: String = "",
        favoritesOnly: Bool = false,
        limit: Int = 2_000
    ) throws -> [ClipItemSummary] {
        let normalized = TextNormalizer.normalize(query).trimmingCharacters(in: .whitespacesAndNewlines)
        let terms = normalized.split(whereSeparator: { $0.isWhitespace }).map(String.init)

        let sql = SQLQueries.Items.summaries(
            filter: filter,
            favoritesOnly: favoritesOnly,
            termCount: terms.count
        )
        let statement = try database.prepare(sql)

        var index: Int32 = 1
        for term in terms {
            let pattern = "%\(TextNormalizer.escapeLike(term))%"
            statement.bind(index, pattern)
            index += 1
            statement.bind(index, pattern)
            index += 1
        }
        statement.bind(index, Int64(max(1, limit)))

        var items: [ClipItemSummary] = []
        while try statement.step() {
            items.append(makeSummary(from: statement))
        }
        return items
    }

    public func content(for id: Int64) throws -> ClipContent? {
        let statement = try database.prepare(SQLQueries.Items.contentByID)
        statement.bind(1, id)
        guard try statement.step() else { return nil }

        let kind = ItemKind(rawValue: statement.columnText(0) ?? "") ?? .text
        if kind == .text, let text = statement.columnText(1) {
            return .text(text)
        }
        if let fileName = statement.columnText(2) {
            return .image(fileName: fileName)
        }
        return nil
    }

    public func count() throws -> Int {
        let statement = try database.prepare(SQLQueries.Items.count)
        guard try statement.step() else { return 0 }
        return statement.columnInt(0)
    }

    // MARK: - Ações

    public func setFavorite(_ favorite: Bool, for id: Int64) throws {
        let statement = try database.prepare(SQLQueries.Items.setFavorite)
        statement.bind(1, Int64(favorite ? 1 : 0))
        statement.bind(2, id)
        try statement.step()
        notifyChange()
    }

    public func delete(id: Int64) throws {
        var imageFile: String?
        let select = try database.prepare(SQLQueries.Items.imageFileByID)
        select.bind(1, id)
        if try select.step() {
            imageFile = select.columnText(0)
        }

        let statement = try database.prepare(SQLQueries.Items.deleteByID)
        statement.bind(1, id)
        try statement.step()

        if let imageFile {
            try? FileManager.default.removeItem(at: imagesDirectory.appendingPathComponent(imageFile))
        }
        try deleteOrphanTags()
        notifyChange()
    }

    public func clearHistory(keepingFavorites: Bool = true) throws {
        let select = try database.prepare(SQLQueries.Items.imageFilesForCleanup(keepingFavorites: keepingFavorites))
        var files: [String] = []
        while try select.step() {
            if let file = select.columnText(0) {
                files.append(file)
            }
        }

        try database.execute(SQLQueries.Items.deleteHistory(keepingFavorites: keepingFavorites))
        for file in files {
            try? FileManager.default.removeItem(at: imagesDirectory.appendingPathComponent(file))
        }
        try deleteOrphanTags()
        notifyChange()
    }

    public func setHistoryLimit(_ limit: Int) throws {
        let clamped = max(500, limit)
        historyLimit = clamped
        try database.transaction {
            try pruneIfNeeded()
        }
        notifyChange()
    }

    // MARK: - Etiquetas

    public func tags(for id: Int64) throws -> [String] {
        let statement = try database.prepare(SQLQueries.Tags.forItem)
        statement.bind(1, id)
        var tags: [String] = []
        while try statement.step() {
            if let name = statement.columnText(0) {
                tags.append(name)
            }
        }
        return tags
    }

    public func allTags() throws -> [String] {
        let statement = try database.prepare(SQLQueries.Tags.all)
        var tags: [String] = []
        while try statement.step() {
            if let name = statement.columnText(0) {
                tags.append(name)
            }
        }
        return tags
    }

    public func setTags(_ names: [String], for id: Int64) throws {
        try database.transaction {
            let delete = try database.prepare(SQLQueries.Tags.deleteForItem)
            delete.bind(1, id)
            try delete.step()

            let cleaned = Set(
                names
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                    .map { String($0.prefix(40)) }
            )

            for name in cleaned {
                let tagID = try upsertTag(name)
                let insert = try database.prepare(SQLQueries.Tags.insertItemTag)
                insert.bind(1, id)
                insert.bind(2, tagID)
                try insert.step()
            }

            try deleteOrphanTags()
        }
        notifyChange()
    }

    public func addTag(_ name: String, to id: Int64) throws {
        let trimmed = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !trimmed.isEmpty else { return }
        let tagID = try upsertTag(trimmed)
        let insert = try database.prepare(SQLQueries.Tags.insertItemTag)
        insert.bind(1, id)
        insert.bind(2, tagID)
        try insert.step()
        notifyChange()
    }

    public func removeTag(_ name: String, from id: Int64) throws {
        let statement = try database.prepare(SQLQueries.Tags.deleteItemTagByName)
        statement.bind(1, id)
        statement.bind(2, TextNormalizer.normalize(name))
        try statement.step()
        try deleteOrphanTags()
        notifyChange()
    }

    private func upsertTag(_ name: String) throws -> Int64 {
        let normalized = TextNormalizer.normalize(name)
        let insert = try database.prepare(SQLQueries.Tags.upsert)
        insert.bind(1, name)
        insert.bind(2, normalized)
        try insert.step()

        let select = try database.prepare(SQLQueries.Tags.idBySearchName)
        select.bind(1, normalized)
        guard try select.step() else {
            throw SQLiteError.step(CoreStrings.Errors.tagNotFoundAfterInsert)
        }
        return select.columnInt64(0)
    }

    private func deleteOrphanTags() throws {
        try database.execute(SQLQueries.Tags.deleteOrphans)
    }

    // MARK: - Poda e arquivos

    private func pruneIfNeeded() throws {
        let countStatement = try database.prepare(SQLQueries.Items.count)
        guard try countStatement.step() else { return }
        guard countStatement.columnInt64(0) > Int64(historyLimit) else { return }

        let select = try database.prepare(SQLQueries.Items.prunable)
        select.bind(1, Int64(historyLimit))

        var victims: [(id: Int64, file: String?)] = []
        while try select.step() {
            victims.append((select.columnInt64(0), select.columnText(1)))
        }
        guard !victims.isEmpty else { return }

        let delete = try database.prepare(SQLQueries.Items.deleteByID)
        for victim in victims {
            delete.reset()
            delete.bind(1, victim.id)
            try delete.step()
            if let file = victim.file {
                try? FileManager.default.removeItem(at: imagesDirectory.appendingPathComponent(file))
            }
        }
        try deleteOrphanTags()
    }

    public func cleanupOrphanImages() throws {
        let statement = try database.prepare(SQLQueries.Items.allImageFiles)
        var referenced = Set<String>()
        while try statement.step() {
            if let file = statement.columnText(0) {
                referenced.insert(file)
            }
        }

        let files = try FileManager.default.contentsOfDirectory(
            at: imagesDirectory,
            includingPropertiesForKeys: nil
        )
        for file in files where file.pathExtension.lowercased() == "png" {
            if !referenced.contains(file.lastPathComponent) {
                try? FileManager.default.removeItem(at: file)
            }
        }
    }

    // MARK: - Helpers

    public func imageURL(for fileName: String) -> URL {
        imagesDirectory.appendingPathComponent(fileName)
    }

    public static func sha256(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    private func findItemID(hash: String) throws -> Int64? {
        let statement = try database.prepare(SQLQueries.Items.idByHash)
        statement.bind(1, hash)
        guard try statement.step() else { return nil }
        return statement.columnInt64(0)
    }

    private func summary(id: Int64) throws -> ClipItemSummary? {
        let statement = try database.prepare(SQLQueries.Items.summaryByID)
        statement.bind(1, id)
        guard try statement.step() else { return nil }
        return makeSummary(from: statement)
    }

    private func makeSummary(from statement: SQLiteStatement) -> ClipItemSummary {
        let kind = ItemKind(rawValue: statement.columnText(1) ?? "text") ?? .text
        let rawTags = statement.columnText(12) ?? ""
        let tags = rawTags.isEmpty
            ? []
            : rawTags
                .components(separatedBy: Self.tagSeparator)
                .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }

        return ClipItemSummary(
            id: statement.columnInt64(0),
            kind: kind,
            preview: statement.columnText(2) ?? "",
            imageFileName: statement.columnText(3),
            thumbnail: statement.columnData(4),
            imageWidth: statement.columnInt(5),
            imageHeight: statement.columnInt(6),
            byteSize: statement.columnInt(7),
            isFavorite: statement.columnInt64(8) != 0,
            sourceApp: statement.columnText(9),
            createdAt: Date(timeIntervalSince1970: statement.columnDouble(10)),
            updatedAt: Date(timeIntervalSince1970: statement.columnDouble(11)),
            tags: tags
        )
    }

    private func notifyChange() {
        let post = {
            NotificationCenter.default.post(name: .clipStoreDidChange, object: self)
        }
        if Thread.isMainThread {
            post()
        } else {
            DispatchQueue.main.async(execute: post)
        }
    }
}
