import Foundation
import Translation
import Observation

@MainActor @Observable
final class RecipeTranslator {
    static let shared = RecipeTranslator()
    private var cache = UserDefaults.standard.dictionary(forKey: "recipeTranslations") as? [String: String] ?? [:]
    @ObservationIgnored private var quotaReached = false

    func display(_ original: String) -> String {
        cache[original] ?? original
    }

    func searchTerm(_ query: String, ingredient: Bool) async -> String {
        guard query.range(of: "[А-Яа-яІіЇїЄєҐґ]", options: .regularExpression) != nil else { return query }
        if ingredient, let name = RecipeVocabulary.lookup(query) { return name }
        if let entry = cache.first(where: { $0.value.caseInsensitiveCompare(query) == .orderedSame }) {
            return entry.key
        }
        return await translate(query, toEnglish: true) ?? query
    }

    func prepare(_ text: String) async {
        guard cache[text] == nil, !text.isEmpty, !Task.isCancelled else { return }
        var parts: [String] = []
        var chunk = ""
        for word in text.split(separator: " ") {
            if chunk.utf8.count + word.utf8.count + 1 > 500 {
                guard !chunk.isEmpty else { return }
                parts.append(chunk)
                chunk = ""
            }
            if !chunk.isEmpty { chunk += " " }
            chunk += word
        }
        if !chunk.isEmpty { parts.append(chunk) }
        var translated: [String] = []
        for part in parts {
            guard !Task.isCancelled, let result = await translate(part, toEnglish: false) else { return }
            translated.append(result)
        }
        guard !translated.isEmpty else { return }
        cache[text] = translated.joined(separator: " ")
        UserDefaults.standard.set(cache, forKey: "recipeTranslations")
    }

    private struct Response: Decodable {
        struct Result: Decodable {
            let translatedText: String
        }
        let responseStatus: Int
        let responseData: Result
        let quotaFinished: Bool?
    }

    private func translate(_ text: String, toEnglish: Bool) async -> String? {
        let source = Locale.Language(identifier: toEnglish ? "uk" : "en")
        let target = Locale.Language(identifier: toEnglish ? "en" : "uk")
        if await LanguageAvailability().status(from: source, to: target) == .installed {
            let session = TranslationSession(installedSource: source, target: target)
            if let result = try? await session.translate(text) { return result.targetText }
        }
        guard !Task.isCancelled, !quotaReached, text.utf8.count <= 500 else { return nil }
        var components = URLComponents(string: "https://api.mymemory.translated.net/get")
        components?.queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "langpair", value: toEnglish ? "uk|en" : "en|uk")
        ]
        guard let url = components?.url,
              let (data, response) = try? await URLSession.shared.data(for: URLRequest(url: url, timeoutInterval: 8)),
              let result = try? JSONDecoder().decode(Response.self, from: data) else { return nil }
        if result.quotaFinished == true || result.responseStatus == 429 {
            quotaReached = true
            return nil
        }
        guard (response as? HTTPURLResponse)?.statusCode == 200, result.responseStatus == 200,
              !result.responseData.translatedText.isEmpty else { return nil }
        return result.responseData.translatedText
    }
}
