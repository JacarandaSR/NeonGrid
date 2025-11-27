//
//  GridViews.swift
//  NeonGridGame
//
//  Grid Components and Cell Views
//

import SwiftUI
import CoreHaptics

// =====================================================
// MARK: - Morphological Grid
// =====================================================

struct MorphGridView: View {
    let level: Int
    let validPositions: Set<Int>
    let cellStates: [Int: CellState]
    let onTap: (Int) -> Void
    let crossMode: Bool

    var boardShape: BoardShape { BoardShape.forLevel(level) }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cellW = (w - CGFloat(gridColumns - 1) * 3 - 16) / CGFloat(gridColumns)
            let cellH = (h - CGFloat(gridRows - 1) * 3 - 16) / CGFloat(gridRows)
            let cellSize = min(cellW, cellH)

            VStack(spacing: 3) {
                ForEach(0..<gridRows, id: \.self) { row in
                    rowView(row: row, cellSize: cellSize)
                }
            }
            .padding(8)
            .background(Color.black.opacity(0.25))
            .cornerRadius(12)
            .shadow(color: .cyan.opacity(0.45), radius: 8)
        }
    }

    @ViewBuilder
    func rowView(row: Int, cellSize: CGFloat) -> some View {
        HStack(spacing: 3) {
            ForEach(0..<gridColumns, id: \.self) { col in
                let pos = row * gridColumns + col
                if validPositions.contains(pos) {
                    MorphCell(
                        cellState: cellStates[pos] ?? .empty,
                        shape: crossMode ? AnyShape(CrossShapeCell()) : AnyShape(RoundedRectangle(cornerRadius: 4)),
                        onTap: { onTap(pos) },
                        isCrossMode: crossMode
                    )
                    .frame(width: cellSize, height: cellSize)
                } else {
                    Color.clear
                        .frame(width: cellSize, height: cellSize)
                }
            }
        }
    }
}

// =====================================================
// MARK: - MorphCell
// =====================================================

struct MorphCell: View {
    let cellState: CellState
    let shape: AnyShape
    let onTap: () -> Void
    let isCrossMode: Bool

    @State private var isTapped = false
    @State private var glowPulse = false
    @State private var neonFlicker = false
    @State private var hapticEngine: CHHapticEngine?

    var baseColor: Color {
        switch cellState {
        case .empty: return Color.white.opacity(0.08)
        case .green: return Color.green
        case .violet: return Color.yellow  // Jaune pour les doubles tap ✨
        case .red, .patternRed: return Color.red
        case .heart: return Color.purple  // Rose pour les vies ❤️
        case .freeze: return Color.cyan
        case .explosion: return Color.orange
        case .skull: return Color.white
        }
    }

    var body: some View {
        Button {
            triggerHaptic()
            withAnimation(.easeOut(duration: 0.15)) { isTapped = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { isTapped = false }
            onTap()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    .background(Color.black.opacity(0.3))

                if isCrossMode {
                    shape
                        .stroke(baseColor, lineWidth: 3)
                        .shadow(color: baseColor.opacity(0.6), radius: glowPulse && cellState != .empty ? 6 : 2)
                        .shadow(color: baseColor.opacity(0.2), radius: glowPulse && cellState != .empty ? 10 : 4)
                        .opacity(neonFlicker && cellState != .empty ? 0.3 : (cellState == .empty ? 0.1 : 1.0))
                        .scaleEffect(isTapped ? 0.95 : 1.0)
                } else {
                    shape
                        .foregroundStyle(baseColor.opacity(0.7))
                        .shadow(color: baseColor.opacity(0.5), radius: glowPulse && cellState != .empty ? 6 : 2)
                        .shadow(color: baseColor.opacity(0.2), radius: glowPulse && cellState != .empty ? 10 : 4)
                        .opacity(neonFlicker && cellState != .empty ? 0.5 : (cellState == .empty ? 0.08 : 1.0))
                        .scaleEffect(isTapped ? 0.95 : 1.0)
                }
            }
            .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: glowPulse)
            .onAppear {
                glowPulse = true
                prepareHaptics()

                Timer.scheduledTimer(withTimeInterval: Double.random(in: 3.5...5.5), repeats: true) { _ in
                    guard self.cellState != .empty else { return }

                    withAnimation(.easeInOut(duration: 0.1)) {
                        neonFlicker = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(.easeInOut(duration: 0.1)) {
                            neonFlicker = false
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        withAnimation(.easeInOut(duration: 0.08)) {
                            neonFlicker = true
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.42) {
                        withAnimation(.easeInOut(duration: 0.08)) {
                            neonFlicker = false
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    func prepareHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
        } catch {
            print("Haptic engine error: \(error.localizedDescription)")
        }
    }

    func triggerHaptic() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }

        let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.6)
        let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
        let event = CHHapticEvent(eventType: .hapticTransient,
                                  parameters: [intensity, sharpness],
                                  relativeTime: 0)
        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try hapticEngine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            print("Haptic error: \(error.localizedDescription)")
        }
    }
}

// =====================================================
// MARK: - Cell Shapes
// =====================================================

struct AnyShape: Shape {
    private let pathBuilder: @Sendable (CGRect) -> Path

    init<S: Shape>(_ shape: S) {
        self.pathBuilder = { rect in shape.path(in: rect) }
    }

    func path(in rect: CGRect) -> Path {
        pathBuilder(rect)
    }
}

struct CrossShapeCell: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        let lineWidth: CGFloat = rect.width * 0.15
        let inset = rect.width * 0.1

        path.move(to: CGPoint(x: rect.minX + inset, y: rect.minY + inset))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY - inset))

        path.move(to: CGPoint(x: rect.maxX - inset, y: rect.minY + inset))
        path.addLine(to: CGPoint(x: rect.minX + inset, y: rect.maxY - inset))

        return path.strokedPath(.init(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
    }
}
