import Foundation

enum CocktailAPI {
    private struct Response: Decodable {
        let drinks: [Cocktail]?
    }

    static func fetch(_ endpoint: String, key: String? = nil, value: String? = nil) async throws -> [Cocktail] {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.thecocktaildb.com"
        components.path = "/api/json/v1/1/\(endpoint).php"
        if let key, let value {
            components.queryItems = [URLQueryItem(name: key, value: value)]
        }
        guard let url = components.url else { throw URLError(.badURL) }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        if String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines) == "no data found" {
            return []
        }
        return try JSONDecoder().decode(Response.self, from: data).drinks ?? []
    }
}
