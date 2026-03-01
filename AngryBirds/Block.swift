import SpriteKit

class BlockNode: SKShapeNode {
    let blockType: BlockType
    var health: CGFloat

    init(def: BlockDef) {
        self.blockType = def.type
        switch def.type {
        case .wood:  self.health = 30
        case .stone: self.health = 80
        }
        super.init()

        let rect = CGRect(
            x: -def.size.width / 2,
            y: -def.size.height / 2,
            width: def.size.width,
            height: def.size.height
        )
        self.path = CGPath(rect: rect, transform: nil)

        switch def.type {
        case .wood:
            fillColor = UIColor(red: 0.65, green: 0.43, blue: 0.20, alpha: 1)
            strokeColor = UIColor(red: 0.45, green: 0.28, blue: 0.10, alpha: 1)
        case .stone:
            fillColor = UIColor(red: 0.55, green: 0.55, blue: 0.55, alpha: 1)
            strokeColor = UIColor(red: 0.35, green: 0.35, blue: 0.35, alpha: 1)
        }
        lineWidth = 2
        position = def.position
        zRotation = def.rotation
        name = "block"

        setupPhysics(size: def.size)
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    private func setupPhysics(size: CGSize) {
        let body = SKPhysicsBody(rectangleOf: size)
        body.isDynamic = true
        switch blockType {
        case .wood:
            body.density = 1.0
            body.restitution = 0.3
            body.friction = 0.4
        case .stone:
            body.density = 2.0
            body.restitution = 0.1
            body.friction = 0.6
        }
        body.linearDamping = 0.3
        body.angularDamping = 0.5
        body.categoryBitMask = PhysicsCategory.block
        body.contactTestBitMask = PhysicsCategory.bird | PhysicsCategory.pig | PhysicsCategory.block
        body.collisionBitMask = PhysicsCategory.bird | PhysicsCategory.pig | PhysicsCategory.block | PhysicsCategory.ground
        physicsBody = body
    }

    func applyDamage(_ damage: CGFloat) {
        health -= damage
        let ratio = max(0, health / (blockType == .wood ? 30 : 80))
        alpha = 0.3 + 0.7 * ratio
        if health <= 0 {
            removeFromParent()
        }
    }
}
