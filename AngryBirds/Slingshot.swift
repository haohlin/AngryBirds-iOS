import SpriteKit

class SlingshotNode: SKNode {
    let anchor: CGPoint
    private let maxPullDistance: CGFloat = 200
    private let kStrength: CGFloat = 15

    private var trajectoryDots: [SKShapeNode] = []

    weak var currentBird: BirdNode?
    private(set) var isDragging = false

    init(position: CGPoint) {
        self.anchor = position
        super.init()
        self.position = .zero
        drawSlingshot(at: position)
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    private func drawSlingshot(at pos: CGPoint) {
        let polePath = CGMutablePath()
        polePath.move(to: CGPoint(x: pos.x, y: 60))
        polePath.addLine(to: CGPoint(x: pos.x, y: pos.y))
        let pole = SKShapeNode(path: polePath)
        pole.strokeColor = UIColor(red: 0.55, green: 0.35, blue: 0.10, alpha: 1)
        pole.lineWidth = 8
        addChild(pole)

        let leftPath = CGMutablePath()
        leftPath.move(to: CGPoint(x: pos.x, y: pos.y))
        leftPath.addLine(to: CGPoint(x: pos.x - 18, y: pos.y + 20))
        let left = SKShapeNode(path: leftPath)
        left.strokeColor = UIColor(red: 0.55, green: 0.35, blue: 0.10, alpha: 1)
        left.lineWidth = 6
        addChild(left)

        let rightPath = CGMutablePath()
        rightPath.move(to: CGPoint(x: pos.x, y: pos.y))
        rightPath.addLine(to: CGPoint(x: pos.x + 18, y: pos.y + 20))
        let right = SKShapeNode(path: rightPath)
        right.strokeColor = UIColor(red: 0.55, green: 0.35, blue: 0.10, alpha: 1)
        right.lineWidth = 6
        addChild(right)
    }

    func touchBegan(_ location: CGPoint) {
        guard let bird = currentBird, !bird.hasLaunched else { return }
        let dist = hypot(location.x - anchor.x, location.y - anchor.y)
        if dist < 60 {
            isDragging = true
        }
    }

    func touchMoved(_ location: CGPoint) {
        guard isDragging, let bird = currentBird, !bird.hasLaunched else { return }

        var delta = CGPoint(x: location.x - anchor.x, y: location.y - anchor.y)
        let dist = hypot(delta.x, delta.y)
        if dist > maxPullDistance {
            let scale = maxPullDistance / dist
            delta.x *= scale
            delta.y *= scale
        }

        bird.position = CGPoint(x: anchor.x + delta.x, y: anchor.y + delta.y)
        drawTrajectory(from: bird.position, velocity: launchVelocity(for: bird.position))
    }

    func touchEnded(_ location: CGPoint) -> BirdNode? {
        guard isDragging, let bird = currentBird, !bird.hasLaunched else { return nil }
        isDragging = false
        clearTrajectory()

        let velocity = launchVelocity(for: bird.position)
        bird.launch(velocity: velocity)
        currentBird = nil
        return bird
    }

    private func launchVelocity(for birdPosition: CGPoint) -> CGVector {
        let dx = anchor.x - birdPosition.x
        let dy = anchor.y - birdPosition.y
        return CGVector(dx: dx * kStrength, dy: dy * kStrength)
    }

    private func drawTrajectory(from start: CGPoint, velocity: CGVector) {
        clearTrajectory()

        let body = currentBird?.physicsBody
        let mass          = body?.mass          ?? 1.0
        let linearDamping = body?.linearDamping ?? 0.05
        let gravity       = scene?.physicsWorld.gravity.dy ?? -9.8

        let dt: CGFloat = 1.0 / 60.0
        let dotsEvery = 7
        let maxSteps  = 360
        let maxDots   = 15

        var px = start.x
        var py = start.y
        var vx = velocity.dx / mass
        var vy = velocity.dy / mass
        var dotIndex = 0

        for step in 0..<maxSteps {
            if step % dotsEvery == 0 {
                let dot = SKShapeNode(circleOfRadius: 4)
                dot.fillColor = .white
                dot.alpha = max(0.15, 0.75 - CGFloat(dotIndex) * 0.05)
                dot.strokeColor = .clear
                dot.position = CGPoint(x: px, y: py)
                dot.zPosition = 10
                addChild(dot)
                trajectoryDots.append(dot)
                dotIndex += 1
                if dotIndex >= maxDots { break }
            }

            vy += gravity * dt
            let damp = max(0, 1.0 - linearDamping * dt)
            vx *= damp
            vy *= damp
            px += vx * dt
            py += vy * dt

            if py < 50 { break }
        }
    }

    private func clearTrajectory() {
        trajectoryDots.forEach { $0.removeFromParent() }
        trajectoryDots.removeAll()
    }
}
