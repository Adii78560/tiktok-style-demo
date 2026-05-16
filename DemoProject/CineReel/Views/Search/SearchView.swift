import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()
    @State private var selectedMovie: Movie?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if viewModel.results.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "popcorn.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.3))
                        Text("Search for your favorite movies")
                            .foregroundColor(.gray)
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                            ForEach(viewModel.results) { movie in
                                SearchResultCard(movie: movie)
                                    .onTapGesture {
                                        selectedMovie = movie
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Search")
            .searchable(text: $viewModel.searchText, prompt: "Movies, actors, genres...")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .fullScreenCover(item: $selectedMovie) { movie in
                SingleReelView(movie: movie)
            }
        }
    }
}

struct SearchResultCard: View {
    let movie: Movie
    
    var body: some View {
        VStack(alignment: .leading) {
            AsyncImage(url: movie.posterURL) { image in
                image.resizable().aspectRatio(contentMode: .fill)
            } placeholder: {
                RoundedRectangle(cornerRadius: 12).fill(Color.gray.opacity(0.2))
            }
            .frame(height: 250)
            .cornerRadius(12)
            
            Text(movie.title)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(1)
            
            Text(movie.releaseDate?.prefix(4) ?? "")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

struct SingleReelView: View {
    let movie: Movie
    @State private var trailerKey: String?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            ReelCardView(movie: movie, videoKey: trailerKey, isVisible: true)
                .ignoresSafeArea()
            
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.title.bold())
                    .foregroundColor(.white)
                    .padding()
                    .background(Circle().fill(Color.black.opacity(0.5)))
                    .padding(.top, 50)
                    .padding(.leading, 20)
            }
        }
        .task {
            do {
                if let trailer = try await TMDBService.shared.fetchTrailer(movieId: movie.id) {
                    self.trailerKey = trailer.key
                }
            } catch {
                print("Error: \(error)")
            }
        }
    }
}
