import SwiftUI
import Combine

@MainActor
final class FlappyEngine: ObservableObject {

    // MARK: - Published

    @Published var bird = Bird()

    @Published var pipes: [Pipe] = []

    @Published var score = 0

    @Published var isGameOver = false

    @Published var hasStarted = false
    
    @Published var isPaused = false

    // MARK: - Physics

    private let gravity: CGFloat = 0.33
    
    private let pipeSpeed: CGFloat = 1.8
    
    private let pipeSpacing: CGFloat = 190
    
    private let playAreaHeight: CGFloat = 200

    private let birdRadius: CGFloat = Bird.size / 2

    private var spawnCounter = 0

    private let flapVelocity: CGFloat = -5.8

    private var timer: Timer?

    // MARK: - Init

    init() {

        reset()
    }

    // MARK: - Game Control

    func start() {

        guard timer == nil else {
            return
        }

        timer = Timer.scheduledTimer(
            withTimeInterval: 1.0 / 60.0,
            repeats: true
        ) { [weak self] _ in

            guard let self else { return }

            DispatchQueue.main.async {
                self.update()
            }
        }
    }
    func stop() {

        timer?.invalidate()

        timer = nil
    }

    func reset() {

        stop()

        bird = Bird()

        pipes.removeAll()

        score = 0

        isGameOver = false

        hasStarted = false
    }
    
    func togglePause() {

        guard hasStarted, !isGameOver else {
            return
        }

        isPaused.toggle()
    }

    // MARK: - Flap

    func flap() {

        DispatchQueue.main.async { [weak self] in

            guard let self else { return }

            guard !self.isPaused else { return }
            guard !self.isGameOver else { return }

            if !self.hasStarted {
                self.hasStarted = true
                self.start()
            }

            self.bird.velocity = self.flapVelocity
        }
    }
    // MARK: - Update

    private func update() {

        guard !isGameOver,
              !isPaused else {
            return
        }

        // Bird Physics

        bird.velocity += gravity
        bird.velocity = min(bird.velocity, 5.5)
        bird.y += bird.velocity
        
        bird.rotation = Double(min(max(bird.velocity * 5, -25), 80))

        // Top / Bottom collision

        if bird.y < -playAreaHeight / 2 + birdRadius {

            bird.y = -playAreaHeight / 2 + birdRadius
            gameOver()
            return
        }

        if bird.y > playAreaHeight / 2 - birdRadius {

            bird.y = playAreaHeight / 2 - birdRadius
            gameOver()
            return
        }

        // Pipes

        for index in pipes.indices {

            pipes[index].x -= pipeSpeed

            // Score

            if !pipes[index].passed &&
                pipes[index].x < -30 {

                pipes[index].passed = true
                score += 1
            }

            // Collision

            let birdX: CGFloat = 0

            let withinPipe =
                abs(pipes[index].x - birdX) < Pipe.width / 2 + birdRadius

            let gapTop =
                pipes[index].gapY - Pipe.gapHeight / 2

            let gapBottom =
                pipes[index].gapY + Pipe.gapHeight / 2

            if withinPipe {

                if bird.y < gapTop || bird.y > gapBottom {

                    gameOver()
                    return
                }
            }
        }

        pipes.removeAll {
            $0.x < -(Pipe.width + 220)
        }
        
        if let last = pipes.last {

            if last.x < 220 {

                spawnPipe(
                    x: last.x + pipeSpacing
                )
            }

        } else {

            spawnPipe(x: 220)
            spawnPipe(x: 220 + pipeSpacing)
            spawnPipe(x: 220 + pipeSpacing * 2)
        }
    }
    
    private func spawnPipe(x: CGFloat) {

        let gap = CGFloat.random(in: -45...45)

        pipes.append(
            Pipe(
                x: x,
                gapY: gap
            )
        )
    }
    
    private func gameOver() {

        stop()

        isGameOver = true
    }
}
