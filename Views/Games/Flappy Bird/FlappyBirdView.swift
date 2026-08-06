import SwiftUI

struct FlappyBirdView: View {
    
    let onBack: () -> Void
    
    @ObservedObject var engine: FlappyEngine
    
    @FocusState
    private var focused: Bool
    
    var body: some View {
        
        // MARK: Game
        
        ZStack {
            
            // Soft background
            
            StaticCyberWorld()
            
            VStack {
                
                HStack {
                    
                    Button(action: onBack) {
                        
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        
                        Text("SCORE")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white.opacity(0.65))
                        
                        Text("\(engine.score)")
                            .font(.system(size: 22, weight: .black))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 16)
                    )
                }
                
                Spacer()
            }
            .padding(14)
            // Pipes
            
            ForEach(engine.pipes) { pipe in
                
                VStack(spacing: Pipe.gapHeight) {
                    
                    pipeBody(height: 300)
                        .rotationEffect(.degrees(180))
                    
                    pipeBody(height: 300)
                }
                .offset(
                    x: pipe.x,
                    y: pipe.gapY
                )
            }
            
            // Bird
            
            
            if engine.isGameOver {
                
                VStack(spacing: 12) {
                    
                    Text("GAME OVER")
                        .font(.title2.bold())
                    
                    Button("Play Again") {
                        
                        engine.reset()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            
            bird
                .rotationEffect(.degrees(engine.bird.rotation))
                .offset(y: engine.bird.y)
                .animation(.interactiveSpring(
                    response: 0.12,
                    dampingFraction: 0.85
                ), value: engine.bird.y)
            
            if engine.isPaused {
                
                RoundedRectangle(cornerRadius: 24)
                    .fill(.black.opacity(0.45))
                
                VStack(spacing: 10) {
                    
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 42))
                    
                    Text("Paused")
                        .font(.title3.bold())
                    
                    Text("Press ESC to Resume")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(.white)
            }
            
            VStack {
                
                Spacer()
                
                Text("SPACE • ↑ • CLICK")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.45))
                    .padding(.bottom, 10)
            }
        }
        .frame(width: 430, height: 260)
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .contentShape(Rectangle())
        .onTapGesture {
            engine.flap()
        }
        .focusable()
        .focusEffectDisabled()
        .focused($focused)
        .onAppear {
            focused = true
        }
        .onKeyPress(.space) {
            engine.flap()
            return .handled
        }
        .onKeyPress(.upArrow) {
            engine.flap()
            return .handled
        }
        .onKeyPress(.escape) {
            engine.togglePause()
            return .handled
        }
    }
    // MARK: Bird
    
    private var bird: some View {
        
        ZStack {
            
            Circle()
                .fill(Color.yellow)
                .frame(width: 24, height: 24)
            
            Circle()
                .fill(Color.white.opacity(0.55))
                .frame(width: 11, height: 11)
                .offset(x: -4, y: 2)
            
            Circle()
                .fill(Color.black)
                .frame(width: 3, height: 3)
                .offset(x: 5, y: -4)
            
            Capsule()
                .fill(Color.orange)
                .frame(width: 8, height: 4)
                .offset(x: 13)
        }
        .shadow(color: .yellow.opacity(0.35), radius: 8)
    }
    
    @ViewBuilder
    private func pipeBody(height: CGFloat) -> some View {
        
        VStack(spacing: 0) {
            
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.36, green: 0.83, blue: 0.32),
                            Color(red: 0.16, green: 0.55, blue: 0.18)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: Pipe.width + 12, height: 14)
                .shadow(color: .black.opacity(0.25), radius: 3, y: 2)
            
            ZStack(alignment: .leading) {
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.33, green: 0.78, blue: 0.28),
                                Color(red: 0.14, green: 0.48, blue: 0.16)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Rectangle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 3)
                    .padding(.leading, 3)
            }
            .frame(width: Pipe.width, height: height)
        }
    }
    
}
