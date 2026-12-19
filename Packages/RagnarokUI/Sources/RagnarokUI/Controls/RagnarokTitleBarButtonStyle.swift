//
//  RagnarokTitleBarButtonStyle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Classic circular orb button style for window title bars (`sys_base_*`, `sys_mini_*`, `sys_close_*`).
public struct RagnarokTitleBarButtonStyle: ButtonStyle {
    public enum Tone: Sendable, Hashable {
        case iceBlue
        case silver
    }

    var tone: Tone

    public init(tone: Tone = .iceBlue) {
        self.tone = tone
    }

    public func makeBody(configuration: Configuration) -> some View {
        RagnarokTitleBarButtonBody(configuration: configuration, tone: tone)
    }
}

extension ButtonStyle where Self == RagnarokTitleBarButtonStyle {
    /// Classic ice-blue orb button style for window title bars.
    public static var ragnarokTitleBar: RagnarokTitleBarButtonStyle {
        RagnarokTitleBarButtonStyle(tone: .iceBlue)
    }
}

/// Ready-to-use classic title-bar orb button with vector-drawn glyphs (no SF Symbols).
public struct RagnarokTitleBarButton: View {
    public enum Kind: String, Sendable, Hashable, CaseIterable {
        case status
        case minimize
        case close
        case lock
        case unlock
        case collapse
        case expand
    }

    var kind: Kind
    var tone: RagnarokTitleBarButtonStyle.Tone
    var action: () -> Void

    public var body: some View {
        Button(action: action) {
            RagnarokTitleBarGlyph(kind: kind)
        }
        .buttonStyle(RagnarokTitleBarButtonStyle(tone: tone))
        .accessibilityLabel(accessibilityTitle)
    }

    private var accessibilityTitle: String {
        switch kind {
        case .status: "Window Menu"
        case .minimize: "Minimize"
        case .close: "Close"
        case .lock: "Lock"
        case .unlock: "Unlock"
        case .collapse: "Collapse"
        case .expand: "Expand"
        }
    }

    public init(
        _ kind: Kind,
        tone: RagnarokTitleBarButtonStyle.Tone = .iceBlue,
        action: @escaping () -> Void
    ) {
        self.kind = kind
        self.tone = tone
        self.action = action
    }
}

// MARK: - Internal Implementation

private struct RagnarokTitleBarButtonBody: View {
    var configuration: ButtonStyle.Configuration
    var tone: RagnarokTitleBarButtonStyle.Tone

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false

    var body: some View {
        configuration.label
            .foregroundStyle(glyphColor)
            .shadow(
                color: Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.45)),
                radius: 0,
                x: 0.3,
                y: 0.3
            )
            .frame(width: metrics.titleBarOrbSize, height: metrics.titleBarOrbSize)
            .background {
                OrbSurface(
                    tone: orbTone,
                    isPressed: configuration.isPressed && isEnabled
                )
            }
            .padding(metrics.isLarge ? 0 : 2)
            .contentShape(Rectangle())
            .ragnarokTouchTarget()
            .onHover { hovering in
                isHovering = hovering
            }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var orbTone: OrbSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        switch tone {
        case .iceBlue:
            return .iceBlue
        case .silver:
            return isHovering ? .iceBlue : .silver
        }
    }

    private var glyphColor: Color {
        if !isEnabled {
            return RagnarokColor.textDisabled
        }
        if configuration.isPressed {
            return Color(#colorLiteral(red: 0.2823529412, green: 0.3882352941, blue: 0.5568627451, alpha: 1))
        }
        return Color(#colorLiteral(red: 0.0352941176, green: 0.137254902, blue: 0.3529411765, alpha: 1))
    }
}

struct RagnarokTitleBarGlyph: View {
    var kind: RagnarokTitleBarButton.Kind

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let primaryInset = side * 0.28
            let detailInset = side * 0.25
            let primaryStroke = max(1.2, side * 0.135)
            let detailStroke = max(1.0, side * 0.11)

            ZStack {
                switch kind {
                case .status:
                    Color.clear
                case .minimize:
                    MinimizeGlyphShape()
                        .stroke(style: StrokeStyle(lineWidth: primaryStroke, lineCap: .square))
                        .padding(primaryInset)
                case .close:
                    CloseGlyphShape()
                        .stroke(style: StrokeStyle(lineWidth: primaryStroke, lineCap: .round))
                        .padding(primaryInset)
                case .lock:
                    LockGlyphShape(isUnlocked: false)
                        .stroke(style: StrokeStyle(lineWidth: detailStroke, lineCap: .round, lineJoin: .round))
                        .padding(detailInset)
                case .unlock:
                    LockGlyphShape(isUnlocked: true)
                        .stroke(style: StrokeStyle(lineWidth: detailStroke, lineCap: .round, lineJoin: .round))
                        .padding(detailInset)
                case .collapse:
                    DoubleChevronGlyphShape(pointingUp: true)
                        .stroke(style: StrokeStyle(lineWidth: detailStroke, lineCap: .round, lineJoin: .round))
                        .padding(detailInset)
                case .expand:
                    DoubleChevronGlyphShape(pointingUp: false)
                        .stroke(style: StrokeStyle(lineWidth: detailStroke, lineCap: .round, lineJoin: .round))
                        .padding(detailInset)
                }
            }
        }
    }
}

private struct MinimizeGlyphShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

private struct CloseGlyphShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

private struct LockGlyphShape: Shape {
    var isUnlocked: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let bodyTop = rect.minY + rect.height * 0.45
        let bodyRect = CGRect(
            x: rect.minX + rect.width * 0.12,
            y: bodyTop,
            width: rect.width * 0.76,
            height: rect.height * 0.55
        )
        path.addRect(bodyRect)

        let shackleRadius = rect.width * 0.24
        let shackleCenter = CGPoint(x: rect.midX, y: bodyTop)
        if isUnlocked {
            path.addArc(
                center: CGPoint(x: shackleCenter.x + shackleRadius * 0.35, y: shackleCenter.y),
                radius: shackleRadius,
                startAngle: .degrees(180),
                endAngle: .degrees(320),
                clockwise: false
            )
        } else {
            path.addArc(
                center: shackleCenter,
                radius: shackleRadius,
                startAngle: .degrees(180),
                endAngle: .degrees(0),
                clockwise: false
            )
        }

        return path
    }
}

private struct DoubleChevronGlyphShape: Shape {
    var pointingUp: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midX = rect.midX
        let stepY = rect.height * 0.32
        let tipOffset = rect.height * 0.24

        for row in 0..<2 {
            let baseY = rect.minY + rect.height * 0.32 + CGFloat(row) * stepY
            if pointingUp {
                path.move(to: CGPoint(x: rect.minX + rect.width * 0.1, y: baseY + tipOffset))
                path.addLine(to: CGPoint(x: midX, y: baseY - tipOffset * 0.6))
                path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.1, y: baseY + tipOffset))
            } else {
                path.move(to: CGPoint(x: rect.minX + rect.width * 0.1, y: baseY - tipOffset * 0.6))
                path.addLine(to: CGPoint(x: midX, y: baseY + tipOffset))
                path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.1, y: baseY - tipOffset * 0.6))
            }
        }
        return path
    }
}
