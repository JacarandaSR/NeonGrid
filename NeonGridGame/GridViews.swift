//
//  GridViews.swift
//  NeonGrid
//
//  Board and tiles. Cells are stateless and cheap so a 10x10 grid stays smooth.
//

import SwiftUI

struct GridBoardView: View {
    let gridSize: Int
    let cells: [Int: CellState]
    let crossMode: Bool
    let onTap: (Int) -> Void

    private let spacing: CGFloat = 4
    private let padding: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cellSize = (side - padding * 2 - spacing * CGFloat(gridSize - 1)) / CGFloat(gridSize)

            VStack(spacing: spacing) {
                ForEach(0..<gridSize, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<gridSize, id: \.self) { col in
                            let pos = row * gridSize + col
                            GridCell(state: cells[pos] ?? .empty, crossMode: crossMode)
                                .frame(width: cellSize, height: cellSize)
                                .contentShape(Rectangle())
                                .onTapGesture { onTap(pos) }
                        }
                    }
                }
            }
            .padding(padding)
            .background(Color.black.opacity(0.35))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.cyan.opacity(0.35), lineWidth: 1))
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Neon Grid board")
    }
}

struct GridCell: View {
    let state: CellState
    let crossMode: Bool

    static func color(for state: CellState) -> Color {
        switch state {
        case .empty: return .white
        case .green: return .green
        case .violet: return .yellow
        case .red, .patternRed: return .red
        case .heart: return .pink
        case .freeze: return .cyan
        case .explosion: return .orange
        case .skull: return .white
        }
    }

    private var symbol: String? {
        switch state {
        case .heart: return "heart.fill"
        case .freeze: return "snowflake"
        case .explosion: return "burst.fill"
        case .skull: return "xmark.octagon.fill"
        default: return nil
        }
    }

    var body: some View {
        let color = Self.color(for: state)
        let isEmpty = state == .empty

        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white.opacity(0.05))

            if !isEmpty {
                if crossMode {
                    CrossShape()
                        .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .padding(6)
                        .shadow(color: color.opacity(0.8), radius: 5)
                } else {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color.opacity(state == .patternRed ? 0.55 : 0.8))
                        .shadow(color: color.opacity(0.8), radius: 6)
                }

                if let symbol = symbol {
                    GeometryReader { geo in
                        Image(systemName: symbol)
                            .font(.system(size: geo.size.width * 0.42, weight: .bold))
                            .foregroundColor(state == .skull ? .black : .white)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
        }
        .scaleEffect(isEmpty ? 0.94 : 1)
        .animation(.easeOut(duration: 0.12), value: state)
    }
}

struct CrossShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}
