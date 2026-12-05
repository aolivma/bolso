import Foundation
import AppKit
import BolsoCore

// Autoteste executável: o ambiente de Command Line Tools não inclui XCTest.
// Rode com: swift run BolsoSelfTest

private var checks = 0
private var failures = 0

private struct TestFailure: Error {
    let message: String
}

private func check(_ condition: Bool, _ message: String, line: UInt = #line) {
    checks += 1
    if !condition {
        failures += 1
        print("  ❌ \(message) (linha \(line))")
    }
}

private func checkEqual<T: Equatable>(_ actual: T, _ expected: T, _ message: String, line: UInt = #line) {
    checks += 1
    if actual != expected {
        failures += 1
        print("  ❌ \(message): esperado \(expected), obtido \(actual) (linha \(line))")
    }
}

private func unwrap<T>(_ value: T?, _ message: String, line: UInt = #line) throws -> T {
    guard let value else {
        throw TestFailure(message: "\(message) (linha \(line))")
    }
    return value
}

private final class TestContext {
    let directory: URL
    let store: ClipStore

    init() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("BolsoSelfTest-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        store = try ClipStore(
            databaseURL: directory.appendingPathComponent("test.sqlite"),
            imagesDirectory: directory.appendingPathComponent("Images", isDirectory: true),
            historyLimit: 500
        )
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    func makeTestImage() throws -> ProcessedImage {
        let bitmap = try unwrap(
            NSBitmapImageRep(
                bitmapDataPlanes: nil,
                pixelsWide: 4,
                pixelsHigh: 4,
                bitsPerSample: 8,
                samplesPerPixel: 4,
                hasAlpha: true,
                isPlanar: false,
                colorSpaceName: .deviceRGB,
                bytesPerRow: 0,
                bitsPerPixel: 0
            ),
            "criar bitmap de teste"
        )
        let png = try unwrap(bitmap.representation(using: .png, properties: [:]), "gerar PNG de teste")
        return try unwrap(ImageProcessor.process(png), "processar PNG de teste")
    }
}

@main
struct BolsoSelfTest {
    static func main() {
        let tests: [(String, (TestContext) throws -> Void)] = [
            ("captura de texto", testCaptureText),
            ("texto vazio é ignorado", testEmptyTextIsIgnored),
            ("duplicata atualiza recência sem duplicar", testDuplicateBumpsRecency),
            ("duplicata preserva favorito e etiquetas", testDuplicatePreservesMetadata),
            ("busca ignora caixa e acentos", testSearchIgnoresCaseAndAccents),
            ("busca encontra etiquetas", testSearchFindsTags),
            ("busca trata curingas como texto literal", testSearchTreatsWildcardsLiterally),
            ("filtros por tipo", testFilterByKind),
            ("filtro de favoritos", testFavoritesFilter),
            ("etiquetas deduplicadas por acento e caixa", testTagsAreDeduplicated),
            ("etiquetas órfãs são removidas", testOrphanTagsAreRemoved),
            ("captura e deduplicação de imagem", testImageCaptureAndDeduplication),
            ("exclusão remove arquivo de imagem", testDeleteRemovesImageFile),
            ("limite mínimo de 500", testHistoryLimitMinimum),
            ("poda preserva favoritos e limite", testPruningKeepsFavorites),
            ("limpar histórico preserva favoritos", testClearHistoryKeepsFavorites),
            ("conteúdo integral de texto", testTextContentRoundTrip)
        ]

        print("Bolso — autoteste\n")

        for (name, test) in tests {
            do {
                let context = try TestContext()
                try test(context)
                print("✓ \(name)")
            } catch {
                failures += 1
                print("❌ \(name): \(error)")
            }
        }

        print("\n\(checks) verificações, \(failures) falha(s)")
        exit(failures == 0 ? 0 : 1)
    }

    // MARK: - Testes

