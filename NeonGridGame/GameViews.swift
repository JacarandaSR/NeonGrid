//
//  GameViews.swift
//  NeonGridGame
//
//  Game Views and Components
//

import SwiftUI
import UIKit
import AVFoundation
import CoreHaptics
import GoogleMobileAds

// =====================================================
// MARK: - High Scores View
// =====================================================

struct HighScoresView: View {
    let highScores: [HighScore]
    @AppStorage("Language") private var language: String = "en"
    @Environment(\.dismiss) var dismiss

    var lang: Language { Language(rawValue: language) ?? .english }

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.black, Color.cyan.opacity(0.15)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text(LocalizedStrings.get("topScores", lang: lang))
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(.yellow)
                    .shadow(color: .yellow, radius: 10)

                if highScores.isEmpty {
                    Text(LocalizedStrings.get("noScores", lang: lang))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.vertical, 40)
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(highScores.enumerated()), id: \.offset) { index, entry in
                            HStack {
                                Text("#\(index + 1)")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(index == 0 ? .yellow : index == 1 ? .gray : index == 2 ? .orange : .white)
                                    .frame(width: 40)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(LocalizedStrings.get("score", lang: lang)): \(entry.score)")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.cyan)
                                    Text("\(LocalizedStrings.get("level", lang: lang)): \(entry.level)")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                }

                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }

                Spacer()

                Button(LocalizedStrings.get("close", lang: lang)) {
                    dismiss()
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.cyan.opacity(0.25))
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding()
        }
        .navigationBarHidden(true)
    }
}

// =====================================================
// MARK: - Level Select View
// =====================================================

struct LevelSelectView: View {
    let maxLevel: Int
    @AppStorage("Language") private var language: String = "en"
    @Environment(\.dismiss) var dismiss
    @State private var selectedLevel = 10
    @State private var showGame = false

    var lang: Language { Language(rawValue: language) ?? .english }

    var availableLevels: [Int] {
        var levels: [Int] = []
        for i in stride(from: 10, through: maxLevel, by: 10) {
            levels.append(i)
        }
        return levels
    }

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.black, Color.purple.opacity(0.15)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            if showGame {
                ContentView(startingLevel: selectedLevel)
            } else {
                VStack(spacing: 20) {
                    Text("⚡ \(LocalizedStrings.get("jumpToLevel", lang: lang)) ⚡")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(.purple)
                        .shadow(color: .purple, radius: 10)

                    Text("\(LocalizedStrings.get("level", lang: lang)) \(maxLevel)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.cyan)

                    VStack(spacing: 12) {
                        ForEach(availableLevels, id: \.self) { level in
                            Button {
                                selectedLevel = level
                                Haptics.tapLight()
                            } label: {
                                HStack {
                                    Image(systemName: selectedLevel == level ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(selectedLevel == level ? .purple : .white.opacity(0.5))

                                    Text("\(LocalizedStrings.get("level", lang: lang)) \(level)")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(selectedLevel == level ? .purple : .white)

                                    Spacer()
                                }
                                .padding()
                                .background(Color.white.opacity(selectedLevel == level ? 0.1 : 0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }

                    Spacer()

                    HStack(spacing: 12) {
                        Button(LocalizedStrings.get("cancel", lang: lang)) {
                            dismiss()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        Button(LocalizedStrings.get("play", lang: lang)) {
                            Haptics.tapMedium()
                            showGame = true
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple.opacity(0.25))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
    }
}

// =====================================================
// MARK: - Test Shapes Select View
// =====================================================

struct TestShapesSelectView: View {
    @AppStorage("Language") private var language: String = "en"
    @Environment(\.dismiss) var dismiss
    @State private var selectedLevel = 1
    @State private var showGame = false

    var lang: Language { Language(rawValue: language) ?? .english }

    let shapeLevels = [
        (1, "4x4"),
        (11, "5x5"),
        (21, "6x6"),
        (31, "7x7"),
        (41, "8x8"),
        (51, "10x10")
    ]

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.black, Color.cyan.opacity(0.15)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            if showGame {
                ContentView(startingLevel: selectedLevel)
            } else {
                VStack(spacing: 16) {
                    Text("🧪 \(LocalizedStrings.get("testAllShapes", lang: lang)) 🧪")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(.cyan)
                        .shadow(color: .cyan, radius: 10)

                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(shapeLevels, id: \.0) { level, gridSize in
                                Button {
                                    selectedLevel = level
                                    Haptics.tapLight()
                                } label: {
                                    HStack {
                                        Image(systemName: selectedLevel == level ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(selectedLevel == level ? .cyan : .white.opacity(0.5))

                                        Text("\(LocalizedStrings.get("level", lang: lang)) \(level): \(gridSize)")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(selectedLevel == level ? .cyan : .white)

                                        Spacer()
                                    }
                                    .padding()
                                    .background(Color.white.opacity(selectedLevel == level ? 0.1 : 0.05))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    HStack(spacing: 12) {
                        Button(LocalizedStrings.get("cancel", lang: lang)) {
                            dismiss()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        Button(LocalizedStrings.get("play", lang: lang)) {
                            Haptics.tapMedium()
                            showGame = true
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.cyan.opacity(0.25))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
    }
}

// Continued in ContentView.swift...
