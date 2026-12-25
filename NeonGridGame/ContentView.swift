//
//  ContentView.swift
//  NeonGrid
//
//  Main Game View with AdMob Integration
//

import SwiftUI
import UIKit
import AVFoundation
import CoreHaptics
import GoogleMobileAds

// =====================================================
// MARK: - Main Game View with Ads
// =====================================================

struct ContentView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("TestMode") private var testMode: Bool = false  // Mode test désactivé
    @AppStorage("CrossMode") private var crossMode: Bool = false
    @AppStorage("MusicEnabled") private var musicEnabled: Bool = true
    @AppStorage("HighScoresData") private var highScoresData: String = "[]"
    @AppStorage("MaxLevelReached") private var maxLevelReached: Int = 1
    @AppStorage("Language") private var language: String = "en"
    @AppStorage("HideTutorial") private var hideTutorial: Bool = false
    @AppStorage("SavedGameProgress") private var savedGameProgressData: String = ""

    var startingLevel: Int = 1
    var savedProgress: GameProgress? = nil
    var lang: Language { Language(rawValue: language) ?? .english }

    private var loadFromSave: Bool { savedProgress != nil }

    @State private var score = 0
    @State private var lives = 3
    @State private var level = 1
    @State private var levelScore = 0
    @State private var casesToTapRemaining = 30

    @State private var gameOver = false
    @State private var isPaused = false
    @State private var isFrozen = false
    @State private var freezeSecondsLeft = 0
    @State private var levelTimeRemaining = 60
    @State private var showLevelUpFlash = false
    @State private var showVictory = false
    @State private var showTutorial = false
    @State private var showLevelCompletion = false
    @State private var justSaved = false
    @State private var shouldClearOnExit = false

    @State private var cellStates: [Int: CellState] = [:]
    @State private var greenTimer: Timer?
    @State private var redTimer: Timer?
    @State private var specialTimer: Timer?
    @State private var freezeTimer: Timer?
    @State private var patternTimer: Timer?
    @State private var levelTimer: Timer?

    @State private var movingPhaseA = 0
    @State private var movingPhaseB = 0

    @State private var currentGridSize = 4
    @State private var validPositions: Set<Int> = []

    // Reaction time tracking
    @State private var tapTimestamps: [Double] = []
    @State private var averageReactionTime: Double = 0.0
    @State private var levelStartTime: Double = 0.0

    // 🎯 NEW: Ad tracking
    @State private var hasShownStartAd = false
    @State private var hasBootstrapped = false

    private var levelDuration: Int { testMode ? 10 : 60 }
    private var minVisibleGreens: Int {
        let gridSize = getGridSize(for: level)
        if testMode { return 2 }
        switch gridSize {
        case 4:  return 4
        case 5:  return 5
        case 6:  return 6
        case 7:  return 7
        case 8:  return 8
        case 10: return 10
        default: return 5
        }
    }
    private var casesToTap: Int { testMode ? 2 : 30 }

    private var minimumPointsRequired: Int {
        switch level {
        case 1...3:    return 3
        case 4...6:    return 4
        case 7...10:   return 5
        case 11...15:  return 6
        case 16...20:  return 7
        case 21...25:  return 8
        case 26...30:  return 9
        case 31...35:  return 10
        case 36...40:  return 11
        case 41...45:  return 12
        case 46...50:  return 13
        case 51...55:  return 14
        case 56...60:  return 15
        case 61...65:  return 16
        case 66...70:  return 17
        case 71...75:  return 18
        case 76...80:  return 19
        case 81...85:  return 20
        case 86...90:  return 21
        case 91...95:  return 22
        case 96...100: return 23
        default:       return 25
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.black, Color.cyan.opacity(0.25)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()

            if gameOver { gameOverView }
            else if showVictory { victoryView }
            else if showLevelCompletion { levelCompletionView }
            else {
                VStack(spacing: 8) {
                    headerView
                    statusIndicators

                    GeometryReader { geo in
                        let side = min(geo.size.width, geo.size.height * 0.75)

                        VStack {
                            HStack {
                                Button {
                                    musicEnabled.toggle()
                                    Haptics.tapLight()
                                    if musicEnabled {
                                        SoundManager.shared.playBackgroundMusic(volume: 0.25)
                                    } else {
                                        SoundManager.shared.stopBackgroundMusic()
                                    }
                                } label: {
                                    Image(systemName: musicEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(musicEnabled ? .cyan.opacity(0.6) : .gray.opacity(0.5))
                                        .padding(8)
                                }

                                Spacer()

                                Button {
                                    Haptics.tapMedium()
                                    togglePause()
                                } label: {
                                    Image(systemName: isPaused ? "play.circle.fill" : "pause.circle.fill")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.cyan)
                                }
                            }
                            .padding(.horizontal, 16)

                            Spacer(minLength: 6)

                            MorphGridView(
                                level: level,
                                validPositions: validPositions,
                                cellStates: cellStates,
                                onTap: { handleCellTap(position: $0) },
                                crossMode: crossMode
                            )
                            .frame(width: side, height: side)
                            .cornerRadius(16)
                            .shadow(color: .cyan.opacity(0.5), radius: 12)

                            Spacer(minLength: 8)

                            // 🎯 BANNER AD - Always visible during gameplay
                            BannerAdView()
                                .frame(height: 50)
                                .background(Color.black.opacity(0.3))
                                .cornerRadius(8)
                                .padding(.horizontal, 8)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }

            if isPaused { pauseOverlay }
            if showTutorial { tutorialOverlay }
            if showLevelUpFlash {
                Color.white.opacity(0.8)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .animation(.easeOut(duration: 0.5), value: showLevelUpFlash)
            }
        }
        .navigationTitle("Neon Grid")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    Haptics.tapLight()
                    invalidateAllTimers()
                    dismiss()
                } label: {
                    Label("Menu", systemImage: "chevron.left").foregroundColor(.cyan)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Group {
                    if testMode {
                        Text("TEST").foregroundColor(.yellow).font(.caption).shadow(color: .yellow, radius: 5)
                    }
                }
            }
        }
        .onAppear {
            if !hasBootstrapped {
                hasBootstrapped = true
                bootstrap()
            }
        }
        .onDisappear {
            invalidateAllTimers()
            SoundManager.shared.stopBackgroundMusic()

            // Clear saved progress in these cases:
            // 1. Game over or victory (shouldClearOnExit flag)
            // 2. Progressed beyond saved level (but not if we just saved)
            if shouldClearOnExit {
                clearSavedProgress()
            } else if !justSaved, let progress = savedProgress, level > progress.level {
                clearSavedProgress()
            }
        }
    }

    // MARK: - Lifecycle

    func bootstrap() {
        // Load saved progress if resuming
        if let progress = savedProgress {
            score = progress.score
            lives = progress.lives
            level = progress.level
            levelScore = progress.levelScore
            casesToTapRemaining = progress.casesToTapRemaining
            levelTimeRemaining = progress.levelTimeRemaining

            // Setup with saved progress
            setupForLevel(isLoadingFromSave: true)

            // Don't clear saved progress here - will be cleared in onDisappear
        } else {
            level = startingLevel
            setupForLevel(isLoadingFromSave: false)
        }

        // 🎯 INTERSTITIAL AD - Show at game start (only once per session)
        // BUT: Don't show ad when resuming a saved game (better UX)
        if !hasShownStartAd && !loadFromSave {
            hasShownStartAd = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showInterstitialAd {
                    // After ad, either show tutorial or start game
                    if self.startingLevel == 1 && !self.hideTutorial {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            self.showTutorial = true
                            self.isPaused = true
                        }
                    } else {
                        self.startTimersForLevel()
                    }
                }
            }
        } else {
            // No ad to show (or resuming saved game)
            if startingLevel == 1 && !hideTutorial && !loadFromSave {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    showTutorial = true
                    isPaused = true
                }
            } else {
                startTimersForLevel()
            }
        }

        if musicEnabled {
            SoundManager.shared.playBackgroundMusic(volume: 0.25)
        }
    }

    func setupForLevel(isLoadingFromSave: Bool = false) {
        invalidateAllTimers()

        currentGridSize = getGridSize(for: level)
        gridColumns = currentGridSize
        gridRows = currentGridSize

        if !isLoadingFromSave {
            if level == startingLevel {
                if startingLevel == 1 {
                    score = 0
                    lives = 3
                    cellStates = [:]
                    levelScore = 0
                    tapTimestamps = []
                    averageReactionTime = 0.0
                } else {
                    lives = 3
                    cellStates = [:]
                    tapTimestamps = []
                    averageReactionTime = 0.0
                }
            }

            lives = max(lives, 1)

            casesToTapRemaining = casesToTap
            levelTimeRemaining = levelDuration
        } else {
            // When loading from save, preserve the loaded values
            lives = max(lives, 1)
        }
        gameOver = false
        showVictory = false
        isPaused = false
        isFrozen = false
        freezeSecondsLeft = 0
        movingPhaseA = 0
        movingPhaseB = 0
        levelStartTime = Date().timeIntervalSince1970

        validPositions = computeValidPositions(for: level, isCrossMode: crossMode)
        cellStates = cellStates.filter { validPositions.contains($0.key) }
    }

    func startTimersForLevel() {
        startGreenSpawner()
        startRedSpawner()
        startSpecialSpawner()
        startLevelTimer()
        if level >= 5 { startPatternTimer() }
    }

    func startLevelTimer() {
        levelTimer?.invalidate()
        levelTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard !isPaused && !gameOver && !showVictory else { return }
            guard !isFrozen else { return }

            if levelTimeRemaining > 0 {
                levelTimeRemaining -= 1
            }

            if casesToTapRemaining <= 0 {
                casesToTapRemaining = 0
                progressToNextLevel()
                return
            }

            if levelTimeRemaining <= 0 {
                levelTimeRemaining = 0
                SoundManager.shared.play(.error)
                Haptics.error()
                endGame()
            }
        }
    }

    func invalidateAllTimers() {
        greenTimer?.invalidate(); greenTimer = nil
        redTimer?.invalidate(); redTimer = nil
        specialTimer?.invalidate(); specialTimer = nil
        freezeTimer?.invalidate(); freezeTimer = nil
        patternTimer?.invalidate(); patternTimer = nil
        levelTimer?.invalidate(); levelTimer = nil
    }

    func togglePause() {
        isPaused.toggle()
        if isPaused {
            SoundManager.shared.pauseBackgroundMusic()
        } else {
            SoundManager.shared.resumeBackgroundMusic()
        }
    }

    func shouldSpawn() -> Bool { !isPaused && !isFrozen && !gameOver && !showVictory }

    // MARK: - 🎯 Ad Integration

    func showInterstitialAd(completion: (() -> Void)? = nil) {
        if let rootVC = UIApplication.shared.rootViewController {
            AdMobManager.shared.showInterstitial(from: rootVC) {
                completion?()
            }
        } else {
            completion?()
        }
    }

    // MARK: - Spawners

    func startGreenSpawner() {
        greenTimer?.invalidate()
        let interval = testMode ? 0.6 : max(0.8, 2.0 - Double(level) * 0.2)

        greenTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            guard shouldSpawn() else { return }

            let visible = cellStates.values.filter { $0 == .green || $0 == .violet }.count
            if visible < minVisibleGreens {
                spawnGreens(upTo: minVisibleGreens - visible)
            }

            for (pos, state) in cellStates where validPositions.contains(pos) && (state == .green || state == .violet) {
                if Int.random(in: 0...100) < 5 {
                    DispatchQueue.main.async { cellStates[pos] = .empty }
                }
            }
        }
    }

    func spawnGreens(upTo count: Int) {
        let empties = validPositions.filter { cellStates[$0] == nil || cellStates[$0] == .empty }
        var emptiesArray = Array(empties)
        emptiesArray.shuffle()

        for i in 0..<min(count, emptiesArray.count) {
            let pos = emptiesArray[i]
            DispatchQueue.main.async {
                cellStates[pos] = (Int.random(in: 0..<100) < 25) ? .violet : .green
            }
        }
    }

    func startRedSpawner() {
        redTimer?.invalidate()

        let interval: Double = {
            switch level {
            case 1...10:    return testMode ? 2.0 : 4.0
            case 11...20:   return testMode ? 1.5 : 3.0
            case 21...30:   return testMode ? 1.2 : 2.5
            case 31...40:   return testMode ? 1.0 : 2.0
            case 41...50:   return testMode ? 0.9 : 1.8
            case 51...60:   return testMode ? 0.8 : 1.6
            default:        return testMode ? 0.7 : 1.5
            }
        }()

        redTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            guard shouldSpawn() else { return }

            let empties = validPositions.filter { cellStates[$0] == nil || cellStates[$0] == .empty }
            guard let pos = empties.randomElement() else { return }

            DispatchQueue.main.async { cellStates[pos] = .red }

            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                if !gameOver && cellStates[pos] == .red { cellStates[pos] = .empty }
            }
        }
    }

    func startSpecialSpawner() {
        specialTimer?.invalidate()
        let interval = testMode ? 4.0 : max(4.0, 8.0 - Double(level) * 0.2)

        specialTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            guard !isPaused && !gameOver && !showVictory else { return }

            let empties = validPositions.filter { cellStates[$0] == nil || cellStates[$0] == .empty }
            guard let pos = empties.randomElement() else { return }

            let r = Int.random(in: 0...100)

            DispatchQueue.main.async {
                if r < 15 {
                    cellStates[pos] = .heart
                } else if r < 25 {
                    cellStates[pos] = .freeze
                } else if level >= 3 && r < 35 {
                    cellStates[pos] = .explosion
                } else if r < 39 {
                    cellStates[pos] = .skull
                }
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                if let state = cellStates[pos],
                   (state == .heart || state == .freeze || state == .explosion || state == .skull) {
                    cellStates[pos] = .empty
                }
            }
        }
    }

    // MARK: - Moving Red Patterns

    func startPatternTimer() {
        patternTimer?.invalidate()
        let interval: Double = {
            switch level {
            case 5..<10:   return testMode ? 1.2 : 1.8
            case 10..<20:  return testMode ? 1.0 : 1.5
            case 20..<30:  return testMode ? 0.9 : 1.4
            case 30..<40:  return testMode ? 0.85 : 1.3
            case 40..<60:  return testMode ? 0.8 : 1.2
            case 60..<80:  return testMode ? 0.75 : 1.1
            default:       return testMode ? 0.8 : 1.2
            }
        }()
        patternTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            guard !isPaused && !isFrozen && !gameOver && !showVictory else { return }
            updateRedPattern()
        }
    }

    func updateRedPattern() {
        for (pos, state) in cellStates where state == .patternRed { cellStates[pos] = .empty }

        let availablePatterns = getAvailablePatternsForLevel()

        if let selectedPattern = availablePatterns.randomElement() {
            executePattern(selectedPattern)
        }

        movingPhaseA += 1
        movingPhaseB += 1
    }

    func getAvailablePatternsForLevel() -> [Int] {
        var patterns: [Int] = []

        if level >= 5 { patterns.append(1) }
        if level >= 10 { patterns.append(2) }
        if level >= 20 { patterns.append(3) }
        if level >= 30 { patterns.append(4) }
        if level >= 40 { patterns.append(5) }
        if level >= 60 { patterns.append(6) }
        if level >= 80 { patterns.append(7) }

        return patterns.isEmpty ? [1] : patterns
    }

    func executePattern(_ patternType: Int) {
        switch patternType {
        case 1: patternHorizontal()
        case 2: patternCross()
        case 3: patternDiagonal()
        case 4: patternDoubleLines()
        case 5: patternMovingSquare()
        case 6: patternSpiral()
        case 7: patternChaos()
        default: patternHorizontal()
        }
    }

    func setPattern(at pos: Int) {
        if validPositions.contains(pos) { cellStates[pos] = .patternRed }
    }

    func patternHorizontal() {
        let row = movingPhaseA % gridRows
        for c in 0..<gridColumns {
            setPattern(at: row * gridColumns + c)
        }
    }

    func patternCross() {
        let row = movingPhaseA % gridRows
        let col = movingPhaseB % gridColumns
        for i in 0..<gridColumns {
            setPattern(at: row * gridColumns + i)
        }
        for i in 0..<gridRows {
            setPattern(at: i * gridColumns + col)
        }
    }

    func patternDiagonal() {
        let step = movingPhaseA
        for i in 0..<gridColumns {
            let r = (i + step) % gridRows
            setPattern(at: r * gridColumns + i)
        }
    }

    func patternDoubleLines() {
        let rowA = movingPhaseA % gridRows
        let rowB = (rowA + 2) % gridRows
        for c in 0..<gridColumns {
            setPattern(at: rowA * gridColumns + c)
            setPattern(at: rowB * gridColumns + c)
        }
    }

    func patternMovingSquare() {
        let n = gridColumns
        let offset = movingPhaseA % max(1, (n / 2))
        for i in 0..<n {
            if offset < n {
                setPattern(at: offset * n + i)
                setPattern(at: (n - 1 - offset) * n + i)
                setPattern(at: i * n + offset)
                setPattern(at: i * n + (n - 1 - offset))
            }
        }
    }

    func patternSpiral() {
        let n = gridColumns
        var minR = 0, maxR = n - 1, minC = 0, maxC = n - 1

        while minR <= maxR && minC <= maxC {
            for c in minC...maxC { setPattern(at: minR * n + c) }
            minR += 1
            if minR <= maxR {
                for r in minR...maxR { setPattern(at: r * n + maxC) }
            }
            maxC -= 1
            if minR <= maxR {
                for c in stride(from: maxC, through: minC, by: -1) { setPattern(at: maxR * n + c) }
                maxR -= 1
            }
            if minC <= maxC {
                for r in stride(from: maxR, through: minR, by: -1) { setPattern(at: r * n + minC) }
                minC += 1
            }
        }
    }

    func patternChaos() {
        let total = Int.random(in: 5...15)
        let maxIndex = gridColumns * gridRows

        for _ in 0..<total {
            let pos = Int.random(in: 0..<maxIndex)
            setPattern(at: pos)
        }
    }

    // MARK: - Taps

    func handleCellTap(position: Int) {
        guard !isPaused, validPositions.contains(position),
              let state = cellStates[position], state != .empty else { return }

        let currentTime = Date().timeIntervalSince1970
        let reactionTime = (currentTime - levelStartTime) * 1000
        tapTimestamps.append(reactionTime)
        updateAverageReactionTime()

        switch state {
        case .green:
            score += 1
            levelScore += 1
            casesToTapRemaining -= 1
            SoundManager.shared.play(.tap); Haptics.success()
            cellStates[position] = .empty

            if casesToTapRemaining <= 0 {
                casesToTapRemaining = 0
                progressToNextLevel()
            }

        case .violet:
            SoundManager.shared.play(.tap); Haptics.tapLight()
            cellStates[position] = .green

        case .red, .patternRed:
            SoundManager.shared.play(.error); Haptics.error()
            lives -= 1
            lives = max(lives, 0)
            cellStates[position] = .empty
            if lives <= 0 { endGame() }

        case .heart:
            SoundManager.shared.play(.heart); Haptics.success()
            lives = min(lives + 1, maxLives)
            cellStates[position] = .empty

        case .freeze:
            SoundManager.shared.play(.freeze); Haptics.tapMedium()
            activateFreeze(seconds: 4)
            cellStates[position] = .empty

        case .explosion:
            guard level >= 3 else { return }
            SoundManager.shared.play(.explosion); Haptics.tapHeavy()
            activateExplosion()
            cellStates[position] = .empty

        case .skull:
            SoundManager.shared.play(.skull); Haptics.error()
            endGame()

        default: break
        }
    }

    func updateAverageReactionTime() {
        guard !tapTimestamps.isEmpty else { return }
        averageReactionTime = tapTimestamps.reduce(0, +) / Double(tapTimestamps.count)
    }

    func activateFreeze(seconds: Int) {
        isFrozen = true
        freezeSecondsLeft = seconds
        freezeTimer?.invalidate()
        freezeTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { t in
            if freezeSecondsLeft > 0 { freezeSecondsLeft -= 1 }
            if freezeSecondsLeft <= 0 { t.invalidate(); isFrozen = false }
        }
    }

    func activateExplosion() {
        for (pos, state) in cellStates where (state == .red || state == .patternRed) && validPositions.contains(pos) {
            cellStates[pos] = .empty
        }
    }

    func progressToNextLevel() {
        if level + 1 > maxLevelReached {
            maxLevelReached = level + 1
        }

        if level == 60 {
            triggerVictory()
            return
        }

        invalidateAllTimers()

        // 🎯 INTERSTITIAL AD - Show at levels 5, 10, 15, 20, etc. (absolute levels)
        let nextLevel = level + 1
        if nextLevel % 5 == 0 {
            showInterstitialAd {
                self.showLevelCompletion = true
            }
        } else {
            showLevelCompletion = true
        }
    }

    func nextLevel() {
        level += 1
        setupForLevel()
        startTimersForLevel()
    }

    // MARK: - Save/Load Progress

    func saveProgress() {
        let progress = GameProgress(
            score: score,
            lives: lives,
            level: level + 1, // Save the next level
            levelScore: 0,
            casesToTapRemaining: casesToTap,
            levelTimeRemaining: levelDuration
        )

        if let encoded = try? JSONEncoder().encode(progress),
           let jsonString = String(data: encoded, encoding: .utf8) {
            savedGameProgressData = jsonString
        }
    }

    func loadProgress() -> GameProgress? {
        guard !savedGameProgressData.isEmpty,
              let data = savedGameProgressData.data(using: .utf8),
              let progress = try? JSONDecoder().decode(GameProgress.self, from: data) else {
            return nil
        }
        return progress
    }

    func clearSavedProgress() {
        savedGameProgressData = ""
    }

    func endGame() {
        invalidateAllTimers()
        SoundManager.shared.play(.skull)
        Haptics.error()
        gameOver = true

        // Mark to clear saved progress on exit (not immediately to avoid navigation issues)
        shouldClearOnExit = true

        saveHighScore()
        SoundManager.shared.stopBackgroundMusic()
    }

    func saveHighScore() {
        var scores = highScores
        scores.append(HighScore(score: score, level: level, reactionTime: averageReactionTime))
        scores.sort { $0.score > $1.score }
        if scores.count > 5 {
            scores = Array(scores.prefix(5))
        }

        if let encoded = try? JSONEncoder().encode(scores),
           let jsonString = String(data: encoded, encoding: .utf8) {
            highScoresData = jsonString
        }
    }

    var highScores: [HighScore] {
        if let data = highScoresData.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([HighScore].self, from: data) {
            return decoded
        }
        return []
    }

    func triggerVictory() {
        invalidateAllTimers()
        SoundManager.shared.play(.heart)

        // Mark to clear saved progress on exit (not immediately to avoid navigation issues)
        shouldClearOnExit = true

        saveHighScore()
        SoundManager.shared.stopBackgroundMusic()

        showLevelUpFlash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            showLevelUpFlash = false
            showVictory = true
        }
    }

    // MARK: - Subviews

    private var headerView: some View {
        HStack {
            HStack(spacing: 5) {
                ForEach(0..<max(lives, 0), id: \.self) { _ in Text("❤️").font(.system(size: 22)) }
            }
            Spacer()
            VStack(spacing: 2) {
                Text("\(LocalizedStrings.get("level", lang: lang)) \(level)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan, radius: 10)
                Text("⏱️ \(levelTimeRemaining)s")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(levelTimeRemaining <= 10 ? .red : .cyan)
            }
            Spacer()
            VStack(spacing: 2) {
                Text("\(LocalizedStrings.get("score", lang: lang)): \(score)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.cyan)
                HStack(spacing: 4) {
                    Text("\(casesToTap - casesToTapRemaining)/\(casesToTap)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(casesToTapRemaining <= 0 ? .green : .yellow)
                    if casesToTapRemaining <= 0 {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.system(size: 12))
                    }
                }
            }
        }
        .padding(.horizontal)
    }

    private var statusIndicators: some View {
        VStack(spacing: 4) {
            if isFrozen {
                Text("❄️ \(freezeSecondsLeft)s")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan, radius: 8)
            }
        }
    }

    private var gameOverView: some View {
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                Text("💀")
                    .font(.system(size: 44, weight: .bold))
                Text(LocalizedStrings.get("gameOver", lang: lang))
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan, radius: 10)
                Text("💀")
                    .font(.system(size: 44, weight: .bold))
            }
            Text("\(LocalizedStrings.get("score", lang: lang)): \(score)").font(.system(size: 26)).foregroundColor(.cyan)
            Text("\(LocalizedStrings.get("level", lang: lang)): \(level)").font(.system(size: 20)).foregroundColor(.cyan)

            HStack(spacing: 12) {
                Button {
                    Haptics.tapMedium()
                    level = 1
                    gameOver = false
                    hasShownStartAd = false
                    hasBootstrapped = false
                    setupForLevel()
                    bootstrap()
                } label: {
                    Label(LocalizedStrings.get("restart", lang: lang), systemImage: "arrow.clockwise")
                        .padding()
                        .background(Color.cyan.opacity(0.25))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button {
                    Haptics.tapLight()
                    invalidateAllTimers()
                    dismiss()
                } label: {
                    Label(LocalizedStrings.get("mainMenu", lang: lang), systemImage: "house.fill")
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding()
    }

    private var victoryView: some View {
        VStack(spacing: 20) {
            Text("🎉 \(LocalizedStrings.get("congrats", lang: lang)) 🎉")
                .font(.system(size: 40, weight: .heavy))
                .foregroundColor(.cyan)
                .shadow(color: .cyan, radius: 12)
            Text(LocalizedStrings.get("youFinished", lang: lang))
                .font(.title3)
                .foregroundColor(.white.opacity(0.9))
            Text("\(LocalizedStrings.get("finalScore", lang: lang)): \(score)")
                .font(.title2)
                .foregroundColor(.cyan)
            Button {
                Haptics.success()
                invalidateAllTimers()
                dismiss()
            } label: {
                Label(LocalizedStrings.get("backToMenu", lang: lang), systemImage: "house.fill")
                    .padding()
                    .background(Color.cyan.opacity(0.25))
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
        .background(Color.black.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 14) {
                Text(LocalizedStrings.get("paused", lang: lang))
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(.cyan)
                Button {
                    Haptics.tapLight()
                    togglePause()
                } label: {
                    Label(LocalizedStrings.get("resume", lang: lang), systemImage: "play.fill")
                        .padding()
                        .frame(maxWidth: 260)
                        .background(Color.cyan.opacity(0.25))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                Button {
                    Haptics.tapMedium()
                    level = 1
                    gameOver = false
                    hasShownStartAd = false
                    hasBootstrapped = false
                    setupForLevel()
                    startTimersForLevel()
                    isPaused = false
                    if musicEnabled {
                        SoundManager.shared.playBackgroundMusic(volume: 0.25)
                    }
                } label: {
                    Label(LocalizedStrings.get("restart", lang: lang), systemImage: "arrow.clockwise")
                        .padding()
                        .frame(maxWidth: 260)
                        .background(Color.white.opacity(0.08))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                Button {
                    Haptics.tapLight()
                    invalidateAllTimers()
                    dismiss()
                } label: {
                    Label(LocalizedStrings.get("mainMenu", lang: lang), systemImage: "house.fill")
                        .padding()
                        .frame(maxWidth: 260)
                        .background(Color.white.opacity(0.08))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(24)
            .background(Color.black.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.cyan.opacity(0.4), lineWidth: 1))
        }
    }

    private var tutorialOverlay: some View {
        ZStack {
            Color.black.opacity(0.8).ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button {
                        Haptics.tapLight()
                        invalidateAllTimers()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.cyan)
                    }
                    .padding()
                }

                TutorialModalView()

                Spacer()

                Button {
                    Haptics.tapMedium()
                    showTutorial = false
                    isPaused = false
                    levelStartTime = Date().timeIntervalSince1970
                    startTimersForLevel()
                } label: {
                    Label(LocalizedStrings.get("play", lang: lang), systemImage: "play.fill")
                        .font(.system(size: 18, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.cyan.opacity(0.25))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding()
            }
        }
    }

    private var levelCompletionView: some View {
        ZStack {
            Color.black.opacity(0.75).ignoresSafeArea()

            VStack(spacing: 30) {
                Text("🎉")
                    .font(.system(size: 64))

                Text(LocalizedStrings.get("levelComplete", lang: lang))
                    .font(.system(size: 36, weight: .heavy))
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan, radius: 12)

                VStack(spacing: 8) {
                    Text("\(LocalizedStrings.get("level", lang: lang)) \(level)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)

                    Text("\(LocalizedStrings.get("score", lang: lang)): \(score)")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.cyan)
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(spacing: 16) {
                    Button {
                        Haptics.tapMedium()
                        showLevelCompletion = false
                        nextLevel()
                    } label: {
                        Label(LocalizedStrings.get("continue", lang: lang), systemImage: "arrow.right.circle.fill")
                            .font(.system(size: 22, weight: .bold))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.cyan.opacity(0.25))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.cyan, lineWidth: 2))
                    }

                    Button {
                        Haptics.tapLight()
                        saveProgress()
                        justSaved = true
                        invalidateAllTimers()
                        dismiss()
                    } label: {
                        Label(LocalizedStrings.get("saveAndQuit", lang: lang), systemImage: "square.and.arrow.down.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.1))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.3), lineWidth: 1))
                    }
                }
                .padding(.horizontal)
            }
            .padding(24)
            .background(Color.black.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.cyan.opacity(0.4), lineWidth: 2))
            .padding()
        }
    }
}

// Continued in GridViews.swift...