    private static func testCaptureText(_ context: TestContext) throws {
        let store = context.store
        let item = try unwrap(store.captureText("Olá, mundo"), "capturar texto")
        checkEqual(item.kind, .text, "tipo do item")
        checkEqual(item.preview, "Olá, mundo", "prévia")
        checkEqual(try store.count(), 1, "quantidade de itens")
    }

    private static func testEmptyTextIsIgnored(_ context: TestContext) throws {
        let store = context.store
        check(try store.captureText("   \n\t  ") == nil, "texto vazio deve ser ignorado")
        checkEqual(try store.count(), 0, "quantidade de itens")
    }

    private static func testDuplicateBumpsRecency(_ context: TestContext) throws {
        let store = context.store
        let first = try unwrap(store.captureText("duplicado"), "primeira captura")
        let firstDate = first.updatedAt

        Thread.sleep(forTimeInterval: 0.02)
        let second = try unwrap(store.captureText("duplicado"), "segunda captura")

        checkEqual(first.id, second.id, "id deve ser o mesmo")
        check(second.updatedAt > firstDate, "updated_at deve avançar")
        checkEqual(try store.count(), 1, "não deve duplicar")
    }

    private static func testDuplicatePreservesMetadata(_ context: TestContext) throws {
        let store = context.store
        let item = try unwrap(store.captureText("importante"), "capturar texto")
        try store.setFavorite(true, for: item.id)
        try store.setTags(["trabalho", "urgente"], for: item.id)

        _ = try store.captureText("importante")

        let fetched = try unwrap(
            store.summaries(filter: .all, query: "", favoritesOnly: false).first,
            "buscar item"
        )
        check(fetched.isFavorite, "favorito deve ser preservado")
        checkEqual(Set(fetched.tags), Set(["trabalho", "urgente"]), "etiquetas devem ser preservadas")
    }

    private static func testSearchIgnoresCaseAndAccents(_ context: TestContext) throws {
        let store = context.store
        _ = try store.captureText("Café com Pão")
        _ = try store.captureText("Outro texto qualquer")

        let results = try store.summaries(filter: .all, query: "cafe pao", favoritesOnly: false)
        checkEqual(results.count, 1, "resultado da busca")
        checkEqual(results.first?.preview, "Café com Pão", "prévia encontrada")
    }

    private static func testSearchFindsTags(_ context: TestContext) throws {
        let store = context.store
        let item = try unwrap(store.captureText("conteúdo"), "capturar texto")
        try store.setTags(["Viagem"], for: item.id)

        let results = try store.summaries(filter: .all, query: "viagem", favoritesOnly: false)
        checkEqual(results.count, 1, "busca por etiqueta")
    }

    private static func testSearchTreatsWildcardsLiterally(_ context: TestContext) throws {
        let store = context.store
        _ = try store.captureText("100% pronto")
        _ = try store.captureText("sub_linha")
        _ = try store.captureText("texto comum")

        checkEqual(try store.summaries(filter: .all, query: "100%").count, 1, "percentual literal")
        checkEqual(try store.summaries(filter: .all, query: "sub_linha").count, 1, "underscore literal")
    }

    private static func testFilterByKind(_ context: TestContext) throws {
        let store = context.store
        _ = try store.captureText("um texto")
        _ = try store.captureImage(try context.makeTestImage())

        checkEqual(try store.summaries(filter: .texts, query: "").count, 1, "filtro de textos")
        checkEqual(try store.summaries(filter: .images, query: "").count, 1, "filtro de imagens")
        checkEqual(try store.summaries(filter: .all, query: "").count, 2, "filtro tudo")
    }

    private static func testFavoritesFilter(_ context: TestContext) throws {
        let store = context.store
        let first = try unwrap(store.captureText("favorito"), "capturar texto")
        _ = try store.captureText("comum")
        try store.setFavorite(true, for: first.id)

        let results = try store.summaries(filter: .all, query: "", favoritesOnly: true)
        checkEqual(results.count, 1, "quantidade de favoritos")
        checkEqual(results.first?.id, first.id, "id do favorito")
    }

