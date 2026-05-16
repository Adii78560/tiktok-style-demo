import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            FeedView()
                .tabItem {
                    Image(systemName: "play.rectangle.fill")
                    Text("Feed")
                }
                .tag(0)
            
            SearchView()
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Search")
                }
                .tag(1)
            
            // Mock Profile/Likes view
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.red)
                    Text("Your Liked Trailers")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text("Coming Soon")
                        .foregroundColor(.gray)
                }
            }
            .tabItem {
                Image(systemName: "heart.fill")
                Text("Liked")
            }
            .tag(2)
        }
        .accentColor(.red) // Netflix red
    }
}
