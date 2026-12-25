//
//  ContentView.swift
//  NeonGrid
//
//  Game screen: HUD, board, overlays and ad placement.
//

import SwiftUI

/// How a game screen is opened from the menu.
struct GameLaunch: Identifiable {
    enum Mode {
        case new(level: Int)
        case resume(GameProgress)
    }

    let id = UUID()
    let mode: Mode
}

struct ContentView: View {
    let launch: GameLaunch
    let onExit: () -> Void

    @StateObject private var engine = GameEngine()
    @Environment(\.scenePhase) private var scenePhase

    @AppStorage(StorageKey.crossMode) private var crossMode = false
    @AppStorage(StorageKey.musicEnabled) private var musicEnabled = true
    @AppStorage(StorageKey.soundEnabled) private var soundEnabled = true
    @AppStorage(StorageKey.hideTutorial) private var hideTutorial = false
    @AppStorage(languageStorageKey) private var language = ""

    @State private var showTutorial = false
    @State private var hasStarted = false
    @State private var isShowingAd = false
    @State private var flashColor: Color?

    private var lang: Language { Language.from(language) }
    private func t(_ key: String) -> String { LocalizedStrings.get(key, lang: lang) }

    var body: some View {
        ZStack {
            LinearGradient(colors: [.black, levelNeonColor(for: engine.level).opacity(0.22)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 10) {
                topBar
                headerView
                statusLine
                GridBoardView(gridSize: engine.gridSize,
                              cells: engine.cells,
                              crossMode: crossMode,
                              onTap: handleTap)
                    .padding(.horizontal, 12)
                    .opacity(engine.phase == .playing || engine.phase == .ready ? 1 : 0.25)
                Spacer(minLength: 4)
                BannerAdView()
                    .padding(.bottom, 4)
            }

            if let color = flashColor {
                color.opacity(0.25).ignoresSafeArea().allowsHitTesting(false)
            }

            overlay
        }
        .statusBar(hidden: true)
        .onAppear(perform: startIfNeeded)
        .onDisappear {
            engine.stop()
            SoundManager.shared.stopBackgroundMusic()
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase != .active {
                engine.pause()
                saveSnapshot()
                SoundManager.shared.pauseBackgroundMusic()
            }
        }
        .onChange(of: engine.phase, perform: handlePhaseChange)
        .onChange(of: engine.isPaused) { paused in
            guard musicEnabled else { return }
            if paused { SoundManager.shared.pauseBackgroundMusic() } else { SoundManager.shared.resumeBackgroundMusic() }
        }
        .onChange(of: musicEnabled) { enabled in
            if enabled && engine.phase == .playing && !engine.isPaused {
                SoundManager.shared.playBackgroundMusic()
            } else if !enabled {
                SoundManager.shared.stopBackgroundMusic()
            }
        }
    }

    // MARK: - Flow

    private func startIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true

        if let scene = ScreenshotMode.scene {
            engine.applyScreenshotScene(scene)
            return
        }

        switch launch.mode {
        case .new(let level):
            engine.startNewRun(at: level)
        case .resume(let progress):
            engine.resume(from: progress)
            GameStore.clearSavedGame() // consumed; saved again if the player leaves mid-run
        }

        if case .new(level: 1) = launch.mode, !hideTutorial {
            showTutorial = true
        } else {
            beginLevel()
        }
    }

    private func beginLevel() {
        engine.begin()
        if musicEnabled { SoundManager.shared.playBackgroundMusic() }
    }

    private func handlePhaseChange(_ phase: GameEngine.Phase) {
        switch phase {
        case .levelComplete:
            // Interstitial between levels, every 5 levels (subject to the frequency cap).
            if (engine.level + 1) % 5 == 0 { showAd() }
        case .gameOver:
            SoundManager.shared.stopBackgroundMusic()
            showAd()
        case .victory:
            SoundManager.shared.stopBackgroundMusic()
        case .ready, .playing:
            break
        }
    }

    private func showAd() {
        isShowingAd = true
        AdMobManager.shared.showInterstitialIfReady {
            isShowingAd = false
        }
    }

    private func saveSnapshot() {
        // Nothing worth resuming at the very start of a fresh run.
        guard let snapshot = engine.progressSnapshot, snapshot.level > 1 || snapshot.score > 0 else { return }
        GameStore.save(snapshot)
    }

    private func leave(saving: Bool) {
        if saving { saveSnapshot() }
        engine.stop()
        SoundManager.shared.stopBackgroundMusic()
        onExit()
    }

