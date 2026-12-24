//
//  RagnarokToastBanner.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/24.
//

import SwiftUI

/// Classic Ragnarok Online lightweight notification banner with optional dismiss control.
public struct RagnarokToastBanner: View {
    public enum Tone: Sendable, Hashable {
        /// Classic ice-blue informational banner.
        case blue
        /// Classic mint-green confirmation banner.
        case green
        /// Classic amber warning banner.
        case yellow
        /// Classic rose-red error banner.
        case red
        /// Subtle neutral silver banner.
        case neutral
    }

    private var title: Text
    private var message: Text?
    private var tone: Tone
    private var onDismiss: (() -> Void)?

    @Environment(\.controlSize) private var controlSize

    public var body: some View {
        let shape = ChamferedRectangle(chamfer: RagnarokMetrics.windowCornerRadius)

        HStack(alignment: message == nil ? .center : .top, spacing: metrics.isLarge ? 10 : 8) {
            RagnarokStatusDot(tone: statusDotTone)
                .padding(.top, message == nil ? 0 : (metrics.isLarge ? 3 : 2))

            VStack(alignment: .leading, spacing: metrics.isLarge ? 3 : 2) {
                title
                    .font(metrics.font.body)
                    .fontWeight(message == nil ? .regular : .medium)
                    .foregroundStyle(.ragnarokTextPrimary)
                    .lineLimit(2)

                if let message {
                    message
                        .font(metrics.font.caption)
                        .foregroundStyle(.ragnarokTextSecondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)

            if let onDismiss {
                ToastCloseButton(action: onDismiss)
            }
        }
        .padding(.horizontal, metrics.isLarge ? 12 : 9)
        .padding(.vertical, metrics.isLarge ? 10 : 7)
        .background {
            PinstripeSurface(
                primaryColor: surfacePrimaryColor,
                stripeColor: surfaceStripeColor
            )
            .clipShape(shape)
        }
        .overlay {
            shape
                .strokeBorder(borderColor, lineWidth: RagnarokMetrics.borderWidth)
        }
        .shadow(color: Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.14)), radius: 4, x: 0, y: 2)
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var statusDotTone: RagnarokStatusDot.Tone {
        switch tone {
        case .blue: .blue
        case .green: .green
        case .yellow: .yellow
        case .red: .red
        case .neutral: .neutral
        }
    }

    private var surfacePrimaryColor: Color {
        switch tone {
        case .blue:
            Color(#colorLiteral(red: 0.9764705882, green: 0.9882352941, blue: 1, alpha: 1))
        case .green:
            Color(#colorLiteral(red: 0.9764705882, green: 0.9960784314, blue: 0.9764705882, alpha: 1))
        case .yellow:
            Color(#colorLiteral(red: 1, green: 0.9921568627, blue: 0.9647058824, alpha: 1))
        case .red:
            Color(#colorLiteral(red: 1, green: 0.9764705882, blue: 0.9803921569, alpha: 1))
        case .neutral:
            .ragnarokSurface
        }
    }

    private var surfaceStripeColor: Color {
        switch tone {
        case .blue:
            Color(#colorLiteral(red: 0.937254902, green: 0.9607843137, blue: 0.9960784314, alpha: 1))
        case .green:
            Color(#colorLiteral(red: 0.9333333333, green: 0.9764705882, blue: 0.9333333333, alpha: 1))
        case .yellow:
            Color(#colorLiteral(red: 0.9882352941, green: 0.968627451, blue: 0.9098039216, alpha: 1))
        case .red:
            Color(#colorLiteral(red: 0.9882352941, green: 0.937254902, blue: 0.9450980392, alpha: 1))
        case .neutral:
            .ragnarokSurfaceSubtle
        }
    }

    private var borderColor: Color {
        switch tone {
        case .blue:
            .ragnarokBorderAccent
        case .green:
            Color(#colorLiteral(red: 0.5333333333, green: 0.6901960784, blue: 0.5490196078, alpha: 1))
        case .yellow:
            Color(#colorLiteral(red: 0.7882352941, green: 0.7019607843, blue: 0.4431372549, alpha: 1))
        case .red:
            Color(#colorLiteral(red: 0.7960784314, green: 0.5647058824, blue: 0.6, alpha: 1))
        case .neutral:
            .ragnarokBorder
        }
    }

    public init(
        _ titleKey: LocalizedStringKey,
        message: LocalizedStringKey? = nil,
        tone: Tone = .blue,
        onDismiss: (() -> Void)? = nil
    ) {
        self.title = Text(titleKey)
        self.message = message.map { Text($0) }
        self.tone = tone
        self.onDismiss = onDismiss
    }

    public init<S: StringProtocol>(
        _ title: S,
        message: String? = nil,
        tone: Tone = .blue,
        onDismiss: (() -> Void)? = nil
    ) {
        self.title = Text(title)
        self.message = message.map { Text($0) }
        self.tone = tone
        self.onDismiss = onDismiss
    }
}

public extension View {
    /// Presents a transient `RagnarokToastBanner` anchored to the top or bottom edge, auto-dismissing after `duration`.
    func ragnarokToast(
        isPresented: Binding<Bool>,
        title: LocalizedStringKey,
        message: LocalizedStringKey? = nil,
        tone: RagnarokToastBanner.Tone = .blue,
        edge: VerticalEdge = .top,
        duration: Duration? = .seconds(3)
    ) -> some View {
        modifier(
            ToastModifier(
                isPresented: isPresented,
                title: title,
                message: message,
                tone: tone,
                edge: edge,
                duration: duration
            )
        )
    }
}

// MARK: - Internal Implementation

private struct ToastModifier: ViewModifier {
    @Binding var isPresented: Bool
    var title: LocalizedStringKey
    var message: LocalizedStringKey?
    var tone: RagnarokToastBanner.Tone
    var edge: VerticalEdge
    var duration: Duration?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: edge == .top ? .top : .bottom) {
                if isPresented {
                    RagnarokToastBanner(title, message: message, tone: tone) {
                        dismiss()
                    }
                    .padding(.horizontal, 12)
                    .padding(edge == .top ? .top : .bottom, 12)
                    .transition(bannerTransition)
                    .task(id: isPresented) {
                        guard let duration else { return }
                        try? await Task.sleep(for: duration)
                        guard !Task.isCancelled else { return }
                        dismiss()
                    }
                }
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: isPresented)
    }

    private var bannerTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }
        return .move(edge: edge == .top ? .top : .bottom).combined(with: .opacity)
    }

    private func dismiss() {
        withAnimation(reduceMotion ? nil : .easeIn(duration: 0.16)) {
            isPresented = false
        }
    }
}

private struct ToastCloseButton: View {
    var action: () -> Void

    @Environment(\.controlSize) private var controlSize

    @State private var isHovering = false

    var body: some View {
        let size: CGFloat = metrics.isLarge ? 18 : 14

        Button(action: action) {
            ToastCloseCrossShape()
                .stroke(
                    isHovering ? .ragnarokTextAccent : .ragnarokTextSecondary,
                    style: StrokeStyle(lineWidth: metrics.isLarge ? 1.5 : 1.2, lineCap: .square)
                )
                .frame(width: size * 0.45, height: size * 0.45)
                .frame(width: size, height: size)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Dismiss")
        .onHover { hovering in
            isHovering = hovering
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }
}

private struct ToastCloseCrossShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}
