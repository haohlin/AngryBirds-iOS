import SpriteKit

class GameCamera: SKCameraNode {
    private var defaultX: CGFloat = 0
    private var minX: CGFloat = 0
    private var maxX: CGFloat = 0
    private var isReturning = false

    func configure(defaultX: CGFloat, minX: CGFloat, maxX: CGFloat) {
        self.defaultX = defaultX
        self.minX = minX
        self.maxX = maxX
        position.x = defaultX
    }

    func follow(bird: BirdNode, sceneHeight: CGFloat) {
        guard bird.hasLaunched else { return }

        let speed = bird.physicsBody?.velocity ?? .zero
        let clampedX = max(minX, min(maxX, bird.position.x))

        position.x += (clampedX - position.x) * 0.08

        let mag = hypot(speed.dx, speed.dy)
        if mag < 10 && !isReturning {
            returnToDefault()
        }
    }

    func pan(by deltaX: CGFloat) {
        removeAllActions()
        isReturning = false
        position.x = (position.x + deltaX).clamped(to: minX...maxX)
    }

    private func returnToDefault() {
        isReturning = true
        let move = SKAction.moveTo(x: defaultX, duration: 1.5)
        move.timingMode = .easeInEaseOut
        run(move) { [weak self] in self?.isReturning = false }
    }

    func resetToDefault() {
        removeAllActions()
        isReturning = false
        position.x = defaultX
    }
}

private extension CGFloat {
    func clamped(to range: ClosedRange<CGFloat>) -> CGFloat {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
