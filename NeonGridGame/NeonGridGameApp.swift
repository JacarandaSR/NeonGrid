//
//  NeonGridApp.swift
//  NeonGrid
//
//  Enhanced version - Multilingual + Tutorial + Reaction Time + AdMob
//  Swift 5.10 — Xcode 16
//  Ready for App Store Publication
//

import SwiftUI
import UIKit
import AVFoundation
import CoreHaptics
import GoogleMobileAds

// =====================================================
// MARK: - Localization System
// =====================================================

enum Language: String, CaseIterable {
    case french = "fr"
    case english = "en"
    case spanish = "es"

    var displayName: String {
        switch self {
        case .french: return "Français"
        case .english: return "English"
        case .spanish: return "Español"
        }
    }

    var flag: String {
        switch self {
        case .french: return "🇫🇷"
        case .english: return "🇬🇧"
        case .spanish: return "🇪🇸"
        }
    }
}

typealias LocalizationDict = [Language: String]

struct LocalizedStrings {
    static let current: [String: LocalizationDict] = [
        // Menu
        "play": [.english: "Play", .french: "Jouer", .spanish: "Jugar"],
        "howToPlay": [.english: "How to Play", .french: "Comment Jouer", .spanish: "Cómo Jugar"],
        "highScores": [.english: "High Scores", .french: "Meilleurs Scores", .spanish: "Mejores Puntuaciones"],
        "jumpToLevel": [.english: "Jump to Level", .french: "Aller au Niveau", .spanish: "Ir al Nivel"],
        "testMode": [.english: "Test Mode", .french: "Mode Test", .spanish: "Modo Prueba"],
        "crossMode": [.english: "Cross Mode", .french: "Mode Croix", .spanish: "Modo Cruz"],
        "testAllShapes": [.english: "Test All Shapes", .french: "Tester Tous les Grilles", .spanish: "Probar Todas las Grillas"],
        "resetAllData": [.english: "Reset All Data", .french: "Réinitialiser les Données", .spanish: "Restablecer Datos"],

        // Tutorial
        "tutorial": [.english: "How to Play", .french: "Comment Jouer", .spanish: "Cómo Jugar"],
        "tapGreen": [.english: "• Tap green tiles to score points.", .french: "• Appuyez sur les tuiles vertes pour marquer des points.", .spanish: "• Toca las fichas verdes para marcar puntos."],
        "violetTiles": [.english: "• Yellow tiles need two taps: yellow → green → score.", .french: "• Les tuiles jaunes nécessitent deux taps: jaune → vert → score.", .spanish: "• Las fichas amarillas necesitan dos toques: amarillo → verde → puntuación."],
        "redTiles": [.english: "• Tapping red tiles loses 1 life.", .french: "• Appuyer sur les tuiles rouges perd 1 vie.", .spanish: "• Tocar fichas rojas pierde 1 vida."],
        "movingPatterns": [.english: "• From level 5, moving red patterns sweep across the board.", .french: "• À partir du niveau 5, des motifs rouges se déplacent sur le plateau.", .spanish: "• A partir del nivel 5, los patrones rojos se mueven por el tablero."],
        "freeze": [.english: "• Freeze (cyan) : pauses tile spawns for a few seconds.", .french: "• Gel (cyan) : pause l'apparition des tuiles quelques secondes.", .spanish: "• Congelación (cian) : pausa la aparición de fichas unos segundos."],
        "explosion": [.english: "• Explosion (orange) : clears all red tiles (level 3+).", .french: "• Explosion (orange) : élimine toutes les tuiles rouges (niveau 3+).", .spanish: "• Explosión (naranja) : elimina todas las fichas rojas (nivel 3+)."],
        "skull": [.english: "• White : instant Game Over.", .french: "• Blanc : Game Over instantané.", .spanish: "• Blanco : Game Over instantáneo."],
        "heart": [.english: "• Pink : restores 1 life (max 5).", .french: "• Rose : restaure 1 vie (max 5).", .spanish: "• Rosa : restaura 1 vida (máx 5)."],
        "gridSize": [.english: "• Every 10 levels, grid size increases.", .french: "• Tous les 10 niveaux, la taille de la grille augmente.", .spanish: "• Cada 10 niveles, el tamaño de la grilla aumenta."],
        "maxLives": [.english: "• Maximum lives = 5.", .french: "• Maximum de vies = 5.", .spanish: "• Máximo de vidas = 5."],
        "scoringGoal": [.english: "• Score 30 tiles per level to advance.", .french: "• Marquer 30 tuiles par niveau pour avancer.", .spanish: "• Marca 30 fichas por nivel para avanzar."],
        "timeout": [.english: "• If time runs out, it's Game Over!", .french: "• Si le temps s'écoule, c'est Game Over!", .spanish: "• ¡Si se agota el tiempo, es Game Over!"],
        "dontShowAgain": [.english: "Don't show again", .french: "Ne pas afficher à nouveau", .spanish: "No volver a mostrar"],
        "close": [.english: "Close", .french: "Fermer", .spanish: "Cerrar"],

        // Game
        "level": [.english: "Level", .french: "Niveau", .spanish: "Nivel"],
        "score": [.english: "Score", .french: "Score", .spanish: "Puntuación"],
        "gameOver": [.english: "GAME OVER", .french: "FIN DE JEU", .spanish: "FIN DEL JUEGO"],
        "restart": [.english: "Restart", .french: "Redémarrer", .spanish: "Reiniciar"],
        "mainMenu": [.english: "Main Menu", .french: "Menu Principal", .spanish: "Menú Principal"],
        "ready": [.english: "READY", .french: "PRÊT", .spanish: "LISTO"],
        "paused": [.english: "Paused", .french: "En Pause", .spanish: "Pausado"],
        "resume": [.english: "Resume", .french: "Reprendre", .spanish: "Reanudar"],
        "congrats": [.english: "CONGRATS!", .french: "BRAVO!", .spanish: "¡FELICIDADES!"],
        "youFinished": [.english: "You finished Neon Grid!", .french: "Vous avez terminé Neon Grid!", .spanish: "¡Completaste Neon Grid!"],
        "finalScore": [.english: "Final Score", .french: "Score Final", .spanish: "Puntuación Final"],
        "reactionTime": [.english: "Avg Reaction Time", .french: "Temps de Réaction Moyen", .spanish: "Tiempo de Reacción Promedio"],
        "ms": [.english: "ms", .french: "ms", .spanish: "ms"],
        "topScores": [.english: "🏆 TOP SCORES 🏆", .french: "🏆 MEILLEURS SCORES 🏆", .spanish: "🏆 MEJORES PUNTUACIONES 🏆"],
        "noScores": [.english: "No scores yet!", .french: "Pas encore de scores!", .spanish: "¡Sin puntuaciones aún!"],
        "resetConfirm": [.english: "Reset All Data?", .french: "Réinitialiser Toutes les Données?", .spanish: "¿Restablecer Todos los Datos?"],
        "resetWarning": [.english: "This will erase all your scores and progress. Are you sure?", .french: "Cela effacera tous vos scores et vos progrès. Êtes-vous sûr?", .spanish: "Esto borrará todos tus puntajes y progreso. ¿Estás seguro?"],
        "cancel": [.english: "Cancel", .french: "Annuler", .spanish: "Cancelar"],
        "reset": [.english: "Reset", .french: "Réinitialiser", .spanish: "Restablecer"],
        "on": [.english: "ON", .french: "ON", .spanish: "ON"],
        "off": [.english: "OFF", .french: "OFF", .spanish: "OFF"],
        "backToMenu": [.english: "Back to Main Menu", .french: "Retour au Menu Principal", .spanish: "Volver al Menú Principal"],
        "levelComplete": [.english: "Level Complete!", .french: "Niveau Terminé!", .spanish: "¡Nivel Completado!"],
        "saveAndQuit": [.english: "Save & Quit", .french: "Sauvegarder & Quitter", .spanish: "Guardar y Salir"],
        "continue": [.english: "Continue", .french: "Continuer", .spanish: "Continuar"],
        "resumeGame": [.english: "Resume Game", .french: "Reprendre la Partie", .spanish: "Reanudar Juego"],
        "progressSaved": [.english: "Progress saved!", .french: "Progression sauvegardée!", .spanish: "¡Progreso guardado!"],
    ]

