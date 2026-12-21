//
//  RagnarokIconButton.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Compact icon-only classic Ragnarok Online micro-button (`arw_*`, `i_plus/minus`, `btn_help`, `bt_sort`, `replay_*`).
public struct RagnarokIconButton: View {
    public enum Icon: String, Sendable, Hashable, CaseIterable {
        case arrowUp
        case arrowDown
        case arrowLeft
        case arrowRight
        case plus
        case minus
        case help
        case sort
        case play
        case pause
        case stop
    }

    var icon: Icon
    var chamferedCorners: ChamferedCorners
    var action: () -> Void

    public var body: some View {
        Button(action: action) {
            RagnarokIconButtonIconView(icon: icon)
        }
        .buttonStyle(
            RagnarokIconButtonStyle(
                chamferedCorners: chamferedCorners
            )
        )
        .accessibilityLabel(accessibilityTitle)
    }

    private var accessibilityTitle: String {
        switch icon {
        case .arrowUp: "Up"
        case .arrowDown: "Down"
        case .arrowLeft: "Left"
        case .arrowRight: "Right"
        case .plus: "Increase"
        case .minus: "Decrease"
        case .help: "Help"
        case .sort: "Sort"
        case .play: "Play"
        case .pause: "Pause"
        case .stop: "Stop"
        }
    }

    public init(_ icon: Icon, action: @escaping () -> Void) {
        self.icon = icon
        self.chamferedCorners = .all
        self.action = action
    }

    init(_ icon: Icon, chamferedCorners: ChamferedCorners, action: @escaping () -> Void) {
        self.icon = icon
        self.chamferedCorners = chamferedCorners
        self.action = action
    }
}

// MARK: - Internal Style & Vector Icons

private struct RagnarokIconButtonStyle: ButtonStyle {
    var chamferedCorners: ChamferedCorners

    func makeBody(configuration: Configuration) -> some View {
        RagnarokIconButtonBody(
            configuration: configuration,
            chamferedCorners: chamferedCorners
        )
    }
}

private struct RagnarokIconButtonBody: View {
    var configuration: ButtonStyle.Configuration
    var chamferedCorners: ChamferedCorners

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false

    var body: some View {
        let chamfer: CGFloat = metrics.isLarge ? 3 : 2
        configuration.label
            .foregroundStyle(iconColor)
            .frame(width: sideLength * 0.56, height: sideLength * 0.56)
            .offset(
                x: configuration.isPressed && isEnabled ? 0.5 : 0,
                y: configuration.isPressed && isEnabled ? 0.5 : 0
            )
            .frame(width: sideLength, height: sideLength)
            .background {
                GelSurface(
                    tone: surfaceTone,
                    chamfer: chamfer,
                    corners: chamferedCorners
                )
            }
            .contentShape(ChamferedRectangle(chamfer: chamfer, corners: chamferedCorners))
            .onHover { hovering in
                isHovering = hovering
            }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var surfaceTone: GelSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        if configuration.isPressed || isHovering {
            return .iceBlue
        }
        return .silver
    }

    private var iconColor: Color {
        if !isEnabled {
            return RagnarokColor.textDisabled
        }
        if configuration.isPressed || isHovering {
            return RagnarokColor.textAccent
        }
        return Color(#colorLiteral(red: 0.16, green: 0.24, blue: 0.42, alpha: 1))
    }

    private var sideLength: CGFloat {
        metrics.buttonHeight
    }
}

struct RagnarokIconButtonIconView: View {
    var icon: RagnarokIconButton.Icon

    var body: some View {
        switch icon {
        case .arrowUp:
            TriangleArrowShape(direction: .up).fill()
        case .arrowDown:
            TriangleArrowShape(direction: .down).fill()
        case .arrowLeft:
            TriangleArrowShape(direction: .left).fill()
        case .arrowRight:
            TriangleArrowShape(direction: .right).fill()
        case .plus:
            PlusMinusShape(isPlus: true)
                .stroke(style: StrokeStyle(lineWidth: 1.8, lineCap: .square))
        case .minus:
            PlusMinusShape(isPlus: false)
                .stroke(style: StrokeStyle(lineWidth: 1.8, lineCap: .square))
        case .help:
            HelpGlyphView()
        case .sort:
            SortGridShape().fill()
        case .play:
            TriangleArrowShape(direction: .right).fill()
                .padding(.leading, 1)
        case .pause:
            PauseBarsShape().fill()
        case .stop:
            RoundedRectangle(cornerRadius: 1, style: .continuous).fill()
                .padding(1.5)
        }
    }
}

private struct TriangleArrowShape: Shape {
    enum Direction {
        case up, down, left, right
    }

