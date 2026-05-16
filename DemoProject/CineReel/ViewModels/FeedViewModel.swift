import Foundation
import SwiftUI
import Combine

enum FeedCategory: String, CaseIterable {
    case trending = "Trending"
    case topRated = "Top Rated"
    case upcoming = "Upcoming"
}

@MainActor
class FeedViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var trailers: [Int: String] = [:]
    @Published var isLoading = false
    @Published var selectedCategory: FeedCategory = .trending {
        didSet {
            resetAndFetch()
        }
    }
    
    private var currentPage = 1
    private var canLoadMore = true
    
    func resetAndFetch() {
        movies = []
        trailers = [:]
        currentPage = 1
        canLoadMore = true
        fetchMovies()
    }
    
    func fetchMovies() {
        guard !isLoading && canLoadMore else { return }
        isLoading = true
        
        Task {
            do {
                let newMovies: [Movie]
                switch selectedCategory {
                case .trending:
                    newMovies = try await TMDBService.shared.fetchTrending(page: currentPage)
                case .topRated:
                    newMovies = try await TMDBService.shared.fetchTopRated(page: currentPage)
                case .upcoming:
                    newMovies = try await TMDBService.shared.fetchUpcoming(page: currentPage)
                }
                
                if newMovies.isEmpty {
                    print("⚠️ FeedViewModel: No movies found for \(selectedCategory.rawValue)")
                    canLoadMore = false
                } else {
                    print("✅ FeedViewModel: Loaded \(newMovies.count) movies for \(selectedCategory.rawValue)")
                    self.movies.append(contentsOf: newMovies)
                    self.currentPage += 1
                    // Pre-fetch trailers for the first few
                    for movie in newMovies.prefix(5) {
                        fetchTrailer(for: movie.id)
                    }
                }
                isLoading = false
            } catch {
                print("Error fetching movies: \(error)")
                isLoading = false
            }
        }
    }
    
    func fetchTrailer(for movieId: Int) {
        guard trailers[movieId] == nil else { return }
        Task {
            do {
                if let trailer = try await TMDBService.shared.fetchTrailer(movieId: movieId) {
                    print("🎬 FeedViewModel: Found trailer key \(trailer.key) for movie \(movieId)")
                    self.trailers[movieId] = trailer.key
                } else {
                    print("❓ FeedViewModel: No trailer found for movie \(movieId)")
                }
            } catch {
                print("❌ FeedViewModel: Error fetching trailer for \(movieId): \(error)")
            }
        }
    }
    
    func loadMoreIfNeeded(currentMovie movie: Movie) {
        let thresholdIndex = movies.index(movies.endIndex, offsetBy: -3)
        if movies.firstIndex(where: { $0.id == movie.id }) == thresholdIndex {
            fetchMovies()
        }
    }
}