    private static func testTagsAreDeduplicated(_ context: TestContext) throws {
        let store = context.store
        let item = try unwrap(store.captureText("etiquetas"), "capturar texto")
        try store.setTags(["café"], for: item.id)
        try store.setTags(["cafe"], for: item.id)

        let tags = try store.tags(for: item.id)
        checkEqual(tags.count, 1, "quantidade de etiquetas")
        checkEqual(
            tags.first?.folding(options: .diacriticInsensitive, locale: nil),
            "cafe",
            "etiqueta normalizada"
        )
    }

    private static func testOrphanTagsAreRemoved(_ context: TestContext) throws {
        let store = context.store
        let item = try unwrap(store.captureText("etiquetas"), "capturar texto")
        try store.setTags(["a", "b"], for: item.id)
        checkEqual(Set(try store.allTags()), Set(["a", "b"]), "etiquetas iniciais")

        try store.setTags(["a"], for: item.id)
        checkEqual(try store.allTags(), ["a"], "etiqueta órfã removida")
    }

    private static func testImageCaptureAndDeduplication(_ context: TestContext) throws {
        let store = context.store
        let processed = try context.makeTestImage()
        let first = try unwrap(store.captureImage(processed), "capturar imagem")
        let second = try unwrap(store.captureImage(processed), "recapturar imagem")

        checkEqual(first.id, second.id, "id da imagem")
        checkEqual(try store.count(), 1, "não deve duplicar imagem")
        check(first.thumbnail != nil, "miniatura gerada")
        checkEqual(first.imageWidth, 4, "largura")
        checkEqual(first.imageHeight, 4, "altura")
    }

    private static func testDeleteRemovesImageFile(_ context: TestContext) throws {
        let store = context.store
        let item = try unwrap(store.captureImage(try context.makeTestImage()), "capturar imagem")
        let fileName = try unwrap(item.imageFileName, "nome do arquivo")
        let url = store.imagesDirectory.appendingPathComponent(fileName)

        check(FileManager.default.fileExists(atPath: url.path), "arquivo deve existir")
        try store.delete(id: item.id)
        check(!FileManager.default.fileExists(atPath: url.path), "arquivo deve ser removido")
        checkEqual(try store.count(), 0, "histórico vazio")
    }

    private static func testHistoryLimitMinimum(_ context: TestContext) throws {
        try context.store.setHistoryLimit(10)
        checkEqual(context.store.historyLimit, 500, "limite mínimo")
    }

    private static func testPruningKeepsFavorites(_ context: TestContext) throws {
        let store = context.store
        let favorite = try unwrap(store.captureText("favorito"), "capturar favorito")
        try store.setFavorite(true, for: favorite.id)

        for index in 0..<520 {
            _ = try store.captureText("item \(index)")
        }

        let all = try store.summaries(filter: .all, query: "", limit: 2_000)
        let nonFavorites = all.filter { !$0.isFavorite }
        check(nonFavorites.count <= 500, "não favoritos devem respeitar o limite")
        check(all.contains { $0.id == favorite.id }, "favorito deve sobreviver à poda")
    }

    private static func testClearHistoryKeepsFavorites(_ context: TestContext) throws {
        let store = context.store
        let favorite = try unwrap(store.captureText("favorito"), "capturar favorito")
        try store.setFavorite(true, for: favorite.id)
        _ = try store.captureText("comum")

        try store.clearHistory(keepingFavorites: true)

        let all = try store.summaries(filter: .all, query: "")
        checkEqual(all.count, 1, "somente favoritos restantes")
        checkEqual(all.first?.id, favorite.id, "favorito preservado")
    }

    private static func testTextContentRoundTrip(_ context: TestContext) throws {
        let store = context.store
        let text = "linha 1\nlinha 2\nlinha 3"
        let item = try unwrap(store.captureText(text), "capturar texto")

        guard case .text(let stored) = try store.content(for: item.id) else {
            throw TestFailure(message: "esperava conteúdo de texto")
        }
        checkEqual(stored, text, "conteúdo integral")
    }
}
