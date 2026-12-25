//
//  GameViews.swift
//  NeonGrid
//
//  Menu, rules, high scores, level select and language screens.
//

import SwiftUI

// =====================================================
// MARK: - Neon title
// =====================================================

struct NeonTitleView: View {
    private let letters = Array("NEON GRID").map(String.init)
    private let colors: [Color] = [.green, .cyan, .pink, .yellow, .clear, .purple, .orange, .blue,
                                   Color(red: 1.0, green: 0.2, blue: 0.8)]

    var body: some View {
        // TimelineView stops on its own when the view disappears: no leaking timers.
        TimelineView(.periodic(from: .now, by: 0.12)) { context in
            let tick = Int(context.date.timeIntervalSinceReferenceDate / 0.12)
            HStack(spacing: 1) {
                ForEach(letters.indices, id: \.self) { index in
                    let color = colors[index % colors.count]
                    Text(letters[index])
                        .font(.system(size: 48, weight: .thin, design: .rounded))
                        .foregroundColor(color)
                        .shadow(color: color, radius: 8)
                        .shadow(color: color.opacity(0.4), radius: 14)
                        .opacity(Self.flicker(index: index, tick: tick) ? 0.25 : 1)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Neon Grid")
    }

    /// Deterministic "broken neon" flicker: each ~2.5 s cycle, two letters blink.
    private static func flicker(index: Int, tick: Int) -> Bool {
        let cycle = tick / 20
        let step = tick % 20
        guard step < 4, step % 2 == 0 else { return false }
        let a = (cycle * 7 + 3) % 9
        let b = (cycle * 5 + 1) % 9
        return index == a || index == b
    }
}

// =====================================================
// MARK: - Menu
// =====================================================

struct MenuView: View {
    @AppStorage(StorageKey.crossMode) private var crossMode = false
    @AppStorage(StorageKey.highScores) private var highScoresData = "[]"
    @AppStorage(StorageKey.maxLevelReached) private var maxLevelReached = 1
    @AppStorage(StorageKey.savedGame) private var savedGameData = ""
    @AppStorage(languageStorageKey) private var language = ""

    @ObservedObject private var ads = AdMobManager.shared

    @State private var activeGame: GameLaunch?
    @State private var showHighScores = false
    @State private var showLevelSelect = false
    @State private var showLanguageSelect = false
    @State private var showResetAlert = false
    @State private var showReplaceSaveAlert = false
    @State private var pendingLaunch: GameLaunch?

    private var lang: Language { Language.from(language) }
    private func t(_ key: String) -> String { LocalizedStrings.get(key, lang: lang) }

    private var savedProgress: GameProgress? { GameStore.savedGame(from: savedGameData) }
    private var highScores: [HighScore] { GameStore.highScores(from: highScoresData) }

    var body: some View {
        ZStack {
            LinearGradient(colors: [.black, Color.cyan.opacity(0.25)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    NeonTitleView()
                        .padding(.top, 40)

                    if let best = highScores.first {
                        Text("\(t("bestScore")): \(best.score)")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.yellow.opacity(0.9))
                    }

                    VStack(spacing: 14) {
                        if let progress = savedProgress {
                            Button {
                                Haptics.tapMedium()
                                activeGame = GameLaunch(mode: .resume(progress))
                            } label: {
                                VStack(spacing: 4) {
                                    Label(t("resumeGame"), systemImage: "arrow.clockwise.circle.fill")
                                        .font(.system(size: 21, weight: .bold))
                                    Text("\(t("level")) \(progress.level) • \(t("score")): \(progress.score)")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                .neonButton(.green, filled: true)
                            }
                        }

                        Button {
                            Haptics.tapMedium()
                            launch(GameLaunch(mode: .new(level: 1)))
                        } label: {
                            Label(savedProgress == nil ? t("play") : t("newGame"), systemImage: "play.fill")
                                .font(.system(size: 22, weight: .bold))
                                .neonButton(.cyan, filled: true)
                        }

                        NavigationLink {
                            RulesView()
                        } label: {
                            Label(t("howToPlay"), systemImage: "book.fill")
                                .font(.system(size: 19, weight: .semibold))
                                .neonButton(.white)
                        }

                        Button {
                            Haptics.tapLight()
                            showHighScores = true
                        } label: {
                            Label(t("highScores"), systemImage: "star.fill")
                                .font(.system(size: 19, weight: .semibold))
                                .neonButton(.yellow)
                        }

                        if maxLevelReached >= 11 || isDebug {
                            Button {
                                Haptics.tapLight()
                                showLevelSelect = true
                            } label: {
                                Label(t("jumpToLevel"), systemImage: "arrow.up.right")
                                    .font(.system(size: 19, weight: .semibold))
                                    .neonButton(.purple)
                            }
                        }

                        Button {
                            crossMode.toggle()
                            Haptics.tapLight()
                        } label: {
                            Label("\(t("crossMode")): \(crossMode ? t("on") : t("off"))", systemImage: "multiply")
                                .font(.system(size: 17, weight: .semibold))
                                .neonButton(crossMode ? .purple : .white)
                        }

                        Button {
                            Haptics.tapLight()
                            showLanguageSelect = true
                        } label: {
                            HStack(spacing: 8) {
                                Text(lang.flag).font(.system(size: 22))
                                Text(lang.displayName).fontWeight(.semibold)
                            }
                            .font(.system(size: 17))
                            .neonButton(.cyan)
                        }

                        if ads.privacyOptionsRequired {
                            Button {
                                AdMobManager.shared.presentPrivacyOptions()
                            } label: {
                                Label(t("privacySettings"), systemImage: "hand.raised.fill")
                                    .font(.system(size: 17, weight: .semibold))
                                    .neonButton(.white)
                            }
                        }

                        Button {
                            Haptics.tapMedium()
                            showResetAlert = true
                        } label: {
                            Label(t("resetAllData"), systemImage: "xmark.circle.fill")
                                .font(.system(size: 17, weight: .semibold))
                                .neonButton(.red)
                        }
                    }
                    .frame(maxWidth: 420)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            AdMobManager.shared.gatherConsentAndStart()
            openScreenshotSceneIfNeeded()
        }
        .fullScreenCover(item: $activeGame) { game in
            ContentView(launch: game) { activeGame = nil }
        }
        .sheet(isPresented: $showHighScores) {
            HighScoresView(highScores: highScores, lang: lang)
        }
        .sheet(isPresented: $showLevelSelect) {
            LevelSelectView(maxLevel: isDebug ? GameRules.finalLevel : maxLevelReached, lang: lang) { level in
                showLevelSelect = false
                // Let the sheet finish dismissing before presenting the game.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    launch(GameLaunch(mode: .new(level: level)))
                }
            }
        }
        .sheet(isPresented: $showLanguageSelect) {
            LanguageSelectView()
        }
        .alert(t("resetConfirm"), isPresented: $showResetAlert) {
            Button(t("cancel"), role: .cancel) { }
            Button(t("reset"), role: .destructive) {
                GameStore.resetAll()
                Haptics.success()
            }
        } message: {
            Text(t("resetWarning"))
        }
        .alert(t("replaceSaveTitle"), isPresented: $showReplaceSaveAlert, presenting: pendingLaunch) { launch in
            Button(t("cancel"), role: .cancel) { pendingLaunch = nil }
            Button(t("newGame"), role: .destructive) {
                GameStore.clearSavedGame()
                activeGame = launch
                pendingLaunch = nil
            }
        } message: { _ in
            Text(t("replaceSaveMessage"))
        }
    }

    /// Opens the scene requested by `ScreenshotMode`, once.
    private func openScreenshotSceneIfNeeded() {
        guard let scene = ScreenshotMode.scene, activeGame == nil, !showHighScores else { return }
        if scene == .highScores {
            showHighScores = true
        } else if let level = scene.level {
            activeGame = GameLaunch(mode: .new(level: level))
        }
    }

    private var isDebug: Bool {
        #if DEBUG
        return !ScreenshotMode.isActive
        #else
        return false
        #endif
    }

    /// Starting a new run replaces the single save slot, so confirm first.
    private func launch(_ game: GameLaunch) {
        if savedProgress != nil {
            pendingLaunch = game
            showReplaceSaveAlert = true
        } else {
            activeGame = game
        }
    }
}

// =====================================================
// MARK: - Rules
// =====================================================

struct RulesContent: View {
    let lang: Language
    private func t(_ key: String) -> String { LocalizedStrings.get(key, lang: lang) }

    private let ruleKeys: [(String, CellState?)] = [
        ("tapGreen", .green), ("violetTiles", .violet), ("redTiles", .red),
        ("movingPatterns", .patternRed), ("freeze", .freeze), ("explosion", .explosion),
        ("skull", .skull), ("heart", .heart), ("gridSize", nil), ("scoringGoal", nil),
        ("timeout", nil), ("finalGoal", nil),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(t("howToPlay"))
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan, radius: 8)

                ForEach(ruleKeys, id: \.0) { key, state in
                    HStack(alignment: .top, spacing: 10) {
                        if let state = state {
                            GridCell(state: state, crossMode: false).frame(width: 22, height: 22)
                        } else {
                            Color.clear.frame(width: 22, height: 22)
                        }
                        Text(t(key).replacingOccurrences(of: "• ", with: ""))
                            .foregroundColor(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Text(t("tips"))
                    .font(.headline).foregroundColor(.white)
                    .padding(.top, 6)
                Text(t("tipsBody"))
                    .foregroundColor(.white.opacity(0.85))
            }
            .font(.system(size: 15))
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct RulesView: View {
    @AppStorage(languageStorageKey) private var language = ""

    var body: some View {
        RulesContent(lang: Language.from(language))
            .padding()
            .background(
                LinearGradient(colors: [.black, Color.cyan.opacity(0.15)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
            )
            .navigationBarTitleDisplayMode(.inline)
    }
}

// =====================================================
// MARK: - High scores
// =====================================================

struct HighScoresView: View {
    let highScores: [HighScore]
    let lang: Language
    @Environment(\.dismiss) private var dismiss

    private func t(_ key: String) -> String { LocalizedStrings.get(key, lang: lang) }

    var body: some View {
        ZStack {
            LinearGradient(colors: [.black, Color.yellow.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text(t("topScores"))
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundColor(.yellow)
                    .shadow(color: .yellow, radius: 10)
                    .padding(.top)

                if highScores.isEmpty {
                    Text(t("noScores"))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.vertical, 40)
                } else {
                    ForEach(Array(highScores.enumerated()), id: \.element.id) { index, entry in
                        HStack {
                            Text("#\(index + 1)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(index == 0 ? .yellow : index == 1 ? .gray : index == 2 ? .orange : .white)
                                .frame(width: 44)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(t("score")): \(entry.score)")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.cyan)
                                Text("\(t("level")): \(entry.level)")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                            Spacer()
                            if entry.reactionTime > 0 && entry.reactionTime < 60_000 {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(Int(entry.reactionTime)) ms")
                                        .font(.system(size: 15, weight: .semibold, design: .monospaced))
                                        .foregroundColor(.green)
                                    Text(t("reactionTime"))
                                        .font(.system(size: 11))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                Spacer()

                Button(t("close")) { dismiss() }
                    .font(.headline)
                    .neonButton(.cyan, filled: true)
            }
            .padding()
        }
    }
}

// =====================================================
// MARK: - Level select
// =====================================================

struct LevelSelectView: View {
    let maxLevel: Int
    let lang: Language
    let onPlay: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedLevel = 1

    private func t(_ key: String) -> String { LocalizedStrings.get(key, lang: lang) }

    /// The first level of each grid size the player has reached (1, 11, 21, ...).
    private var availableLevels: [Int] {
        Array(stride(from: 1, through: min(maxLevel, GameRules.finalLevel), by: 10))
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [.black, Color.purple.opacity(0.15)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("⚡ \(t("jumpToLevel")) ⚡")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundColor(.purple)
                    .shadow(color: .purple, radius: 10)
                    .padding(.top)

                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(availableLevels, id: \.self) { level in
                            let size = GameRules.gridSize(for: level)
                            Button {
                                selectedLevel = level
                                Haptics.tapLight()
                            } label: {
                                HStack {
                                    Image(systemName: selectedLevel == level ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(selectedLevel == level ? .purple : .white.opacity(0.5))
                                    Text("\(t("level")) \(level)")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(selectedLevel == level ? .purple : .white)
                                    Spacer()
                                    Text("\(size)×\(size)")
                                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                                        .foregroundColor(levelNeonColor(for: level))
                                }
                                .padding()
                                .background(Color.white.opacity(selectedLevel == level ? 0.1 : 0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    Button(t("cancel")) { dismiss() }
                        .neonButton(.white)
                    Button(t("play")) {
                        Haptics.tapMedium()
                        onPlay(selectedLevel)
                    }
                    .font(.headline)
                    .neonButton(.purple, filled: true)
                }
            }
            .padding()
        }
    }
}

// =====================================================
// MARK: - Language select
// =====================================================

struct LanguageSelectView: View {
    @AppStorage(languageStorageKey) private var language = ""
    @Environment(\.dismiss) private var dismiss

    private var current: Language { Language.from(language) }

    var body: some View {
        ZStack {
            LinearGradient(colors: [.black, Color.cyan.opacity(0.15)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Langue / Language / Idioma")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(.cyan)
                    .padding(.top)

                ForEach(Language.allCases) { lang in
                    Button {
                        language = lang.rawValue
                        Haptics.tapLight()
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: current == lang ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(current == lang ? .cyan : .white.opacity(0.5))
                            Text(lang.flag).font(.system(size: 24))
                            Text(lang.displayName)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(current == lang ? .cyan : .white)
                            Spacer()
                        }
                        .padding()
                        .background(Color.white.opacity(current == lang ? 0.1 : 0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                Spacer()

                Button("OK") { dismiss() }
                    .font(.headline)
                    .neonButton(.cyan, filled: true)
            }
            .padding()
        }
    }
}
