import SwiftUI

struct ReelCardView: View {
    let movie: Movie
    let videoKey: String?
    let isVisible: Bool
    @State private var isPlaying = true
    @State private var showHeart = false
    @State private var heartPosition: CGPoint = .zero
    @State private var showingDetails = false
    @EnvironmentObject var likesStore: LikesStore
    
    var body: some View {
        ZStack {
            // Background Video/Poster
            if let key = videoKey {
                YouTubePlayerView(videoKey: key, isPlaying: isPlaying && isVisible)
                    .ignoresSafeArea()
            } else {
                AsyncImage(url: movie.posterURL) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.black
                }
                .ignoresSafeArea()
            }
            
            // Gradient Overlay for text readability (Lightened for better video brightness)
            VStack {
                LinearGradient(colors: [.black.opacity(0.3), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 250)
                Spacer()
                LinearGradient(colors: [.clear, .black.opacity(0.5)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 300)
            }
            .ignoresSafeArea()
            
            // Top Info (Title)
            VStack {
                Text(movie.title)
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.top, 180)
                    .shadow(radius: 5)
                Spacer()
            }
            
            // Bottom UI Overlays
            HStack(alignment: .bottom) {
                InfoStripView(movie: movie)
                Spacer()
                ActionBarView(movie: movie) {
                    showingDetails = true
                }
                .padding(.trailing, 10)
            }
            
            // Heart Burst Animation
            if showHeart {
                Image(systemName: "heart.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.red)
                    .position(heartPosition)
                    .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
                    .zIndex(10)
            }
            
            // Pause/Play Indicator
            if !isPlaying {
                Image(systemName: "play.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isPlaying.toggle()
        }
        .simultaneousGesture(
            TapGesture(count: 2)
                .onEnded {
                    likesStore.toggleLike(movieId: movie.id)
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        showHeart = true
                        // Heart position could be center or tap location, simplifying to center for MVP
                        heartPosition = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2)
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        withAnimation {
                            showHeart = false
                        }
                    }
                }
        )
        .onChange(of: isPlaying) { newValue in
            print("🎬 ReelCardView: \(movie.title) isPlaying changed to \(newValue)")
        }
        .onChange(of: isVisible) { newValue in
            print("🎬 ReelCardView: \(movie.title) isVisible changed to \(newValue)")
        }
        .sheet(isPresented: $showingDetails) {
            MovieDrawerView(movie: movie)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}
