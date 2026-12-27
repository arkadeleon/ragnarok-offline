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
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var surfaceTone: GelSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        return configuration.isPressed ? .iceBlue : .silver
    }

    private var iconColor: Color {
        if !isEnabled {
            return RagnarokColor.textDisabled
        }
        if configuration.isPressed {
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
            RagnarokSymbol(.triangleUp)
                .fill()
                .padding(1.5)
        case .arrowDown:
            RagnarokSymbol(.triangleDown)
                .fill()
                .padding(1.5)
        case .arrowLeft:
            RagnarokSymbol(.triangleLeft)
                .fill()
                .padding(1.5)
        case .arrowRight:
            RagnarokSymbol(.triangleRight)
                .fill()
                .padding(1.5)
        case .plus:
            RagnarokSymbol(.plus)
                .fill()
                .padding(1.5)
        case .minus:
            RagnarokSymbol(.minus)
                .fill()
                .padding(1.5)
        case .help:
            HelpGlyphView()
        case .sort:
            RagnarokSymbol(.sort)
                .fill()
        case .play:
            RagnarokSymbol(.triangleRight)
                .fill()
                .padding(1.5)
                .padding(.leading, 1)
        case .pause:
            RagnarokSymbol(.pause)
                .fill()
        case .stop:
            RagnarokSymbol(.stop)
                .fill()
                .padding(1.5)
        }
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
