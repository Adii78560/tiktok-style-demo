import SwiftUI

struct GenrePillView: View {
    let name: String
    
    var body: some View {
        Text(name)
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.15))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .foregroundColor(.white)
    }
}

struct SkeletonReelView: View {
    @State private var phase: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            LinearGradient(
                gradient: Gradient(colors: [.black, .gray.opacity(0.1), .black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .mask(Rectangle())
            .offset(x: phase)
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 400
                }
            }
            
            VStack {
                Spacer()
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 12) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 200, height: 24)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 150, height: 16)
                    }
                    Spacer()
                    VStack(spacing: 20) {
                        ForEach(0..<4) { _ in
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 45, height: 45)
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 40)
            }
        }
    }
}
