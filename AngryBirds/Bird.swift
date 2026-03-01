import SpriteKit

class BirdNode: SKShapeNode {
    private(set) var hasLaunched = false
    static let radius: CGFloat = 22

    init(at position: CGPoint) {
        super.init()
        setupBody()
        self.position = position
        name = "bird"
        setupPhysics()
        buildVisuals()
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    // MARK: - Body (overridden by subclass)

    func setupBody() {
        let path = CGMutablePath()
        path.addArc(center: .zero, radius: Self.radius,
                    startAngle: 0, endAngle: .pi * 2, clockwise: false)
        self.path = path
        fillColor   = UIColor(red: 0.85, green: 0.12, blue: 0.08, alpha: 1)
        strokeColor = UIColor(red: 0.50, green: 0.05, blue: 0.03, alpha: 1)
        lineWidth   = 1.5
    }

    // MARK: - Visual Composition

    func buildVisuals() {
        addBelly()
        addTail()
        addTuft()
        addEyes()
        addEyebrows()
        addBeak()
    }

    func addBelly() {
        let belly = SKShapeNode(ellipseOf: CGSize(width: 24, height: 15))
        belly.fillColor   = UIColor(red: 0.95, green: 0.52, blue: 0.44, alpha: 0.65)
        belly.strokeColor = .clear
        belly.position    = CGPoint(x: 3, y: -6)
        belly.zPosition   = 1
        addChild(belly)
    }

    func addTail() {
        let feathers: [[CGPoint]] = [
            [CGPoint(x:-16, y: 5), CGPoint(x:-31, y:13), CGPoint(x:-20, y:-2)],
            [CGPoint(x:-16, y:-4), CGPoint(x:-31, y:-11), CGPoint(x:-20, y: 5)]
        ]
        for pts in feathers {
            let shape = pathNode(points: pts)
            shape.fillColor   = UIColor(red: 0.52, green: 0.04, blue: 0.04, alpha: 1)
            shape.strokeColor = .clear
            shape.zPosition   = 0
            addChild(shape)
        }
    }

    func addTuft() {
        let tufts: [(CGFloat, CGFloat, CGFloat)] = [
            ( 0, 18,  0.00),
            (-6, 16, -0.35),
            ( 6, 16,  0.35)
        ]
        for (x, y, rot) in tufts {
            let shape = SKShapeNode()
            let p = CGMutablePath()
            p.move(to: CGPoint(x: -3, y: 0))
            p.addLine(to: CGPoint(x: 0, y: 11))
            p.addLine(to: CGPoint(x: 3, y: 0))
            p.closeSubpath()
            shape.path      = p
            shape.fillColor   = UIColor(red: 0.45, green: 0.02, blue: 0.02, alpha: 1)
            shape.strokeColor = .clear
            shape.position    = CGPoint(x: x, y: y)
            shape.zRotation   = rot
            shape.zPosition   = 2
            addChild(shape)
        }
    }

    func addEyes() {
        for (ox, oy): (CGFloat, CGFloat) in [(-3, 6), (7, 7)] {
            let white = SKShapeNode(circleOfRadius: 6)
            white.fillColor   = .white
            white.strokeColor = UIColor(white: 0.55, alpha: 0.5)
            white.lineWidth   = 0.5
            white.position    = CGPoint(x: ox + 2, y: oy)
            white.zPosition   = 3
            addChild(white)

            let pupil = SKShapeNode(circleOfRadius: 3.2)
            pupil.fillColor   = UIColor(red: 0.10, green: 0.05, blue: 0.20, alpha: 1)
            pupil.strokeColor = .clear
            pupil.position    = CGPoint(x: 0.8, y: -0.8)
            pupil.zPosition   = 1
            white.addChild(pupil)

            let glint = SKShapeNode(circleOfRadius: 1.1)
            glint.fillColor   = .white
            glint.strokeColor = .clear
            glint.position    = CGPoint(x: 1.2, y: 1.2)
            glint.zPosition   = 2
            pupil.addChild(glint)
        }
    }

    func addEyebrows() {
        for (from, to): (CGPoint, CGPoint) in [
            (CGPoint(x:-14, y:14), CGPoint(x: -1, y:10)),
            (CGPoint(x:  2, y:10), CGPoint(x: 15, y:14))
        ] {
            let brow = SKShapeNode()
            let p = CGMutablePath()
            p.move(to: from)
            p.addLine(to: to)
            brow.path        = p
            brow.strokeColor = UIColor(red: 0.15, green: 0.00, blue: 0.00, alpha: 1)
            brow.lineWidth   = 3.5
            brow.lineCap     = .round
            brow.zPosition   = 4
            addChild(brow)
        }
    }

    func addBeak() {
        let beakParts: [([CGPoint], UIColor)] = [
            ([CGPoint(x:13, y: 2), CGPoint(x:28, y: 1), CGPoint(x:13, y:-1)],
             UIColor(red: 1.0, green: 0.62, blue: 0.05, alpha: 1)),
            ([CGPoint(x:13, y:-1), CGPoint(x:28, y:-1), CGPoint(x:13, y:-5)],
             UIColor(red: 0.90, green: 0.48, blue: 0.02, alpha: 1))
        ]
        for (pts, color) in beakParts {
            let shape = pathNode(points: pts)
            shape.fillColor   = color
            shape.strokeColor = UIColor(red: 0.75, green: 0.38, blue: 0.00, alpha: 1)
            shape.lineWidth   = 0.8
            shape.zPosition   = 3
            addChild(shape)
        }
    }

    // MARK: - Physics

    private func setupPhysics() {
        let body = SKPhysicsBody(circleOfRadius: Self.radius)
        body.isDynamic       = false
        body.mass            = 0.6
        body.restitution     = 0.3
        body.friction        = 0.8
        body.linearDamping   = 0.05
        body.angularDamping  = 3.0
        body.categoryBitMask    = PhysicsCategory.bird
        body.contactTestBitMask = PhysicsCategory.pig | PhysicsCategory.block | PhysicsCategory.ground
        body.collisionBitMask   = PhysicsCategory.pig | PhysicsCategory.block | PhysicsCategory.ground
        physicsBody = body
    }

    func launch(velocity: CGVector) {
        guard !hasLaunched else { return }
        hasLaunched = true
        physicsBody?.isDynamic = true
        physicsBody?.affectedByGravity = true
        physicsBody?.applyImpulse(velocity)
    }

    // MARK: - Helpers

    private func pathNode(points: [CGPoint]) -> SKShapeNode {
        let shape = SKShapeNode()
        let p = CGMutablePath()
        p.move(to: points[0])
        points.dropFirst().forEach { p.addLine(to: $0) }
        p.closeSubpath()
        shape.path = p
        return shape
    }
}

// MARK: - Yellow Speed Bird

class SpeedBird: BirdNode {
    private var boosted = false

