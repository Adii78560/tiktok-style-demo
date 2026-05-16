import SwiftUI

struct ActionBarView: View {
    let movie: Movie
    @EnvironmentObject var likesStore: LikesStore
    @State private var heartScale: CGFloat = 1.0
    @State private var heartOpacity: Double = 0.0
    var onShowDetails: () -> Void
    
    var body: some View {
        VStack(spacing: 25) {
            // Like
            VStack(spacing: 4) {
                Button(action: {
                    likesStore.toggleLike(movieId: movie.id)
                }) {
                    Image(systemName: likesStore.isLiked(movie.id) ? "heart.fill" : "heart")
                        .font(.system(size: 35))
                        .foregroundColor(likesStore.isLiked(movie.id) ? .red : .white)
                }
                Text("\(Int(movie.voteAverage * 10))%")
                    .font(.caption2.bold())
                    .foregroundColor(.white)
            }
            
            // Bookmark
            Button(action: {
                likesStore.toggleSave(movieId: movie.id)
            }) {
                Image(systemName: likesStore.isSaved(movie.id) ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 30))
                    .foregroundColor(likesStore.isSaved(movie.id) ? .yellow : .white)
            }
            
            // Comments (Mock)
            VStack(spacing: 4) {
                Button(action: {}) {
                    Image(systemName: "bubble.right.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                }
                Text("1.2K")
                    .font(.caption2.bold())
                    .foregroundColor(.white)
            }
            
            // Share
            ShareLink(item: URL(string: "https://www.themoviedb.org/movie/\(movie.id)")!) {
                Image(systemName: "arrowshape.turn.up.right.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
            }
            
            // More Info
            Button(action: onShowDetails) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
            }
        }
        .padding(.trailing, 10)
    }
}

struct InfoStripView: View {
    let movie: Movie
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Spacer()
            
            if let releaseDate = movie.releaseDate {
                Text(releaseDate.prefix(4))
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if let genreIds = movie.genreIds {
                        ForEach(genreIds.prefix(3), id: \.self) { id in
                            if let name = GenreData.all[id] {
                                GenrePillView(name: name)
                            }
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(height: 40)
        }
        .padding(.horizontal, 15)
        .padding(.bottom, 100) // Increased bottom padding to move it up from bottom edge
    }
}
