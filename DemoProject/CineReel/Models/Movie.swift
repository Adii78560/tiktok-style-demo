import Foundation

struct MovieResponse: Codable {
    let results: [Movie]
}

struct Movie: Codable, Identifiable, Equatable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double
    let releaseDate: String?
    let genreIds: [Int]?
    
    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: Constants.imageBaseURL + path)
    }
    
    var backdropURL: URL? {
        guard let path = backdropPath else { return nil }
        return URL(string: Constants.backdropBaseURL + path)
    }
    
    static func == (lhs: Movie, rhs: Movie) -> Bool {
        lhs.id == rhs.id
    }
}
