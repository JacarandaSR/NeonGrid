//
//  GameEngine.swift
//  NeonGrid
//
//  Game rules and state. A single clock drives every spawner, so pausing,
//  freezing and backgrounding all behave consistently.
//

import Foundation
import SwiftUI

enum CellState: Equatable, Hashable {
    case empty, green, violet, red, patternRed, heart, freeze, explosion, skull

    var isTarget: Bool { self == .green || self == .violet }
    var isHazard: Bool { self == .red || self == .patternRed }
    var isSpecial: Bool { self == .heart || self == .freeze || self == .explosion || self == .skull }
}

enum GameRules {
    static let finalLevel = 60
    static let tilesPerLevel = 30
    static let levelDuration = 60
    static let startingLives = 3
    static let maxLives = 5
    static let freezeDuration: Double = 4

    static func gridSize(for level: Int) -> Int {
        if level >= 51 { return 10 }
        return 4 + (level - 1) / 10
    }
}

final class GameEngine: ObservableObject {
    enum Phase: Equatable { case ready, playing, levelComplete, gameOver, victory }
    enum GameOverReason: Equatable { case timeUp, noLives, skull }

    // MARK: Published state

    @Published private(set) var phase: Phase = .ready
    @Published private(set) var score = 0
    @Published private(set) var lives = GameRules.startingLives
    @Published private(set) var level = 1
    @Published private(set) var tilesRemaining = GameRules.tilesPerLevel
    @Published private(set) var timeRemaining = GameRules.levelDuration
    @Published private(set) var freezeRemaining: Double = 0
    @Published private(set) var cells: [Int: CellState] = [:]
    @Published private(set) var gameOverReason: GameOverReason = .noLives
    @Published private(set) var isNewRecord = false
    @Published var isPaused = false

    var isFrozen: Bool { freezeRemaining > 0 }
    var gridSize: Int { GameRules.gridSize(for: level) }
    var tilesScored: Int { GameRules.tilesPerLevel - tilesRemaining }

    /// Average ms between a target appearing and being scored, over the whole run.
    var averageReactionTime: Double {
        reactionSamples.isEmpty ? 0 : reactionSamples.reduce(0, +) / Double(reactionSamples.count)
    }

    // MARK: Run configuration

    private(set) var startingLevel = 1
    private var scoreAtLevelStart = 0
    private var livesAtLevelStart = GameRules.startingLives

    // MARK: Clock

    private var clock: Timer?
    private var lastTick: Date?
    /// Seconds of unfrozen play in the current level; spawns and expiries use it.
    private var levelClock: Double = 0
    private var secondAccumulator: Double = 0
    private var greenAccumulator: Double = 0
    private var redAccumulator: Double = 0
    private var specialAccumulator: Double = 0
    private var patternAccumulator: Double = 0
    private var patternPhaseA = 0
    private var patternPhaseB = 0

    private var expiry: [Int: Double] = [:]
    private var spawnTime: [Int: Double] = [:]
    private var reactionSamples: [Double] = []

    deinit { clock?.invalidate() }

    // MARK: - Run lifecycle

    func startNewRun(at startLevel: Int) {
        startingLevel = max(1, min(startLevel, GameRules.finalLevel))
        score = 0
        lives = GameRules.startingLives
        reactionSamples = []
        isNewRecord = false
        prepareLevel(startingLevel)
    }

    func resume(from progress: GameProgress) {
        startingLevel = progress.level
        score = progress.score
        lives = max(1, min(progress.lives, GameRules.maxLives))
        reactionSamples = []
        isNewRecord = false
        prepareLevel(progress.level)
    }

    /// Restarts the run from the level it began at.
    func restartRun() {
        startNewRun(at: startingLevel)
    }

    /// Sets up the board; call `begin()` to start the clock.
    private func prepareLevel(_ newLevel: Int) {
        stopClock()
        level = newLevel
        scoreAtLevelStart = score
        livesAtLevelStart = lives
        tilesRemaining = GameRules.tilesPerLevel
        timeRemaining = GameRules.levelDuration
        freezeRemaining = 0
        cells = [:]
        expiry = [:]
        spawnTime = [:]
        levelClock = 0
        secondAccumulator = 0
        greenAccumulator = greenInterval // first greens appear right away
        redAccumulator = 0
        specialAccumulator = 0
        patternAccumulator = 0
        patternPhaseA = 0
        patternPhaseB = 0
        isPaused = false
        phase = .ready
    }