    static func get(_ key: String, lang: Language) -> String {
        return Self.current[key]?[lang] ?? key
    }
}

// =====================================================
// MARK: - App Entry + Portrait Lock
// =====================================================

@main
struct NeonGridApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            NavigationView { MenuView() }
                .navigationViewStyle(StackNavigationViewStyle())
                .preferredColorScheme(.dark)
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    static var orientationLock = UIInterfaceOrientationMask.portrait

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Initialize AdMob
        AdMobManager.shared.initializeAdMob()
        return true
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        AppDelegate.orientationLock
    }
}



// =====================================================
// MARK: - High Score Model (Enhanced)
// =====================================================

struct HighScore: Codable, Identifiable {
    let id: UUID
    let score: Int
    let level: Int
    let reactionTime: Double

    init(score: Int, level: Int, reactionTime: Double) {
        self.id = UUID()
        self.score = score
        self.level = level
        self.reactionTime = reactionTime
    }
}

// =====================================================
// MARK: - Game Progress Model
// =====================================================

struct GameProgress: Codable {
    let score: Int
    let lives: Int
    let level: Int
    let levelScore: Int
    let casesToTapRemaining: Int
    let levelTimeRemaining: Int
    let saveDate: Date

    init(score: Int, lives: Int, level: Int, levelScore: Int, casesToTapRemaining: Int, levelTimeRemaining: Int) {
        self.score = score
        self.lives = lives
        self.level = level
        self.levelScore = levelScore
        self.casesToTapRemaining = casesToTapRemaining
        self.levelTimeRemaining = levelTimeRemaining
        self.saveDate = Date()
    }
}

