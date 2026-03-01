# 🐦 Angry Birds — Built from Scratch in Swift + SpriteKit

> A fully playable physics-based puzzle game for iOS, written entirely in Swift using SpriteKit — **no game engines, no assets, no Xcode templates**. Every pixel drawn programmatically.

[![Swift](https://img.shields.io/badge/Swift-5.0-orange?logo=swift)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS%2018%2B-blue?logo=apple)](https://developer.apple.com)
[![Framework](https://img.shields.io/badge/Framework-SpriteKit-purple)](https://developer.apple.com/spritekit/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## 🎮 What Is This?

This is a **fully playable Angry Birds-style game** built in a single coding session using Claude AI as a coding partner. No pre-made sprites, no Unity, no game engine — just raw Swift, SpriteKit physics, and `SKShapeNode` drawn geometry.

Pull back the slingshot. Launch birds. Demolish pig fortresses. 30 levels across 6 unique worlds.

---

## ✨ Features

### Gameplay
- 🪃 **Slingshot physics** — drag to aim, release to launch with accurate trajectory preview
- 🐷 **Health system** — pigs take damage from birds, blocks, and fall damage with a live health bar
- 🧱 **Two block materials** — wood (lighter, weaker) and stone (heavier, tougher)
- 💥 **Particle death effects** — pigs explode into green particles on defeat
- 🏆 **Score system** — points for pig kills, block damage, and leftover birds

### Birds
- 🔴 **Red Bird** — standard, reliable
- 🟡 **Yellow Speed Bird** — tap mid-flight to triple horizontal speed (classic ability)

### Levels & Worlds
- 📦 **30 hand-crafted levels** with increasing difficulty
- 🌍 **6 themed worlds** — each with a unique environment and visual style:
  | World | Theme | Levels |
  |-------|-------|--------|
  | 🌿 Grassland | Rolling hills, white clouds | 1–5 |
  | 🏜️ Desert | Sandy dunes, blazing sun | 6–10 |
  | 🌴 Jungle | Dark canopy, tall trees | 11–15 |
  | 🌊 Ocean | Sandy shores, wave crests | 16–20 |
  | ❄️ Snow | Blizzard flakes, icy ground | 21–25 |
  | 🚀 Space | Stars, asteroid bases | 26–30 |

### UI & UX
- 📱 **Level select screen** — scrollable grid of 30 levels, color-coded by world, locked/unlocked state
- 🔒 **Progression system** — complete a level to unlock the next (persisted via UserDefaults)
- ⏸️ **Pause menu** — resume or jump to level select mid-game
- 📷 **Camera panning** — follows the bird in flight, swipe to look ahead
- 🎯 **Trajectory preview** — physics-accurate dotted arc while pulling back
- 🐷 **Pig counter HUD** — live pig count and bird queue display

---

## 🛠️ Tech Stack

| Technology | Role |
|-----------|------|
| **Swift 5** | Language |
| **SpriteKit** | 2D rendering + physics engine |
| **SwiftUI** | App entry point (`SpriteView`) |
| **SKPhysicsBody** | Rigid body collision, impulse, damping |
| **SKCameraNode** | Scrollable level camera + HUD anchoring |
| **UserDefaults** | Level progress persistence |
| **CoreGraphics** | App icon generation |

**Zero external dependencies. Zero image assets. Everything is drawn with `SKShapeNode` and `CGMutablePath`.**

---

## 🏗️ Architecture

```
AngryBirds/
├── AngryBirdsApp.swift       # @main SwiftUI entry
├── ContentView.swift         # SpriteView wrapper
├── PhysicsCategories.swift   # Bitmask constants
├── LevelData.swift           # 30 level definitions + LevelTheme enum
├── LevelLoader.swift         # Spawns level content + themed backgrounds
├── LevelSelectScene.swift    # Scrollable level selection grid (SKScene)
├── GameScene.swift           # Main game loop, input, win/lose logic
├── Bird.swift                # BirdNode + SpeedBird subclass
├── Pig.swift                 # PigNode with health bar + damage
├── Block.swift               # BlockNode (wood/stone)
├── Slingshot.swift           # Drag mechanics + trajectory simulation
├── GameCamera.swift          # Camera follow + pan
├── HUD.swift                 # Score, bird queue, pause/result overlays
└── GameProgress.swift        # UserDefaults level unlock persistence
```

---

## 🚀 Build & Run

**Requirements:** Xcode 16+, iOS 18+ simulator or device

```bash
git clone https://github.com/haohlin/AngryBirds-iOS.git
cd AngryBirds-iOS
open AngryBirds.xcodeproj
```

Then press **⌘R** in Xcode.

**Or build from terminal:**
```bash
xcodebuild -project AngryBirds.xcodeproj \
  -scheme AngryBirds \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  build
```

---

## 🎯 Physics Design

The trajectory preview is a step-by-step physics simulation that mirrors SpriteKit's internal engine exactly:

- Reads `gravity` live from `physicsWorld.gravity.dy`
- Reads `linearDamping` and `mass` from the bird's actual `SKPhysicsBody`
- Converts the launch impulse to velocity (`Δv = impulse / mass`) to match `applyImpulse` behavior
- Simulates at 60 fps tick rate — dots land exactly where the bird will fly

---

## 🤖 How This Was Built

This project was built entirely through **natural language conversation with Claude** (Anthropic's AI). No manual file browsing, no Stack Overflow — just describing what I wanted and iterating on the result.

The entire game — physics, UI, 30 levels, theming, scrolling, progression — was written from scratch in a single session. The project file (`project.pbxproj`) was hand-crafted without ever opening Xcode's GUI.

**Keywords for search:** swift spritekit game, ios physics game open source, angry birds swift clone, spritekit tutorial game, ios 2d game no assets, swift game from scratch, claude ai game development, spritekit physics puzzle game, ios game github swift, swiftui spritekit game example

---

## 📄 License

MIT — use it, fork it, learn from it.
