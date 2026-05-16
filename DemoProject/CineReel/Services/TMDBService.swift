import Foundation

enum TMDBError: Error {
    case invalidURL
    case noData
    case decodingError
}

class TMDBService {
    static let shared = TMDBService()
    private init() {}
    
    private func fetch<T: Codable>(endpoint: String, queryItems: [URLQueryItem] = []) async throws -> T {
        var components = URLComponents(string: Constants.tmdbBaseURL + endpoint)
        var allQueryItems = [URLQueryItem(name: "api_key", value: Constants.tmdbAPIKey)]
        allQueryItems.append(contentsOf: queryItems)
        components?.queryItems = allQueryItems
        
        guard let url = components?.url else {
            print("❌ TMDBService: Invalid URL")
            throw TMDBError.invalidURL
        }
        
        print("🌐 TMDBService: Fetching \(url.absoluteString)")
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse {
            print("📡 TMDBService: Response Code \(httpResponse.statusCode)")
        }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        return try decoder.decode(T.self, from: data)
    }
    
    func fetchTrending(page: Int = 1) async throws -> [Movie] {
        let response: MovieResponse = try await fetch(endpoint: "/trending/movie/week", queryItems: [URLQueryItem(name: "page", value: "\(page)")])
        return response.results
    }
    
    func fetchTopRated(page: Int = 1) async throws -> [Movie] {
        let response: MovieResponse = try await fetch(endpoint: "/movie/top_rated", queryItems: [URLQueryItem(name: "page", value: "\(page)")])
        return response.results
    }
    
    func fetchUpcoming(page: Int = 1) async throws -> [Movie] {
        let response: MovieResponse = try await fetch(endpoint: "/movie/upcoming", queryItems: [URLQueryItem(name: "page", value: "\(page)")])
        return response.results
    }
    
    func fetchTrailer(movieId: Int) async throws -> Trailer? {
        let response: TrailerResponse = try await fetch(endpoint: "/movie/\(movieId)/videos")
        return response.results.first { $0.isYouTubeTrailer }
    }
    
    func fetchCredits(movieId: Int) async throws -> (cast: [Cast], director: String?) {
        let response: CreditsResponse = try await fetch(endpoint: "/movie/\(movieId)/credits")
        let director = response.crew.first { $0.job == "Director" }?.name
        return (response.cast, director)
    }
    
    func fetchSimilar(movieId: Int) async throws -> [Movie] {
        let response: MovieResponse = try await fetch(endpoint: "/movie/\(movieId)/similar")
        return response.results
    }
    
    func searchMovies(query: String, page: Int = 1) async throws -> [Movie] {
        let response: MovieResponse = try await fetch(endpoint: "/search/movie", queryItems: [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "page", value: "\(page)")
        ])
        return response.results
    }
}