    override init(at position: CGPoint) {
        super.init(at: position)
        name = "speedBird"
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    override func setupBody() {
        let transform = CGAffineTransform(scaleX: 1.18, y: 0.88)
        let path = CGMutablePath()
        path.addArc(center: .zero, radius: Self.radius,
                    startAngle: 0, endAngle: .pi * 2, clockwise: false,
                    transform: transform)
        self.path   = path
        fillColor   = UIColor(red: 1.00, green: 0.85, blue: 0.05, alpha: 1)
        strokeColor = UIColor(red: 0.75, green: 0.55, blue: 0.00, alpha: 1)
        lineWidth   = 1.5
    }

    override func addBelly() {
        let belly = SKShapeNode(ellipseOf: CGSize(width: 24, height: 13))
        belly.fillColor   = UIColor(red: 1.00, green: 0.96, blue: 0.62, alpha: 0.55)
        belly.strokeColor = .clear
        belly.position    = CGPoint(x: 2, y: -5)
        belly.zPosition   = 1
        addChild(belly)
    }

    override func addTuft() {
        let shape = SKShapeNode()
        let p = CGMutablePath()
        p.move(to: CGPoint(x: -4, y: 18))
        p.addLine(to: CGPoint(x:  0, y: 33))
        p.addLine(to: CGPoint(x:  4, y: 18))
        p.closeSubpath()
        shape.path      = p
        shape.fillColor   = UIColor(red: 0.85, green: 0.65, blue: 0.00, alpha: 1)
        shape.strokeColor = .clear
        shape.zPosition   = 2
        addChild(shape)
    }

    override func addEyebrows() {
        for (from, to): (CGPoint, CGPoint) in [
            (CGPoint(x:-13, y:13), CGPoint(x: -1, y:10)),
            (CGPoint(x:  2, y:10), CGPoint(x: 14, y:13))
        ] {
            let brow = SKShapeNode()
            let p = CGMutablePath()
            p.move(to: from)
            p.addLine(to: to)
            brow.path        = p
            brow.strokeColor = UIColor(red: 0.30, green: 0.20, blue: 0.00, alpha: 1)
            brow.lineWidth   = 3.0
            brow.lineCap     = .round
            brow.zPosition   = 4
            addChild(brow)
        }
    }

    override func addBeak() {
        let beakParts: [([CGPoint], UIColor)] = [
            ([CGPoint(x:14, y: 3), CGPoint(x:29, y: 1), CGPoint(x:14, y:-1)],
             UIColor(red: 1.0, green: 0.58, blue: 0.02, alpha: 1)),
            ([CGPoint(x:14, y:-1), CGPoint(x:29, y:-1), CGPoint(x:14, y:-6)],
             UIColor(red: 0.88, green: 0.44, blue: 0.00, alpha: 1))
        ]
        for (pts, color) in beakParts {
            let shape = SKShapeNode()
            let p = CGMutablePath()
            p.move(to: pts[0])
            pts.dropFirst().forEach { p.addLine(to: $0) }
            p.closeSubpath()
            shape.path      = p
            shape.fillColor   = color
            shape.strokeColor = UIColor(red: 0.75, green: 0.35, blue: 0.00, alpha: 1)
            shape.lineWidth   = 0.8
            shape.zPosition   = 3
            addChild(shape)
        }
    }

    func activateBoost() {
        guard hasLaunched, !boosted else { return }
        boosted = true
        guard let body = physicsBody else { return }
        let vel = body.velocity
        body.velocity = CGVector(dx: vel.dx * 3, dy: vel.dy)
    }
}
