import SpriteKit

extension Notification.Name {
    static let pigDied = Notification.Name("pigDied")
}

class PigNode: SKShapeNode {
    static let radius: CGFloat = 18
    let maxHealth: CGFloat = 50
    var health: CGFloat = 50

    private var healthBarBg: SKShapeNode!
    private var healthBarFill: SKShapeNode!
    private let barW: CGFloat = 36
    private let barH: CGFloat = 5

    init(at position: CGPoint) {
        super.init()
        setupBody()
        self.position = position
        name = "pig"
        setupPhysics()
        addEyes()
        addNose()
        addHealthBar()
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    private func setupBody() {
        let path = CGMutablePath()
        path.addArc(center: .zero, radius: PigNode.radius,
                    startAngle: 0, endAngle: .pi * 2, clockwise: false)
        self.path = path
        fillColor = UIColor(red: 0.20, green: 0.70, blue: 0.20, alpha: 1)
        strokeColor = UIColor(red: 0.10, green: 0.50, blue: 0.10, alpha: 1)
        lineWidth = 2
    }

    private func setupPhysics() {
        let body = SKPhysicsBody(circleOfRadius: PigNode.radius)
        body.isDynamic = true
        body.mass = 3.0
        body.restitution = 0.2
        body.friction = 1.0
        body.angularDamping = 3.0
        body.linearDamping = 1.0
        body.categoryBitMask = PhysicsCategory.pig
        body.contactTestBitMask = PhysicsCategory.bird | PhysicsCategory.block | PhysicsCategory.ground
        body.collisionBitMask  = PhysicsCategory.bird | PhysicsCategory.block | PhysicsCategory.ground
        physicsBody = body
    }

    private func addEyes() {
        for (x, y) in [(-6.0, 6.0), (6.0, 6.0)] as [(CGFloat, CGFloat)] {
            let white = SKShapeNode(circleOfRadius: 4.5)
            white.fillColor = .white
            white.strokeColor = UIColor(white: 0.6, alpha: 0.5)
            white.lineWidth = 0.5
            white.position = CGPoint(x: x, y: y)
            white.zPosition = 2
            addChild(white)

            let pupil = SKShapeNode(circleOfRadius: 2.2)
            pupil.fillColor = UIColor(red: 0.10, green: 0.05, blue: 0.20, alpha: 1)
            pupil.strokeColor = .clear
            pupil.position = CGPoint(x: 0.5, y: -0.5)
            pupil.zPosition = 1
            white.addChild(pupil)

            let glint = SKShapeNode(circleOfRadius: 0.8)
            glint.fillColor = .white
            glint.strokeColor = .clear
            glint.position = CGPoint(x: 0.8, y: 0.8)
            pupil.addChild(glint)
        }
    }

    private func addNose() {
        let nose = SKShapeNode(ellipseOf: CGSize(width: 10, height: 7))
        nose.fillColor = UIColor(red: 0.35, green: 0.80, blue: 0.35, alpha: 1)
        nose.strokeColor = UIColor(red: 0.15, green: 0.55, blue: 0.15, alpha: 1)
        nose.lineWidth = 1
        nose.position = CGPoint(x: 0, y: -3)
        nose.zPosition = 2
        addChild(nose)

        for x: CGFloat in [-2.5, 2.5] {
            let nostril = SKShapeNode(circleOfRadius: 1.2)
            nostril.fillColor = UIColor(red: 0.15, green: 0.55, blue: 0.15, alpha: 1)
            nostril.strokeColor = .clear
            nostril.position = CGPoint(x: x, y: -0.5)
            nose.addChild(nostril)
        }
    }

    private func addHealthBar() {
        healthBarBg = SKShapeNode(rectOf: CGSize(width: barW, height: barH), cornerRadius: 2)
        healthBarBg.fillColor = UIColor(red: 0.50, green: 0.0, blue: 0.0, alpha: 0.85)
        healthBarBg.strokeColor = UIColor(white: 0, alpha: 0.3)
        healthBarBg.lineWidth = 0.5
        healthBarBg.position = CGPoint(x: 0, y: PigNode.radius + 9)
        healthBarBg.zPosition = 20
        addChild(healthBarBg)

        healthBarFill = SKShapeNode(rectOf: CGSize(width: barW, height: barH), cornerRadius: 2)
        healthBarFill.fillColor = UIColor(red: 0.15, green: 0.80, blue: 0.15, alpha: 1)
        healthBarFill.strokeColor = .clear
        healthBarFill.position = CGPoint(x: 0, y: PigNode.radius + 9)
        healthBarFill.zPosition = 21
        addChild(healthBarFill)
    }

    private func updateHealthBar() {
        let ratio = max(0, health / maxHealth)
        let fillWidth = barW * ratio
        let path = CGPath(
            rect: CGRect(x: -barW / 2, y: -barH / 2, width: fillWidth, height: barH),
            transform: nil
        )
        healthBarFill.path = path

        switch ratio {
        case 0.6...:
            healthBarFill.fillColor = UIColor(red: 0.15, green: 0.80, blue: 0.15, alpha: 1)
        case 0.3...:
            healthBarFill.fillColor = UIColor(red: 0.90, green: 0.75, blue: 0.00, alpha: 1)
        default:
            healthBarFill.fillColor = UIColor(red: 0.90, green: 0.20, blue: 0.00, alpha: 1)
        }
    }

    func applyDamage(_ damage: CGFloat) {
        guard health > 0 else { return }
        health -= damage
        updateHealthBar()

        let ratio = max(0, health / maxHealth)
        fillColor = UIColor(
            red:   0.20 + 0.35 * (1 - ratio),
            green: 0.70 * ratio,
            blue:  0.20 * ratio,
            alpha: 1
        )

        if health <= 0 {
            NotificationCenter.default.post(name: .pigDied, object: self)
            removeFromParent()
        }
    }
}
