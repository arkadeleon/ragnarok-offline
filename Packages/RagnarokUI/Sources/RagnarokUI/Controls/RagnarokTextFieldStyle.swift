//
//  RagnarokTextFieldStyle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Classic Ragnarok Online inset single-line text field style (`txtbox_l/m/r`), compatible with both `TextField` and `SecureField`.
public struct RagnarokTextFieldStyle: TextFieldStyle {
    public init() {
    }

    public func _body(configuration: TextField<Self._Label>) -> some View {
        configuration.modifier(RagnarokTextFieldBodyModifier())
    }
}

extension TextFieldStyle where Self == RagnarokTextFieldStyle {
    /// Classic Ragnarok Online inset text field style.
    public static var ragnarok: RagnarokTextFieldStyle {
        RagnarokTextFieldStyle()
    }
}

/// Classic Ragnarok Online password field (`win_login`) with an optional vector visibility toggle.
public struct RagnarokSecureField: View {
    var prompt: String
    @Binding var text: String
    var showsRevealButton: Bool

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isRevealed = false
    @State private var isRevealHovering = false
    @FocusState private var isFocused: Bool

    public var body: some View {
        HStack(spacing: metrics.isLarge ? 6 : 4) {
            Group {
                if isRevealed {
                    TextField(prompt, text: $text)
                } else {
                    SecureField(prompt, text: $text)
                }
            }
            .textFieldStyle(.plain)
            .font(metrics.font.body)
            .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
            .focused($isFocused)

            if showsRevealButton {
                Button {
                    isRevealed.toggle()
                } label: {
                    PasswordEyeShape(isSlashed: !isRevealed)
                        .stroke(
                            revealIconColor,
                            style: StrokeStyle(lineWidth: metrics.isLarge ? 1.5 : 1.2, lineCap: .round, lineJoin: .round)
                        )
                        .frame(width: iconSize, height: iconSize)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    isRevealHovering = hovering
                }
                .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
            }
        }
        .padding(.horizontal, metrics.isLarge ? 10 : 6)
        .frame(height: metrics.textFieldHeight)
        .background {
            InsetSurface(isFocused: isFocused)
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var iconSize: CGFloat {
        metrics.isLarge ? 16 : 12
    }

    private var revealIconColor: Color {
        if !isEnabled {
            return .ragnarokTextDisabled
        }
        return isRevealHovering ? .ragnarokTextAccent : .ragnarokTextSecondary
    }

    public init(
        _ prompt: String,
        text: Binding<String>,
        showsRevealButton: Bool = true
    ) {
        self.prompt = prompt
        self._text = text
        self.showsRevealButton = showsRevealButton
    }
}

// MARK: - Internal Implementation

private struct RagnarokTextFieldBodyModifier: ViewModifier {
    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @FocusState private var isFocused: Bool

    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .font(metrics.font.body)
            .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
            .focused($isFocused)
            .padding(.horizontal, metrics.isLarge ? 10 : 6)
            .frame(height: metrics.textFieldHeight)
            .background {
                InsetSurface(isFocused: isFocused)
            }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    nonisolated init() {
    }
}

private struct PasswordEyeShape: Shape {
    var isSlashed: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midY = rect.midY
        let left = CGPoint(x: rect.minX + rect.width * 0.08, y: midY)
        let right = CGPoint(x: rect.maxX - rect.width * 0.08, y: midY)
        let topControl = CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.08)
        let bottomControl = CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.08)

        path.move(to: left)
        path.addQuadCurve(to: right, control: topControl)
        path.addQuadCurve(to: left, control: bottomControl)

        let pupilRadius = min(rect.width, rect.height) * 0.16
        path.addEllipse(
            in: CGRect(
                x: rect.midX - pupilRadius,
                y: midY - pupilRadius,
                width: pupilRadius * 2,
                height: pupilRadius * 2
            )
        )

        if isSlashed {
            path.move(to: CGPoint(x: rect.minX + rect.width * 0.16, y: rect.maxY - rect.height * 0.16))
            path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.16, y: rect.minY + rect.height * 0.16))
        }

        return path
    }
}
