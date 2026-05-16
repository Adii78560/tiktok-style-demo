import Foundation
import Combine

@MainActor
class MovieDetailViewModel: ObservableObject {
    @Published var cast: [Cast] = []
    @Published var director: String?
    @Published var similarMovies: [Movie] = []
    @Published var isLoading = false
    
    func fetchDetails(for movieId: Int) {
        isLoading = true
        Task {
            do {
                let credits = try await TMDBService.shared.fetchCredits(movieId: movieId)
                self.cast = credits.cast
                self.director = credits.director
                self.similarMovies = try await TMDBService.shared.fetchSimilar(movieId: movieId)
                isLoading = false
            } catch {
                print("Detail fetch error: \(error)")
                isLoading = false
            }
        }
    }
}
