import SwiftUI

// MARK: - Protocols for extensibility

protocol MGrandProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol MGrandBackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Enhanced loading structure

struct MGrandLoadingOverlay<Background: View>: View, MGrandProgressDisplayable {
    let progress: Double
    let backgroundView: Background
    
    var progressPercentage: Int { Int(progress * 100) }
    
    init(progress: Double, @ViewBuilder background: () -> Background) {
        self.progress = progress
        self.backgroundView = background()
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                backgroundView
                content(in: geo)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
    
    private func content(in geometry: GeometryProxy) -> some View {
        let isLandscape = geometry.size.width > geometry.size.height
        
        return Group {
            if isLandscape {
                horizontalLayout(in: geometry)
            } else {
                verticalLayout(in: geometry)
            }
        }
    }
    
    private func verticalLayout(in geometry: GeometryProxy) -> some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Main content area
            VStack(spacing: 30) {
                // Logo/Title area
                VStack(spacing: 16) {
                    Text("M.GRAND")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#8B4513"))
                        .shadow(color: Color(hex: "#654321").opacity(0.3), radius: 4, x: 0, y: 2)
                    
                    
                }
                
                // Progress section
                progressSection(width: geometry.size.width * 0.7)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(hex: "#F5F5DC").opacity(0.95))
                    .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
            )
            .padding(.horizontal, 20)
            
            Spacer()
        }
    }
    
    private func horizontalLayout(in geometry: GeometryProxy) -> some View {
        HStack {
            Spacer()
            
            VStack(spacing: 30) {
                // Logo/Title area
                VStack(spacing: 16) {
                    Text("M.GRAND")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#8B4513"))
                        .shadow(color: Color(hex: "#654321").opacity(0.3), radius: 4, x: 0, y: 2)
                    
                   
                }
                
                // Progress section
                progressSection(width: geometry.size.width * 0.25)
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: "#F5F5DC").opacity(0.95))
                    .shadow(color: Color.black.opacity(0.2), radius: 12, x: 0, y: 6)
            )
            
            Spacer()
        }
    }
    
    private func progressSection(width: CGFloat) -> some View {
        VStack(spacing: 20) {
            // Progress text
            VStack(spacing: 8) {
                Text("LOADING")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(hex: "#654321"))
                    .tracking(2)
                
                Text("\(progressPercentage)%")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#8B4513"))
                    .shadow(color: Color(hex: "#654321").opacity(0.2), radius: 2, x: 0, y: 1)
            }
            
            // Progress bar
            MGrandProgressBar(value: progress)
                .frame(width: width, height: 12)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#DEB887").opacity(0.3),
                            Color(hex: "#F4A460").opacity(0.2)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: "#D2691E").opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Background views

extension MGrandLoadingOverlay where Background == MGrandBackground {
    init(progress: Double) {
        self.init(progress: progress) { MGrandBackground() }
    }
}

struct MGrandBackground: View, MGrandBackgroundProviding {
    func makeBackground() -> some View {
        ZStack {
            // Main background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "#2F1810"),
                    Color(hex: "#3E2723"),
                    Color(hex: "#4E342E")
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Subtle pattern overlay
            GeometryReader { geometry in
                Path { path in
                    let width = geometry.size.width
                    let height = geometry.size.height
                    let spacing: CGFloat = 60
                    
                    for x in stride(from: 0, through: width, by: spacing) {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: height))
                    }
                    
                    for y in stride(from: 0, through: height, by: spacing) {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: width, y: y))
                    }
                }
                .stroke(Color(hex: "#5D4037").opacity(0.1), lineWidth: 0.5)
            }
        }
        .ignoresSafeArea()
    }
    
    var body: some View {
        makeBackground()
    }
}

// MARK: - Animated progress bar

struct MGrandProgressBar: View {
    let value: Double
    
    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
        }
    }
    
    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
        }
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
    
    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(hex: "#8B7355").opacity(0.3))
            .frame(height: height)
    }
    
    private func progressTrack(in geometry: GeometryProxy) -> some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#D2691E"),
                        Color(hex: "#CD853F"),
                        Color(hex: "#DAA520")
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: CGFloat(value) * geometry.size.width, height: geometry.size.height)
            .animation(.easeInOut(duration: 0.3), value: value)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(hex: "#8B4513").opacity(0.5), lineWidth: 1)
            )
    }
}

// MARK: - Preview

#Preview("Vertical") {
    MGrandLoadingOverlay(progress: 0.65)
}

#Preview("Horizontal") {
    MGrandLoadingOverlay(progress: 0.65)
        .previewInterfaceOrientation(.landscapeRight)
}