    var direction: Direction

    func path(in rect: CGRect) -> Path {
        let insetX = rect.width * 0.14
        let insetY = rect.height * 0.14
        let box = rect.insetBy(dx: insetX, dy: insetY)

        var path = Path()
        switch direction {
        case .up:
            path.move(to: CGPoint(x: box.midX, y: box.minY))
            path.addLine(to: CGPoint(x: box.maxX, y: box.maxY))
            path.addLine(to: CGPoint(x: box.minX, y: box.maxY))
        case .down:
            path.move(to: CGPoint(x: box.minX, y: box.minY))
            path.addLine(to: CGPoint(x: box.maxX, y: box.minY))
            path.addLine(to: CGPoint(x: box.midX, y: box.maxY))
        case .left:
            path.move(to: CGPoint(x: box.minX, y: box.midY))
            path.addLine(to: CGPoint(x: box.maxX, y: box.minY))
            path.addLine(to: CGPoint(x: box.maxX, y: box.maxY))
        case .right:
            path.move(to: CGPoint(x: box.minX, y: box.minY))
            path.addLine(to: CGPoint(x: box.maxX, y: box.midY))
            path.addLine(to: CGPoint(x: box.minX, y: box.maxY))
        }
        path.closeSubpath()
        return path
    }
}

private struct PlusMinusShape: Shape {
    var isPlus: Bool

    func path(in rect: CGRect) -> Path {
        let inset = rect.width * 0.15
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + inset, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.midY))
        if isPlus {
            path.move(to: CGPoint(x: rect.midX, y: rect.minY + inset))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - inset))
        }
        return path
    }
}

private struct HelpGlyphView: View {
    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                HelpHookShape()
                    .stroke(style: StrokeStyle(lineWidth: max(1.4, side * 0.17), lineCap: .round, lineJoin: .round))
                Circle()
                    .frame(width: max(1.6, side * 0.19), height: max(1.6, side * 0.19))
                    .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.86)
            }
        }
    }
}

private struct HelpHookShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let radius = rect.width * 0.25
        let arcCenter = CGPoint(x: cx, y: rect.minY + rect.height * 0.28)
        path.addArc(
            center: arcCenter,
            radius: radius,
            startAngle: .degrees(185),
            endAngle: .degrees(20),
            clockwise: false
        )
        path.addCurve(
            to: CGPoint(x: cx, y: rect.minY + rect.height * 0.64),
            control1: CGPoint(x: arcCenter.x + radius, y: rect.minY + rect.height * 0.48),
            control2: CGPoint(x: cx, y: rect.minY + rect.height * 0.50)
        )
        return path
    }
}

private struct SortGridShape: Shape {
    func path(in rect: CGRect) -> Path {
        let gap = max(1.2, rect.width * 0.14)
        let cellW = (rect.width - gap) / 2
        let cellH = (rect.height - gap) / 2

        var path = Path()
        for row in 0..<2 {
            for col in 0..<2 {
                let origin = CGPoint(
                    x: rect.minX + CGFloat(col) * (cellW + gap),
                    y: rect.minY + CGFloat(row) * (cellH + gap)
                )
                path.addRect(CGRect(origin: origin, size: CGSize(width: cellW, height: cellH)))
            }
        }
        return path
    }
}

private struct PauseBarsShape: Shape {
    func path(in rect: CGRect) -> Path {
        let insetY = rect.height * 0.12
        let barW = rect.width * 0.28
        let gap = rect.width * 0.16
        let startX = rect.midX - barW - gap / 2

        var path = Path()
        path.addRect(CGRect(x: startX, y: rect.minY + insetY, width: barW, height: rect.height - insetY * 2))
        path.addRect(CGRect(x: startX + barW + gap, y: rect.minY + insetY, width: barW, height: rect.height - insetY * 2))
        return path
    }
}