// =====================================================
// MARK: - Grid Size Helper
// =====================================================

func getGridSize(for level: Int) -> Int {
    if level >= 51 {
        return 10
    }
    let tierIndex = (level - 1) / 10
    return 4 + tierIndex
}

var gridColumns = 4
var gridRows = 4
let maxLives = 5

final class SoundManager {
    static let shared = SoundManager()
    private var player: AVAudioPlayer?
    private var bgMusicPlayer: AVAudioPlayer?

    enum Sound: String { case tap, error, heart, freeze, explosion, skull }

    init() {
        configureAudioSession()
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("❌ Failed to set audio session category: \(error)")
        }
    }

    func play(_ sound: Sound) {
        // Try multiple possible locations
        var url = Bundle.main.url(forResource: sound.rawValue, withExtension: "wav")

        if url == nil {
            // Try in Sounds subdirectory
            url = Bundle.main.url(forResource: "Sounds/\(sound.rawValue)", withExtension: "wav")
        }

        guard let audioUrl = url else {
            print("⚠️ Sound file not found: \(sound.rawValue).wav")
            print("📁 Bundle path: \(Bundle.main.bundlePath)")
            if let resourcePath = Bundle.main.resourcePath {
                print("📁 Resource path: \(resourcePath)")
                let files = try? FileManager.default.contentsOfDirectory(atPath: resourcePath)
                print("📁 Files in bundle: \(files?.prefix(10) ?? [])")
            }
            return
        }

        do {
            player = try AVAudioPlayer(contentsOf: audioUrl)
            player?.volume = 1.0
            player?.prepareToPlay()
            player?.play()
            print("🔊 Playing sound: \(sound.rawValue)")
        } catch {
            print("❌ Audio error: \(error)")
        }
    }

    func playBackgroundMusic(file: String = "background_music", volume: Float = 0.3) {
        var url = Bundle.main.url(forResource: file, withExtension: "mp3")
        if url == nil {
            url = Bundle.main.url(forResource: file, withExtension: "wav")
        }
        if url == nil {
            // Try in Sounds subdirectory
            url = Bundle.main.url(forResource: "Sounds/\(file)", withExtension: "mp3")
        }
        if url == nil {
            url = Bundle.main.url(forResource: "Sounds/\(file)", withExtension: "wav")
        }

        guard let musicUrl = url else {
            print("⚠️ Background music not found: \(file).mp3 or .wav")
            return
        }

        do {
            bgMusicPlayer = try AVAudioPlayer(contentsOf: musicUrl)
            bgMusicPlayer?.numberOfLoops = -1
            bgMusicPlayer?.volume = volume
            bgMusicPlayer?.prepareToPlay()
            bgMusicPlayer?.play()
            print("🎵 Background music started")
        } catch {
            print("❌ Background music error: \(error)")
        }
    }

    func stopBackgroundMusic() {
        bgMusicPlayer?.stop()
        bgMusicPlayer = nil
    }

    func pauseBackgroundMusic() {
        bgMusicPlayer?.pause()
    }

    func resumeBackgroundMusic() {
        bgMusicPlayer?.play()
    }

    func setMusicVolume(_ volume: Float) {
        bgMusicPlayer?.volume = min(max(volume, 0.0), 1.0)
    }

    var isMusicPlaying: Bool {
        bgMusicPlayer?.isPlaying ?? false
    }
}

