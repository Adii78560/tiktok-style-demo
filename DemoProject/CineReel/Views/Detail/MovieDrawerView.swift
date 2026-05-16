import SwiftUI

struct MovieDrawerView: View {
    let movie: Movie
    @StateObject private var viewModel = MovieDetailViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header with Backdrop
                ZStack(alignment: .bottomLeading) {
                    if let backdropURL = movie.backdropURL {
                        AsyncImage(url: backdropURL) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Color.gray.opacity(0.3)
                        }
                        .frame(height: 250)
                        .clipped()
                    }
                    
                    LinearGradient(gradient: Gradient(colors: [.clear, .black]), startPoint: .top, endPoint: .bottom)
                        .frame(height: 100)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(movie.title)
                            .font(.title.bold())
                            .foregroundColor(.white)
                        
                        if let director = viewModel.director {
                            Text("Directed by \(director)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                }
                
                VStack(alignment: .leading, spacing: 24) {
                    // Overview
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Overview")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(movie.overview)
                            .font(.body)
                            .foregroundColor(.gray)
                            .lineLimit(nil)
                    }
                    
                    // Cast
                    if !viewModel.cast.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Top Cast")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                QHStack(spacing: 16) {
                                    ForEach(viewModel.cast.prefix(10)) { person in
                                        VStack(spacing: 8) {
                                            AsyncImage(url: person.profileURL) { image in
                                                image.resizable().aspectRatio(contentMode: .fill)
                                            } placeholder: {
                                                Circle().fill(Color.gray.opacity(0.3))
                                            }
                                            .frame(width: 70, height: 70)
                                            .clipShape(Circle())
                                            
                                            Text(person.name)
                                                .font(.caption)
                                                .foregroundColor(.white)
                                                .frame(width: 80)
                                                .multilineTextAlignment(.center)
                                                .lineLimit(2)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    // Similar Movies
                    if !viewModel.similarMovies.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Similar Movies")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                QHStack(spacing: 12) {
                                    ForEach(viewModel.similarMovies.prefix(10)) { similar in
                                        AsyncImage(url: similar.posterURL) { image in
                                            image.resizable().aspectRatio(contentMode: .fill)
                                        } placeholder: {
                                            RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.3))
                                        }
                                        .frame(width: 120, height: 180)
                                        .cornerRadius(8)
                                    }
                                }
                            }
                        }
                    }
                    
                    // TMDB Link
                    Button(action: {
                        if let url = URL(string: "https://www.themoviedb.org/movie/\(movie.id)") {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        HStack {
                            Text("View on TMDB")
                            Image(systemName: "arrow.up.right")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                    .padding(.bottom, 30)
                }
                .padding(.horizontal)
            }
        }
        .background(Color.black.ignoresSafeArea())
        .onAppear {
            viewModel.fetchDetails(for: movie.id)
        }
    }
}

// Quick HStack helper to fix spacing issues in some SwiftUI versions if needed
struct QHStack<Content: View>: View {
    let spacing: CGFloat
    let content: Content
    
    init(spacing: CGFloat, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }
    
    var body: some View {
        HStack(spacing: spacing) {
            content
        }
    }
}
