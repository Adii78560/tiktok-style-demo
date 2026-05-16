import SwiftUI

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var currentSelection: Int = 0
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            
                let screen = UIScreen.main.bounds
                
                if viewModel.movies.isEmpty && viewModel.isLoading {
                    SkeletonReelView()
                } else {
                    TabView(selection: $currentSelection) {
                        ForEach(Array(viewModel.movies.enumerated()), id: \.element.id) { index, movie in
                            ReelCardView(
                                movie: movie,
                                videoKey: viewModel.trailers[movie.id],
                                isVisible: currentSelection == index
                            )
                            .tag(index)
                            .frame(width: screen.width, height: screen.height)
                            .rotationEffect(.degrees(-90))
                            .onAppear {
                                viewModel.loadMoreIfNeeded(currentMovie: movie)
                                viewModel.fetchTrailer(for: movie.id)
                            }
                        }
                    }
                    .frame(width: screen.height, height: screen.width)
                    .rotationEffect(.degrees(90), anchor: .center)
                    .frame(width: screen.width, height: screen.height)
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .ignoresSafeArea()
                }
            
            // Custom Top Tab Bar
            CategoryHeaderView(selectedCategory: $viewModel.selectedCategory)
                .padding(.top, 50)
        }
        .onAppear {
            if viewModel.movies.isEmpty {
                viewModel.fetchMovies()
            }
        }
    }
}

struct CategoryHeaderView: View {
    @Binding var selectedCategory: FeedCategory
    
    var body: some View {
        HStack(spacing: 20) {
            ForEach(FeedCategory.allCases, id: \.self) { category in
                Button(action: {
                    withAnimation {
                        selectedCategory = category
                    }
                }) {
                    VStack(spacing: 4) {
                        Text(category.rawValue)
                            .font(.system(size: 16, weight: selectedCategory == category ? .bold : .medium))
                            .foregroundColor(selectedCategory == category ? .white : .white.opacity(0.6))
                        
                        if selectedCategory == category {
                            Capsule()
                                .fill(Color.red)
                                .frame(width: 20, height: 3)
                        }
                    }
                }
            }
        }
    }
}