enum Haptics {
    static let notif = UINotificationFeedbackGenerator()
    static func success()  { notif.notificationOccurred(.success) }
    static func error()    { notif.notificationOccurred(.error) }
    static func warning()  { notif.notificationOccurred(.warning) }
    static func tapLight() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func tapMedium(){ UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func tapHeavy() { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
}

func levelNeonColor(for level: Int) -> Color {
    switch level {
    case 1...4:   return .green
    case 5...9:   return .cyan
    case 10...14: return .pink
    case 15...19: return .yellow
    case 20...29: return .purple
    case 30...39: return .orange
    case 40...49: return Color(red: 0.2, green: 1.0, blue: 0.2)
    case 50...59: return .blue
    case 60...69: return Color(red: 1.0, green: 0.2, blue: 0.8)
    case 70...79: return .white
    case 80...89: return Color(red: 0.3, green: 0.5, blue: 1.0)
    case 90...99: return Color(red: 0.9, green: 0.1, blue: 0.4)
    default:      return Color(red: 1.0, green: 0.8, blue: 0.2)
    }
}

// =====================================================
// MARK: - Neon Title Animation
// =====================================================

struct NeonTitleView: View {
    @State private var glowIntensity: Double = 1.0
    @State private var letterOpacities: [Double] = Array(repeating: 1.0, count: 9)

    let neonColors: [Color] = [
        .green, .cyan, .pink, .yellow, .purple, .orange,
        Color(red: 0.2, green: 1.0, blue: 0.2), .blue,
        Color(red: 1.0, green: 0.2, blue: 0.8)
    ]

    let letters = ["N", "E", "O", "N", " ", "G", "R", "I", "D"]

    var body: some View {
        HStack(spacing: 1) {
            ForEach(0..<letters.count, id: \.self) { index in
                Text(letters[index])
                    .font(.system(size: 48, weight: .thin, design: .rounded))
                    .tracking(1.5)
                    .foregroundColor(neonColors[index % neonColors.count])
                    .shadow(color: neonColors[index % neonColors.count], radius: 8 * glowIntensity)
                    .shadow(color: neonColors[index % neonColors.count].opacity(0.4), radius: 14 * glowIntensity)
                    .opacity(letterOpacities[index])
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                glowIntensity = 1.4
            }

            Timer.scheduledTimer(withTimeInterval: 2.5, repeats: true) { _ in
                let randomIndex1 = Int.random(in: 0..<9)
                var randomIndex2 = Int.random(in: 0..<9)
                while randomIndex2 == randomIndex1 {
                    randomIndex2 = Int.random(in: 0..<9)
                }

                for i in 0..<3 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.12) {
                        letterOpacities[randomIndex1] = letterOpacities[randomIndex1] == 1.0 ? 0.2 : 1.0
                        letterOpacities[randomIndex2] = letterOpacities[randomIndex2] == 1.0 ? 0.15 : 1.0
                    }
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    letterOpacities[randomIndex1] = 1.0
                    letterOpacities[randomIndex2] = 1.0
                }
            }
        }
    }
}