    func begin() {
        guard phase == .ready else { return }
        phase = .playing
        startClock()
    }

    func advanceToNextLevel() {
        guard phase == .levelComplete else { return }
        prepareLevel(level + 1)
        begin()
    }

    func togglePause() {
        guard phase == .playing else { return }
        isPaused.toggle()
    }

    func pause() {
        if phase == .playing { isPaused = true }
    }

    func stop() {
        stopClock()
    }

    /// Snapshot to resume later: the start of the current level, or the next one after a clear.
    var progressSnapshot: GameProgress? {
        switch phase {
        case .ready, .playing:
            return GameProgress(score: scoreAtLevelStart, lives: livesAtLevelStart, level: level)
        case .levelComplete:
            return GameProgress(score: score, lives: lives, level: level + 1)
        case .gameOver, .victory:
            return nil
        }
    }

    // MARK: - Clock

    private func startClock() {
        stopClock()
        lastTick = Date()
        let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer, forMode: .common)
        clock = timer
    }

    private func stopClock() {
        clock?.invalidate()
        clock = nil
        lastTick = nil
    }

    private func tick() {
        let now = Date()
        // Clamp so a stall (backgrounding, ad, debugger) never skips seconds of play.
        let dt = min(now.timeIntervalSince(lastTick ?? now), 0.25)
        lastTick = now
        guard phase == .playing, !isPaused else { return }

        specialAccumulator += dt
        if specialAccumulator >= specialInterval {
            specialAccumulator = 0
            spawnSpecial()
        }

        if isFrozen {
            freezeRemaining = max(0, freezeRemaining - dt)
            return
        }

        levelClock += dt

        secondAccumulator += dt
        if secondAccumulator >= 1 {
            secondAccumulator -= 1
            timeRemaining = max(0, timeRemaining - 1)
            if timeRemaining == 0 {
                endGame(.timeUp)
                return
            }
        }

        greenAccumulator += dt
        if greenAccumulator >= greenInterval {
            greenAccumulator = 0
            refillTargets()
        }

        redAccumulator += dt
        if redAccumulator >= redInterval {
            redAccumulator = 0
            spawnRed()
        }

        if level >= 5 {
            patternAccumulator += dt
            if patternAccumulator >= patternInterval {
                patternAccumulator = 0
                updatePattern()
            }
        }

        expireCells()
    }

    // MARK: - Difficulty

    private var greenInterval: Double { max(0.8, 2.0 - Double(level) * 0.2) }

    private var minVisibleTargets: Int { gridSize }

    private var redInterval: Double {
        switch level {
        case 1...10:  return 4.0
        case 11...20: return 3.0
        case 21...30: return 2.5
        case 31...40: return 2.0
        case 41...50: return 1.8
        default:      return 1.6
        }
    }

    private var specialInterval: Double { max(4.0, 8.0 - Double(level) * 0.2) }

    private var patternInterval: Double {
        switch level {
        case ..<10:  return 1.8
        case ..<20:  return 1.5
        case ..<30:  return 1.4
        case ..<40:  return 1.3
        default:     return 1.2
        }
    }

    // MARK: - Spawning

    private var emptyPositions: [Int] {
        (0..<(gridSize * gridSize)).filter { (cells[$0] ?? .empty) == .empty }
    }

    private func set(_ state: CellState, at pos: Int, lifetime: Double? = nil) {
        cells[pos] = state
        if let lifetime = lifetime {
            expiry[pos] = levelClock + lifetime
        } else {
            expiry[pos] = nil
        }
        if state.isTarget, spawnTime[pos] == nil {
            spawnTime[pos] = levelClock
        } else if !state.isTarget {
            spawnTime[pos] = nil
        }
    }

    private func clear(_ pos: Int) {
        cells[pos] = nil
        expiry[pos] = nil
        spawnTime[pos] = nil
    }

    private func refillTargets() {
        // Occasionally let an old target fade away so the board keeps moving.
        for (pos, state) in cells where state.isTarget {
            if let born = spawnTime[pos], levelClock - born > 3, Int.random(in: 0..<100) < 5 {
                clear(pos)
            }
        }
        let visible = cells.values.filter(\.isTarget).count
        let missing = minVisibleTargets - visible
        guard missing > 0 else { return }
        for pos in emptyPositions.shuffled().prefix(missing) {
            set(Int.random(in: 0..<100) < 25 ? .violet : .green, at: pos)
        }
    }

    private func spawnRed() {
        guard let pos = emptyPositions.randomElement() else { return }
        set(.red, at: pos, lifetime: 3)
    }

    private func spawnSpecial() {
        guard let pos = emptyPositions.randomElement() else { return }
        let roll = Int.random(in: 0..<100)
        let special: CellState?
        switch roll {
        case ..<15: special = lives < GameRules.maxLives ? .heart : nil
        case ..<25: special = isFrozen ? nil : .freeze
        case ..<35: special = level >= 3 ? .explosion : nil
        case ..<39: special = .skull
        default:    special = nil
        }
        if let special = special { set(special, at: pos, lifetime: 5) }
    }

    private func expireCells() {
        for (pos, deadline) in expiry where deadline <= levelClock {
            clear(pos)
        }
    }

    // MARK: - Moving patterns

    private func updatePattern() {
        for (pos, state) in cells where state == .patternRed { clear(pos) }

        var available = [1]
        if level >= 10 { available.append(2) }
        if level >= 20 { available.append(3) }
        if level >= 30 { available.append(4) }
        if level >= 40 { available.append(5) }
        if level >= 50 { available.append(6) }

        let n = gridSize
        var positions: [Int] = []
        switch available.randomElement() ?? 1 {
        case 2: // cross
            let row = patternPhaseA % n, col = patternPhaseB % n
            positions = (0..<n).map { row * n + $0 } + (0..<n).map { $0 * n + col }
        case 3: // diagonal
            positions = (0..<n).map { (($0 + patternPhaseA) % n) * n + $0 }
        case 4: // two lines
            let rowA = patternPhaseA % n, rowB = (rowA + 2) % n
            positions = (0..<n).flatMap { [rowA * n + $0, rowB * n + $0] }
        case 5: // shrinking square outline
            let offset = patternPhaseA % max(1, n / 2)
            let low = offset, high = n - 1 - offset
            for i in low...high {
                positions += [low * n + i, high * n + i, i * n + low, i * n + high]
            }
        case 6: // scattered
            positions = (0..<Int.random(in: n...(n * 2))).map { _ in Int.random(in: 0..<(n * n)) }
        default: // horizontal sweep
            let row = patternPhaseA % n
            positions = (0..<n).map { row * n + $0 }
        }

        // Patterns never overwrite targets or specials, so they can't erase progress.
        for pos in Set(positions) where (cells[pos] ?? .empty) == .empty {
            set(.patternRed, at: pos)
        }

        patternPhaseA += 1
        patternPhaseB += 2
    }

    // MARK: - Taps

    enum TapResult { case ignored, scored, primed, hurt, heart, freeze, explosion, skull }

    @discardableResult
    func tap(_ pos: Int) -> TapResult {
        guard phase == .playing, !isPaused, let state = cells[pos], state != .empty else { return .ignored }

        switch state {
        case .green:
            if let born = spawnTime[pos] {
                reactionSamples.append((levelClock - born) * 1000)
            }
            clear(pos)
            score += 1
            tilesRemaining = max(0, tilesRemaining - 1)
            SoundManager.shared.play(.tap)
            Haptics.tapLight()
            if tilesRemaining == 0 { completeLevel() }
            return .scored

        case .violet:
            cells[pos] = .green // keeps its spawn time: reaction is measured to the final tap
            SoundManager.shared.play(.tap)
            Haptics.tapLight()
            return .primed

        case .red, .patternRed:
            clear(pos)
            lives = max(0, lives - 1)
            SoundManager.shared.play(.error)
            Haptics.error()
            if lives == 0 { endGame(.noLives) }
            return .hurt

        case .heart:
            clear(pos)
            lives = min(lives + 1, GameRules.maxLives)
            SoundManager.shared.play(.heart)
            Haptics.success()
            return .heart

        case .freeze:
            clear(pos)
            freezeRemaining = GameRules.freezeDuration
            for (p, s) in cells where s == .patternRed { clear(p) }
            SoundManager.shared.play(.freeze)
            Haptics.tapMedium()
            return .freeze

        case .explosion:
            clear(pos)
            for (p, s) in cells where s.isHazard { clear(p) }
            SoundManager.shared.play(.explosion)
            Haptics.tapHeavy()
            return .explosion

        case .skull:
            clear(pos)
            endGame(.skull)
            return .skull

        case .empty:
            return .ignored
        }
    }

    // MARK: - End of level / game

    private func completeLevel() {
        stopClock()
        cells = [:]
        GameStore.unlock(level: level + 1)
        if level >= GameRules.finalLevel {
            phase = .victory
            isNewRecord = GameStore.recordHighScore(score: score, level: level, reactionTime: averageReactionTime)
            GameStore.clearSavedGame()
            SoundManager.shared.play(.heart)
            Haptics.success()
        } else {
            phase = .levelComplete
            Haptics.success()
        }
    }

    private func endGame(_ reason: GameOverReason) {
        stopClock()
        gameOverReason = reason
        phase = .gameOver
        isNewRecord = GameStore.recordHighScore(score: score, level: level, reactionTime: averageReactionTime)
        GameStore.clearSavedGame()
        SoundManager.shared.play(.skull)
        Haptics.error()
    }
}

