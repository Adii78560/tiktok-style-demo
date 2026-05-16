import Foundation

struct TrailerResponse: Codable {
    let results: [Trailer]
}

struct Trailer: Codable, Identifiable {
    let id: String
    let key: String
    let site: String
    let type: String
    
    var isYouTubeTrailer: Bool {
        site.lowercased() == "youtube" && type.lowercased() == "trailer"
    }
}