// =====================================================
// MARK: - Tutorial Modal View
// =====================================================

struct TutorialModalView: View {
    @AppStorage("Language") private var language: String = "en"
    @AppStorage("HideTutorial") private var hideTutorial: Bool = false
    @Environment(\.dismiss) var dismiss

    var lang: Language { Language(rawValue: language) ?? .english }

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.black, Color.cyan.opacity(0.15)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text(LocalizedStrings.get("tutorial", lang: lang))
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan, radius: 10)

                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(LocalizedStrings.get("tapGreen", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("violetTiles", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("redTiles", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("movingPatterns", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("freeze", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("explosion", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("skull", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("heart", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("gridSize", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("maxLives", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("scoringGoal", lang: lang)).foregroundColor(.white)
                        Text(LocalizedStrings.get("timeout", lang: lang)).foregroundColor(.white)
                    }
                    .font(.system(size: 14))
                    .lineSpacing(4)
                }

                Toggle(LocalizedStrings.get("dontShowAgain", lang: lang), isOn: $hideTutorial)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding()
        }
        .navigationBarHidden(true)
    }
}

// =====================================================
// MARK: - Menu View
// =====================================================

struct MenuView: View {
    @AppStorage("TestMode") private var testMode: Bool = true
    @AppStorage("CrossMode") private var crossMode: Bool = false
    @AppStorage("HighScoresData") private var highScoresData: String = "[]"
    @AppStorage("MaxLevelReached") private var maxLevelReached: Int = 1
    @AppStorage("Language") private var language: String = "en"
    @AppStorage("HideTutorial") private var hideTutorial: Bool = false
    @AppStorage("SavedGameProgress") private var savedGameProgressData: String = ""

    @State private var showHighScores = false
    @State private var showLevelSelect = false
    @State private var showTestShapesSelect = false
    @State private var showResetAlert = false
    @State private var showLanguageSelect = false

    var lang: Language { Language(rawValue: language) ?? .english }

    var hasSavedGame: Bool {
        !savedGameProgressData.isEmpty
    }

    var savedProgress: GameProgress? {
        guard !savedGameProgressData.isEmpty,
              let data = savedGameProgressData.data(using: .utf8),
              let progress = try? JSONDecoder().decode(GameProgress.self, from: data) else {
            return nil
        }
        return progress
    }

    var highScores: [HighScore] {
        if let data = highScoresData.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([HighScore].self, from: data) {
            return decoded
        }
        return []
    }

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.black, Color.cyan.opacity(0.25)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()

            VStack(spacing: 28) {
                NeonTitleView()

                VStack(spacing: 16) {
                    NavigationLink {
                        ContentView()
                    } label: {
                        Label(LocalizedStrings.get("play", lang: lang), systemImage: "play.fill")
                            .font(.system(size: 22, weight: .bold))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.cyan.opacity(0.25))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.cyan, lineWidth: 2))
                    }

                    if hasSavedGame, let progress = savedProgress {
                        NavigationLink {
                            ContentView(savedProgress: progress)
                                .id(UUID()) // Ensure stable navigation
                        } label: {
                            VStack(spacing: 4) {
                                Label(LocalizedStrings.get("resumeGame", lang: lang), systemImage: "arrow.clockwise.circle.fill")
                                    .font(.system(size: 20, weight: .bold))
                                Text("\(LocalizedStrings.get("level", lang: lang)) \(progress.level) • \(LocalizedStrings.get("score", lang: lang)): \(progress.score)")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.green.opacity(0.25))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.green, lineWidth: 2))
                        }
                        .id("resume-game") // Stable ID for NavigationLink
                    }

                    NavigationLink {
                        RulesView()
                    } label: {
                        Label(LocalizedStrings.get("howToPlay", lang: lang), systemImage: "book.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.08))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.3), lineWidth: 1))
                    }

                    Button {
                        Haptics.tapLight()
                        showHighScores = true
                    } label: {
                        Label(LocalizedStrings.get("highScores", lang: lang), systemImage: "star.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.yellow.opacity(0.15))
                            .foregroundColor(.yellow)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.yellow.opacity(0.3), lineWidth: 1))
                    }
                    .sheet(isPresented: $showHighScores) {
                        HighScoresView(highScores: highScores)
                    }

                    if maxLevelReached >= 10 {
                        Button {
                            Haptics.tapLight()
                            showLevelSelect = true
                        } label: {
                            Label(LocalizedStrings.get("jumpToLevel", lang: lang), systemImage: "arrow.up.right")
                                .font(.system(size: 20, weight: .semibold))
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.purple.opacity(0.15))
                                .foregroundColor(.purple)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(.purple.opacity(0.3), lineWidth: 1))
                        }
                        .sheet(isPresented: $showLevelSelect) {
                            LevelSelectView(maxLevel: maxLevelReached)
                        }
                    }

                    // BOUTON MODE TEST - Commenté pour la version de production
                    /*
                    Button {
                        testMode.toggle()
                        Haptics.tapLight()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "gearshape.fill")
                            Text("\(LocalizedStrings.get("testMode", lang: lang)): \(testMode ? LocalizedStrings.get("on", lang: lang) : LocalizedStrings.get("off", lang: lang))")
                                .fontWeight(.semibold)
                        }
                        .font(.system(size: 18))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .foregroundColor(testMode ? .yellow : .white.opacity(0.85))
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(testMode ? .yellow.opacity(0.6) : .white.opacity(0.2), lineWidth: 1))
                    }
                    */

                    Button {
                        crossMode.toggle()
                        Haptics.tapLight()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "multiply")
                            Text("\(LocalizedStrings.get("crossMode", lang: lang)): \(crossMode ? LocalizedStrings.get("on", lang: lang) : LocalizedStrings.get("off", lang: lang))")
                                .fontWeight(.semibold)
                        }
                        .font(.system(size: 18))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .foregroundColor(crossMode ? .purple : .white.opacity(0.85))
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(crossMode ? .purple.opacity(0.6) : .white.opacity(0.2), lineWidth: 1))
                    }

                    if testMode {
                        Button {
                            Haptics.tapLight()
                            showTestShapesSelect = true
                        } label: {
                            Label(LocalizedStrings.get("testAllShapes", lang: lang), systemImage: "square.grid.2x2")
                                .font(.system(size: 18, weight: .semibold))
                                .padding()
                                .frame(maxWidth: .infinity)
                                .foregroundColor(.cyan)
                                .background(Color.cyan.opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(.cyan.opacity(0.3), lineWidth: 1))
                        }
                        .sheet(isPresented: $showTestShapesSelect) {
                            TestShapesSelectView()
                        }
                    }

                    Button {
                        showLanguageSelect = true
                        Haptics.tapLight()
                    } label: {
                        HStack(spacing: 8) {
                            Text(lang.flag)
                                .font(.system(size: 24))
                            Text(lang.displayName)
                                .fontWeight(.semibold)
                        }
                        .font(.system(size: 18))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.cyan)
                        .background(Color.cyan.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(.cyan.opacity(0.3), lineWidth: 1))
                    }
                    .sheet(isPresented: $showLanguageSelect) {
                        LanguageSelectView()
                    }

                    Button {
                        Haptics.tapMedium()
                        showResetAlert = true
                    } label: {
                        Label(LocalizedStrings.get("resetAllData", lang: lang), systemImage: "xmark.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.red)
                            .background(Color.red.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.red.opacity(0.3), lineWidth: 1))
                    }
                    .alert(LocalizedStrings.get("resetConfirm", lang: lang), isPresented: $showResetAlert) {
                        Button(LocalizedStrings.get("cancel", lang: lang), role: .cancel) { }
                        Button(LocalizedStrings.get("reset", lang: lang), role: .destructive) {
                            highScoresData = "[]"
                            maxLevelReached = 1
                            testMode = false
                            Haptics.success()
                        }
                    } message: {
                        Text(LocalizedStrings.get("resetWarning", lang: lang))
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
            .padding(.top, 48)
        }
        .navigationBarHidden(true)
    }
}