// MARK: - App Store screenshots

extension GameEngine {
    /// Sets a frozen board for `ScreenshotMode`; the clock never starts.
    func applyScreenshotScene(_ scene: ScreenshotMode.Scene) {
        guard let level = scene.level else { return }
        stopClock()
        self.level = level
        isPaused = false
        freezeRemaining = 0
        let n = GameRules.gridSize(for: level)
        func at(_ row: Int, _ col: Int) -> Int { row * n + col }

        switch scene {
        case .game4:
            score = 107; lives = 3; tilesRemaining = 13; timeRemaining = 38
            cells = [at(0, 1): .green, at(1, 2): .green, at(2, 3): .green, at(2, 0): .violet,
                     at(3, 2): .red, at(0, 3): .heart]
            phase = .playing
        case .game6:
            score = 711; lives = 4; tilesRemaining = 9; timeRemaining = 24
            cells = [at(0, 0): .green, at(1, 4): .green, at(2, 2): .green, at(4, 1): .green, at(5, 5): .green,
                     at(0, 3): .violet, at(3, 5): .violet, at(1, 1): .red, at(3, 3): .red, at(5, 0): .red,
                     at(2, 5): .freeze, at(4, 3): .explosion]
            phase = .playing
        case .game10:
            score = 1644; lives = 2; tilesRemaining = 6; timeRemaining = 12
            var board: [Int: CellState] = [:]
            for i in 0..<n { board[at(i, i)] = .patternRed }       // moving diagonal
            for col in 0..<n where col != 6 { board[at(6, col)] = .patternRed } // moving row
            for (r, c) in [(0, 4), (1, 8), (2, 1), (3, 6), (4, 9), (5, 2), (7, 3), (8, 7), (9, 0), (9, 5)] {
                board[at(r, c)] = .green
            }
            for (r, c) in [(1, 5), (4, 0), (8, 4)] { board[at(r, c)] = .violet }
            board[at(2, 7)] = .red
            board[at(7, 8)] = .skull
            board[at(5, 7)] = .heart
            cells = board
            phase = .playing
        case .levelComplete:
            score = 300; lives = 3; tilesRemaining = 0; timeRemaining = 17
            reactionSamples = [512]
            cells = [at(0, 2): .green, at(1, 0): .red, at(3, 1): .violet]
            phase = .levelComplete
        case .menu, .highScores:
            break
        }
    }
}
