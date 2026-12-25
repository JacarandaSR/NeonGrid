//
//  Support.swift
//  NeonGrid
//
//  Persistence, audio, haptics and shared helpers.
//

import SwiftUI
import UIKit
import AVFoundation

// =====================================================
// MARK: - Storage keys
// =====================================================

enum StorageKey {
    static let highScores = "HighScoresData"
    static let maxLevelReached = "MaxLevelReached"
    static let savedGame = "SavedGameProgress"
    static let hideTutorial = "HideTutorial"
    static let crossMode = "CrossMode"
    static let musicEnabled = "MusicEnabled"
    static let soundEnabled = "SoundEnabled"
}

// =====================================================
// MARK: - Models
// =====================================================

struct HighScore: Codable, Identifiable {
    let id: UUID
    let score: Int
    let level: Int
    /// Average time (ms) between a tile appearing and being scored. 0 = unknown.
    let reactionTime: Double

    init(score: Int, level: Int, reactionTime: Double) {
        self.id = UUID()
        self.score = score
        self.level = level
        self.reactionTime = reactionTime
    }
}

/// Snapshot taken at the start of a level, so a resumed game restarts that level.
struct GameProgress: Codable {
    let score: Int
    let lives: Int
    let level: Int
    let levelScore: Int
    let casesToTapRemaining: Int
    let levelTimeRemaining: Int
    let saveDate: Date

    init(score: Int, lives: Int, level: Int) {
        self.score = score
        self.lives = lives
        self.level = level
        self.levelScore = 0
        self.casesToTapRemaining = GameRules.tilesPerLevel
        self.levelTimeRemaining = GameRules.levelDuration
        self.saveDate = Date()
    }
}

enum GameStore {
    private static var defaults: UserDefaults { .standard }

    // High scores
    static func highScores(from raw: String) -> [HighScore] {
        guard let data = raw.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([HighScore].self, from: data) else { return [] }
        return decoded
    }

    static var highScores: [HighScore] {
        highScores(from: defaults.string(forKey: StorageKey.highScores) ?? "[]")
    }

    /// Records a score and returns true when it is the new best.
    @discardableResult
    static func recordHighScore(score: Int, level: Int, reactionTime: Double) -> Bool {
        guard score > 0 else { return false }
        var scores = highScores
        let previousBest = scores.map(\.score).max() ?? 0
        scores.append(HighScore(score: score, level: level, reactionTime: reactionTime))
        scores.sort { $0.score > $1.score }
        scores = Array(scores.prefix(5))
        if let data = try? JSONEncoder().encode(scores), let json = String(data: data, encoding: .utf8) {
            defaults.set(json, forKey: StorageKey.highScores)
        }
        return score > previousBest
    }

    // Unlocked levels
    static func unlock(level: Int) {
        let current = defaults.integer(forKey: StorageKey.maxLevelReached)
        if level > current { defaults.set(level, forKey: StorageKey.maxLevelReached) }
    }

    // Saved game
    static func savedGame(from raw: String) -> GameProgress? {
        guard !raw.isEmpty, let data = raw.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(GameProgress.self, from: data)
    }

    static func save(_ progress: GameProgress) {
        if let data = try? JSONEncoder().encode(progress), let json = String(data: data, encoding: .utf8) {
            defaults.set(json, forKey: StorageKey.savedGame)
        }
    }

    static func clearSavedGame() {
        defaults.set("", forKey: StorageKey.savedGame)
    }

    static func resetAll() {
        defaults.set("[]", forKey: StorageKey.highScores)
        defaults.set(1, forKey: StorageKey.maxLevelReached)
        defaults.set(false, forKey: StorageKey.hideTutorial)
        clearSavedGame()
    }
}

// =====================================================
// MARK: - Sound
// =====================================================

final class SoundManager {
    static let shared = SoundManager()

    enum Sound: String, CaseIterable { case tap, error, heart, freeze, explosion, skull }

