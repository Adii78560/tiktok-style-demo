import Foundation

struct CreditsResponse: Codable {
    let cast: [Cast]
    let crew: [Crew]
}

struct Cast: Codable, Identifiable {
    let id: Int
    let name: String
    let character: String
    let profilePath: String?
    
    var profileURL: URL? {
        guard let path = profilePath else { return nil }
        return URL(string: Constants.imageBaseURL + path)
    }
}

struct Crew: Codable, Identifiable {
    let id: Int
    let name: String
    let job: String
}
