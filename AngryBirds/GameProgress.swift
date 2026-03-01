import Foundation

struct GameProgress {
    private static let key = "highestUnlockedLevel"

    static var highestUnlockedLevel: Int {
        UserDefaults.standard.integer(forKey: key)
    }

    static func unlockNext(after levelIndex: Int) {
        let next = levelIndex + 1
        guard next < Levels.all.count else { return }
        let current = UserDefaults.standard.integer(forKey: key)
        if next > current {
            UserDefaults.standard.set(next, forKey: key)
        }
    }

    static func isUnlocked(_ levelIndex: Int) -> Bool {
        levelIndex <= UserDefaults.standard.integer(forKey: key)
    }
}