// =====================================================
// MARK: - Language Select View
// =====================================================

struct LanguageSelectView: View {
    @AppStorage("Language") private var language: String = "en"
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.black, Color.cyan.opacity(0.15)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Langue / Language / Idioma")
                    .font(.system(size: 24, weight: .heavy))
                    .foregroundColor(.cyan)

                VStack(spacing: 12) {
                    ForEach(Language.allCases, id: \.self) { lang in
                        Button {
                            language = lang.rawValue
                            Haptics.tapLight()
                            dismiss()
                        } label: {
                            HStack {
                                Image(systemName: language == lang.rawValue ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(language == lang.rawValue ? .cyan : .white.opacity(0.5))

                                Text(lang.flag)
                                    .font(.system(size: 24))

                                Text(lang.displayName)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(language == lang.rawValue ? .cyan : .white)

                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(language == lang.rawValue ? 0.1 : 0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }

                Spacer()

                Button {
                    Haptics.tapLight()
                    dismiss()
                } label: {
                    Text("OK")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.cyan.opacity(0.25))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
        .navigationBarHidden(true)
    }
}

// =====================================================
// MARK: - Types & Helpers
// =====================================================

enum CellState: Equatable, Sendable, Hashable {
    case empty, green, violet, red, patternRed, heart, freeze, explosion, skull
}

enum BoardShape: CaseIterable, Sendable {
    case rect
    static func forLevel(_ level: Int) -> BoardShape { return .rect }
}

func computeValidPositions(for level: Int, isCrossMode: Bool = false) -> Set<Int> {
    var valid = Set<Int>()
    let gridSize = getGridSize(for: level)

    for row in 0..<gridSize {
        for col in 0..<gridSize {
            let pos = row * gridSize + col
            valid.insert(pos)
        }
    }

    return valid
}

// =====================================================
// MARK: - Rules View
// =====================================================

struct RulesView: View {
    @AppStorage("Language") private var language: String = "en"
    var lang: Language { Language(rawValue: language) ?? .english }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(LocalizedStrings.get("howToPlay", lang: lang))
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(.cyan)

                Group {
                    Text(LocalizedStrings.get("tapGreen", lang: lang))
                    Text(LocalizedStrings.get("violetTiles", lang: lang))
                    Text(LocalizedStrings.get("redTiles", lang: lang))
                    Text(LocalizedStrings.get("movingPatterns", lang: lang))
                    Text(LocalizedStrings.get("freeze", lang: lang))
                    Text(LocalizedStrings.get("explosion", lang: lang))
                    Text(LocalizedStrings.get("skull", lang: lang))
                    Text(LocalizedStrings.get("heart", lang: lang))
                    Text(LocalizedStrings.get("gridSize", lang: lang))
                    Text(LocalizedStrings.get("maxLives", lang: lang))
                    Text(LocalizedStrings.get("scoringGoal", lang: lang))
                    Text(LocalizedStrings.get("timeout", lang: lang))
                }.foregroundColor(.white)

                Text("Tips")
                    .font(.headline).foregroundColor(.white)
                    .padding(.top, 6)
                Text("Play fast and adapt to moving red patterns. Watch the timer and tap efficiently to reach your goal!")
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding()
        }
        .background(
            LinearGradient(gradient: Gradient(colors: [.black, Color.cyan.opacity(0.15)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        )
        .navigationTitle(LocalizedStrings.get("howToPlay", lang: lang))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Continué dans le prochain fichier...