    private func handleTap(_ pos: Int) {
        let result = engine.tap(pos)
        switch result {
        case .hurt: flash(.red)
        case .heart: flash(.pink)
        case .freeze: flash(.cyan)
        case .explosion: flash(.orange)
        default: break
        }
    }

    private func flash(_ color: Color) {
        flashColor = color
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeOut(duration: 0.2)) { flashColor = nil }
        }
    }

    // MARK: - HUD

    private var topBar: some View {
        HStack {
            Button {
                Haptics.tapLight()
                if engine.phase == .playing { engine.pause() } else { leave(saving: true) }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.cyan)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(t("mainMenu"))

            Spacer()

            Text("NEON GRID")
                .font(.system(size: 18, weight: .thin, design: .rounded))
                .tracking(4)
                .foregroundColor(.white.opacity(0.8))

            Spacer()

            Button {
                Haptics.tapMedium()
                engine.togglePause()
            } label: {
                Image(systemName: engine.isPaused ? "play.circle.fill" : "pause.circle.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.cyan)
                    .frame(width: 44, height: 44)
            }
            .disabled(engine.phase != .playing)
            .accessibilityLabel(t(engine.isPaused ? "resume" : "paused"))
        }
        .padding(.horizontal, 8)
    }

    private var headerView: some View {
        HStack(alignment: .top) {
            HStack(spacing: 3) {
                ForEach(0..<GameRules.maxLives, id: \.self) { index in
                    Image(systemName: index < engine.lives ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundColor(index < engine.lives ? .pink : .white.opacity(0.2))
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(engine.lives) / \(GameRules.maxLives)")
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 2) {
                Text("\(t("level")) \(engine.level)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(levelNeonColor(for: engine.level))
                    .shadow(color: levelNeonColor(for: engine.level), radius: 8)
                Text("\(engine.timeRemaining)s")
                    .font(.system(size: 22, weight: .heavy, design: .monospaced))
                    .foregroundColor(engine.isFrozen ? .cyan : (engine.timeRemaining <= 10 ? .red : .white))
            }

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(t("score")): \(engine.score)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.cyan)
                Text("\(engine.tilesScored)/\(GameRules.tilesPerLevel)")
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(.yellow)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal)
    }

    private var statusLine: some View {
        ZStack {
            ProgressView(value: Double(engine.tilesScored), total: Double(GameRules.tilesPerLevel))
                .tint(levelNeonColor(for: engine.level))
                .padding(.horizontal)
                .opacity(engine.isFrozen ? 0 : 1)
            if engine.isFrozen {
                Text("❄️ \(Int(engine.freezeRemaining.rounded(.up)))s")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan, radius: 8)
            }
        }
        .frame(height: 22)
    }

    // MARK: - Overlays

    @ViewBuilder
    private var overlay: some View {
        if showTutorial {
            tutorialOverlay
        } else {
            switch engine.phase {
            case .levelComplete where !isShowingAd: levelCompleteOverlay
            case .gameOver where !isShowingAd: gameOverOverlay
            case .victory: victoryOverlay
            case .playing where engine.isPaused: pauseOverlay
            default: EmptyView()
            }
        }
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: 18, content: content)
                .padding(24)
                .frame(maxWidth: 380)
                .background(Color.black.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.cyan.opacity(0.4), lineWidth: 1.5))
                .padding()
        }
        .transition(.opacity)
    }

    private var pauseOverlay: some View {
        card {
            Text(t("paused"))
                .font(.system(size: 30, weight: .heavy))
                .foregroundColor(.cyan)

            HStack(spacing: 12) {
                Toggle(isOn: $musicEnabled) { Label(t("music"), systemImage: "music.note") }
                Toggle(isOn: $soundEnabled) { Label(t("sounds"), systemImage: "speaker.wave.2.fill") }
            }
            .toggleStyle(.button)
            .tint(.cyan)

            Button {
                Haptics.tapLight()
                engine.togglePause()
            } label: {
                Label(t("resume"), systemImage: "play.fill").font(.headline).neonButton(.cyan, filled: true)
            }
            Button {
                Haptics.tapMedium()
                engine.restartRun()
                beginLevel()
            } label: {
                Label(t("restart"), systemImage: "arrow.clockwise").neonButton(.white)
            }
            Button {
                Haptics.tapLight()
                leave(saving: true)
            } label: {
                Label(t("mainMenu"), systemImage: "house.fill").neonButton(.white)
            }
            Text(t("progressAutoSaved"))
                .font(.footnote)
                .foregroundColor(.white.opacity(0.6))
        }
    }

    private var levelCompleteOverlay: some View {
        card {
            Text("🎉").font(.system(size: 56))
            Text(t("levelComplete"))
                .font(.system(size: 30, weight: .heavy))
                .foregroundColor(.cyan)
                .shadow(color: .cyan, radius: 10)
                .multilineTextAlignment(.center)
            VStack(spacing: 6) {
                Text("\(t("level")) \(engine.level)").font(.title3.bold()).foregroundColor(.white)
                Text("\(t("score")): \(engine.score)").foregroundColor(.cyan)
                if engine.averageReactionTime > 0 {
                    Text("\(t("reactionTime")): \(Int(engine.averageReactionTime)) ms")
                        .font(.footnote).foregroundColor(.white.opacity(0.7))
                }
            }
            if GameRules.gridSize(for: engine.level + 1) > engine.gridSize {
                Text(t("nextGrid")).font(.subheadline.bold()).foregroundColor(.yellow)
            }
            Button {
                Haptics.tapMedium()
                engine.advanceToNextLevel()
            } label: {
                Label(t("continue"), systemImage: "arrow.right.circle.fill").font(.headline).neonButton(.cyan, filled: true)
            }
            Button {
                Haptics.tapLight()
                leave(saving: true)
            } label: {
                Label(t("saveAndQuit"), systemImage: "square.and.arrow.down.fill").neonButton(.white)
            }
        }
    }

    private var gameOverReasonText: String {
        switch engine.gameOverReason {
        case .timeUp: return t("timeUp")
        case .noLives: return t("noLivesLeft")
        case .skull: return t("skullHit")
        }
    }

    private var gameOverOverlay: some View {
        card {
            Text(t("gameOver"))
                .font(.system(size: 34, weight: .heavy))
                .foregroundColor(.red)
                .shadow(color: .red, radius: 10)
            Text(gameOverReasonText).foregroundColor(.white.opacity(0.8))
            if engine.isNewRecord {
                Text(t("newRecord")).font(.headline).foregroundColor(.yellow).shadow(color: .yellow, radius: 8)
            }
            VStack(spacing: 6) {
                Text("\(t("score")): \(engine.score)").font(.title2.bold()).foregroundColor(.cyan)
                Text("\(t("level")): \(engine.level)").foregroundColor(.white)
                if engine.averageReactionTime > 0 {
                    Text("\(t("reactionTime")): \(Int(engine.averageReactionTime)) ms")
                        .font(.footnote).foregroundColor(.white.opacity(0.7))
                }
            }
            Button {
                Haptics.tapMedium()
                engine.restartRun()
                beginLevel()
            } label: {
                Label(t("restart"), systemImage: "arrow.clockwise").font(.headline).neonButton(.cyan, filled: true)
            }
            Button {
                Haptics.tapLight()
                leave(saving: false)
            } label: {
                Label(t("mainMenu"), systemImage: "house.fill").neonButton(.white)
            }
        }
    }

    private var victoryOverlay: some View {
        card {
            Text("🎉 \(t("congrats")) 🎉")
                .font(.system(size: 32, weight: .heavy))
                .foregroundColor(.cyan)
                .shadow(color: .cyan, radius: 12)
            Text(t("youFinished")).font(.title3).foregroundColor(.white.opacity(0.9))
            if engine.isNewRecord {
                Text(t("newRecord")).font(.headline).foregroundColor(.yellow)
            }
            Text("\(t("finalScore")): \(engine.score)").font(.title2.bold()).foregroundColor(.cyan)
            Button {
                Haptics.success()
                leave(saving: false)
            } label: {
                Label(t("backToMenu"), systemImage: "house.fill").font(.headline).neonButton(.cyan, filled: true)
            }
        }
    }

    private var tutorialOverlay: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()
            VStack(spacing: 16) {
                RulesContent(lang: lang)
                Toggle(t("dontShowAgain"), isOn: $hideTutorial)
                    .foregroundColor(.white)
                    .tint(.cyan)
                    .padding()
                    .background(Color.white.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                Button {
                    Haptics.tapMedium()
                    showTutorial = false
                    beginLevel()
                } label: {
                    Label(t("play"), systemImage: "play.fill").font(.headline).neonButton(.cyan, filled: true)
                }
            }
            .padding()
        }
    }
}
