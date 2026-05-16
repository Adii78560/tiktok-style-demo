import Foundation
import SwiftUI
import Combine

class LikesStore: ObservableObject {
    @AppStorage("liked_movie_ids") private var likedIDsData: Data = Data()
    @AppStorage("saved_movie_ids") private var savedIDsData: Data = Data()
    
    @Published var likedIDs: Set<Int> = []
    @Published var savedIDs: Set<Int> = []
    
    init() {
        likedIDs = decode(likedIDsData)
        savedIDs = decode(savedIDsData)
    }
    
    func toggleLike(movieId: Int) {
        if likedIDs.contains(movieId) {
            likedIDs.remove(movieId)
        } else {
            likedIDs.insert(movieId)
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
        likedIDsData = encode(likedIDs)
    }
    
    func toggleSave(movieId: Int) {
        if savedIDs.contains(movieId) {
            savedIDs.remove(movieId)
        } else {
            savedIDs.insert(movieId)
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
        savedIDsData = encode(savedIDs)
    }
    
    func isLiked(_ id: Int) -> Bool {
        likedIDs.contains(id)
    }
    
    func isSaved(_ id: Int) -> Bool {
        savedIDs.contains(id)
    }
    
    private func encode(_ set: Set<Int>) -> Data {
        (try? JSONEncoder().encode(set)) ?? Data()
    }
    
    private func decode(_ data: Data) -> Set<Int> {
        (try? JSONDecoder().decode(Set<Int>.self, from: data)) ?? []
    }
}
