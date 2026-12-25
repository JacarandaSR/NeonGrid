//
//  Localization.swift
//  NeonGrid
//
//  Lightweight in-app localization (FR / EN / ES) with a language picker.
//

import Foundation

enum Language: String, CaseIterable, Identifiable {
    case french = "fr"
    case english = "en"
    case spanish = "es"

    var id: String { rawValue }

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

    /// Language matching the device settings, English otherwise.
    static var deviceDefault: Language {
        for identifier in Locale.preferredLanguages {
            let code = String(identifier.prefix(2))
            if let lang = Language(rawValue: code) { return lang }
        }
        return .english
    }

    static func from(_ stored: String) -> Language {
        Language(rawValue: stored) ?? deviceDefault
    }
}

/// Key used with @AppStorage. An empty value means "follow the device".
let languageStorageKey = "Language"

typealias LocalizationDict = [Language: String]

struct LocalizedStrings {
    static let current: [String: LocalizationDict] = [
        // Menu
        "play": [.english: "Play", .french: "Jouer", .spanish: "Jugar"],
        "newGame": [.english: "New Game", .french: "Nouvelle Partie", .spanish: "Nueva Partida"],
        "howToPlay": [.english: "How to Play", .french: "Comment Jouer", .spanish: "Cómo Jugar"],
        "highScores": [.english: "High Scores", .french: "Meilleurs Scores", .spanish: "Mejores Puntuaciones"],
        "jumpToLevel": [.english: "Jump to Level", .french: "Aller au Niveau", .spanish: "Ir al Nivel"],
        "crossMode": [.english: "Cross Mode", .french: "Mode Croix", .spanish: "Modo Cruz"],
        "testAllShapes": [.english: "Test All Grids", .french: "Tester Toutes les Grilles", .spanish: "Probar Todas las Grillas"],
        "resetAllData": [.english: "Reset All Data", .french: "Réinitialiser les Données", .spanish: "Restablecer Datos"],
        "privacySettings": [.english: "Privacy Settings", .french: "Confidentialité", .spanish: "Privacidad"],
        "replaceSaveTitle": [.english: "Start a new game?", .french: "Nouvelle partie ?", .spanish: "¿Nueva partida?"],
        "replaceSaveMessage": [.english: "Your saved game will be replaced.", .french: "Votre partie sauvegardée sera remplacée.", .spanish: "Tu partida guardada será reemplazada."],
        "bestScore": [.english: "Best", .french: "Record", .spanish: "Récord"],

        // Tutorial / rules
        "tapGreen": [.english: "• Tap green tiles to score points.", .french: "• Touchez les tuiles vertes pour marquer des points.", .spanish: "• Toca las fichas verdes para marcar puntos."],
        "violetTiles": [.english: "• Yellow tiles need two taps: yellow → green → score.", .french: "• Les tuiles jaunes demandent deux touches : jaune → vert → point.", .spanish: "• Las fichas amarillas necesitan dos toques: amarillo → verde → punto."],
        "redTiles": [.english: "• Tapping a red tile costs 1 life.", .french: "• Toucher une tuile rouge coûte 1 vie.", .spanish: "• Tocar una ficha roja cuesta 1 vida."],
        "movingPatterns": [.english: "• From level 5, moving red patterns sweep across the board.", .french: "• Dès le niveau 5, des motifs rouges balaient le plateau.", .spanish: "• Desde el nivel 5, patrones rojos barren el tablero."],
        "freeze": [.english: "• Cyan (freeze): stops the clock and spawns for 4 seconds.", .french: "• Cyan (gel) : arrête le chrono et les apparitions pendant 4 secondes.", .spanish: "• Cian (congelar): detiene el reloj y las apariciones durante 4 segundos."],
        "explosion": [.english: "• Orange (explosion): clears every red tile (level 3+).", .french: "• Orange (explosion) : efface toutes les tuiles rouges (niveau 3+).", .spanish: "• Naranja (explosión): elimina todas las fichas rojas (nivel 3+)."],
        "skull": [.english: "• White: instant Game Over!", .french: "• Blanc : Game Over immédiat !", .spanish: "• Blanco: ¡Game Over inmediato!"],
        "heart": [.english: "• Pink: restores 1 life (max 5).", .french: "• Rose : rend 1 vie (max 5).", .spanish: "• Rosa: recupera 1 vida (máx. 5)."],
        "gridSize": [.english: "• Every 10 levels, the grid gets bigger.", .french: "• Tous les 10 niveaux, la grille s'agrandit.", .spanish: "• Cada 10 niveles, la cuadrícula crece."],
        "scoringGoal": [.english: "• Score 30 tiles to clear a level.", .french: "• Marquez 30 tuiles pour terminer un niveau.", .spanish: "• Marca 30 fichas para superar un nivel."],
        "timeout": [.english: "• If the 60-second timer runs out, it's Game Over!", .french: "• Si le chrono de 60 secondes atteint zéro, c'est Game Over !", .spanish: "• Si el reloj de 60 segundos llega a cero, ¡Game Over!"],
        "finalGoal": [.english: "• Clear level 60 to finish Neon Grid.", .french: "• Terminez le niveau 60 pour finir Neon Grid.", .spanish: "• Supera el nivel 60 para completar Neon Grid."],
        "tips": [.english: "Tips", .french: "Astuces", .spanish: "Consejos"],
        "tipsBody": [.english: "Play fast, watch the moving red lines and keep a freeze for when the clock gets tight.", .french: "Jouez vite, surveillez les lignes rouges mobiles et gardez un gel pour les fins de chrono serrées.", .spanish: "Juega rápido, vigila las líneas rojas móviles y guarda una congelación para cuando el reloj apriete."],
        "dontShowAgain": [.english: "Don't show again", .french: "Ne plus afficher", .spanish: "No volver a mostrar"],
        "close": [.english: "Close", .french: "Fermer", .spanish: "Cerrar"],

        // Game
        "level": [.english: "Level", .french: "Niveau", .spanish: "Nivel"],
        "score": [.english: "Score", .french: "Score", .spanish: "Puntuación"],
        "gameOver": [.english: "GAME OVER", .french: "GAME OVER", .spanish: "FIN DEL JUEGO"],
        "timeUp": [.english: "Time's up!", .french: "Temps écoulé !", .spanish: "¡Se acabó el tiempo!"],
        "noLivesLeft": [.english: "No lives left", .french: "Plus de vies", .spanish: "Sin vidas"],
        "skullHit": [.english: "You hit the white tile", .french: "Vous avez touché la tuile blanche", .spanish: "Tocaste la ficha blanca"],
        "newRecord": [.english: "NEW RECORD!", .french: "NOUVEAU RECORD !", .spanish: "¡NUEVO RÉCORD!"],
        "restart": [.english: "Restart", .french: "Recommencer", .spanish: "Reiniciar"],
        "mainMenu": [.english: "Main Menu", .french: "Menu Principal", .spanish: "Menú Principal"],
        "paused": [.english: "Paused", .french: "Pause", .spanish: "Pausa"],
        "resume": [.english: "Resume", .french: "Reprendre", .spanish: "Reanudar"],
        "music": [.english: "Music", .french: "Musique", .spanish: "Música"],
        "sounds": [.english: "Sounds", .french: "Sons", .spanish: "Sonidos"],
        "congrats": [.english: "CONGRATS!", .french: "BRAVO !", .spanish: "¡FELICIDADES!"],
        "youFinished": [.english: "You finished Neon Grid!", .french: "Vous avez terminé Neon Grid !", .spanish: "¡Completaste Neon Grid!"],
        "finalScore": [.english: "Final Score", .french: "Score Final", .spanish: "Puntuación Final"],
        "reactionTime": [.english: "Avg reaction", .french: "Réaction moyenne", .spanish: "Reacción media"],
        "topScores": [.english: "🏆 TOP SCORES 🏆", .french: "🏆 MEILLEURS SCORES 🏆", .spanish: "🏆 MEJORES PUNTUACIONES 🏆"],
        "noScores": [.english: "No scores yet!", .french: "Pas encore de scores !", .spanish: "¡Aún no hay puntuaciones!"],
        "resetConfirm": [.english: "Reset All Data?", .french: "Réinitialiser toutes les données ?", .spanish: "¿Restablecer todos los datos?"],
        "resetWarning": [.english: "This erases your scores, unlocked levels and saved game.", .french: "Cela efface vos scores, niveaux débloqués et partie sauvegardée.", .spanish: "Esto borra tus puntuaciones, niveles desbloqueados y partida guardada."],
        "cancel": [.english: "Cancel", .french: "Annuler", .spanish: "Cancelar"],
        "reset": [.english: "Reset", .french: "Réinitialiser", .spanish: "Restablecer"],
        "on": [.english: "ON", .french: "Activé", .spanish: "Activado"],
        "off": [.english: "OFF", .french: "Désactivé", .spanish: "Desactivado"],
        "backToMenu": [.english: "Back to Main Menu", .french: "Retour au Menu Principal", .spanish: "Volver al Menú Principal"],
        "levelComplete": [.english: "Level Complete!", .french: "Niveau Terminé !", .spanish: "¡Nivel Completado!"],
        "saveAndQuit": [.english: "Save & Quit", .french: "Sauvegarder et Quitter", .spanish: "Guardar y Salir"],
        "continue": [.english: "Continue", .french: "Continuer", .spanish: "Continuar"],
        "resumeGame": [.english: "Resume Game", .french: "Reprendre la Partie", .spanish: "Reanudar Partida"],
        "progressAutoSaved": [.english: "Progress is saved when you leave.", .french: "La progression est sauvegardée en quittant.", .spanish: "El progreso se guarda al salir."],
        "nextGrid": [.english: "Next level: bigger grid!", .french: "Niveau suivant : grille plus grande !", .spanish: "Siguiente nivel: ¡cuadrícula más grande!"],
    ]

    static func get(_ key: String, lang: Language) -> String {
        current[key]?[lang] ?? current[key]?[.english] ?? key
    }
}