    /// A small pool per effect so rapid taps overlap instead of cutting each other off.
    private var pools: [Sound: [AVAudioPlayer]] = [:]
    private var nextIndex: [Sound: Int] = [:]
    private var musicPlayer: AVAudioPlayer?

    private init() {
        do {
            // Ambient: respects the silent switch and mixes with other audio.
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            #if DEBUG
            print("Audio session error: \(error)")
            #endif
        }
        preloadEffects()
    }

    private var soundEnabled: Bool {
        UserDefaults.standard.object(forKey: StorageKey.soundEnabled) as? Bool ?? true
    }

    private func url(for name: String, ext: String) -> URL? {
        Bundle.main.url(forResource: name, withExtension: ext)
            ?? Bundle.main.url(forResource: name, withExtension: ext, subdirectory: "Sounds")
    }

    private func preloadEffects() {
        for sound in Sound.allCases {
            guard let url = url(for: sound.rawValue, ext: "wav") else { continue }
            let players = (0..<3).compactMap { _ -> AVAudioPlayer? in
                let player = try? AVAudioPlayer(contentsOf: url)
                player?.prepareToPlay()
                return player
            }
            pools[sound] = players
        }
    }

    func play(_ sound: Sound) {
        guard soundEnabled, let pool = pools[sound], !pool.isEmpty else { return }
        let index = nextIndex[sound, default: 0]
        nextIndex[sound] = (index + 1) % pool.count
        let player = pool[index]
        player.currentTime = 0
        player.play()
    }

    func playBackgroundMusic(volume: Float = 0.25) {
        if let player = musicPlayer {
            player.volume = volume
            if !player.isPlaying { player.play() }
            return
        }
        guard let url = url(for: "background_music", ext: "mp3") ?? url(for: "background_music", ext: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.numberOfLoops = -1
        player.volume = volume
        player.prepareToPlay()
        player.play()
        musicPlayer = player
    }

    func stopBackgroundMusic() {
        musicPlayer?.stop()
        musicPlayer?.currentTime = 0
    }

    func pauseBackgroundMusic() { musicPlayer?.pause() }

    func resumeBackgroundMusic() { musicPlayer?.play() }
}

// =====================================================
// MARK: - Haptics
// =====================================================

enum Haptics {
    private static let notification = UINotificationFeedbackGenerator()
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let medium = UIImpactFeedbackGenerator(style: .medium)
    private static let heavy = UIImpactFeedbackGenerator(style: .heavy)

    static func success()   { notification.notificationOccurred(.success) }
    static func error()     { notification.notificationOccurred(.error) }
    static func warning()   { notification.notificationOccurred(.warning) }
    static func tapLight()  { light.impactOccurred() }
    static func tapMedium() { medium.impactOccurred() }
    static func tapHeavy()  { heavy.impactOccurred() }
}

// =====================================================
// MARK: - Visual helpers
// =====================================================

func levelNeonColor(for level: Int) -> Color {
    switch level {
    case 1...9:   return .green
    case 10...19: return .cyan
    case 20...29: return .pink
    case 30...39: return .yellow
    case 40...49: return .orange
    default:      return Color(red: 1.0, green: 0.2, blue: 0.8)
    }
}

struct NeonButtonStyle: ViewModifier {
    let color: Color
    var filled: Bool = false

    func body(content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: .infinity)
            .background(color.opacity(filled ? 0.25 : 0.1))
            .foregroundColor(filled ? .white : color)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(filled ? 1 : 0.35), lineWidth: filled ? 2 : 1))
    }
}

extension View {
    func neonButton(_ color: Color, filled: Bool = false) -> some View {
        modifier(NeonButtonStyle(color: color, filled: filled))
    }
}

extension UIApplication {
    var currentKeyWindow: UIWindow? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    /// The top-most presented view controller, to present ads and consent forms on.
    var topViewController: UIViewController? {
        var top = currentKeyWindow?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}
