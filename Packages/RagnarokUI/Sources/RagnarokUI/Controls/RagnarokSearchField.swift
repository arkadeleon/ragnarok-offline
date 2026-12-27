//
//  RagnarokSearchField.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online inset search bar (`bg_search` / `bt_search_*`) with an optional trailing gel search button.
public struct RagnarokSearchField: View {
    var prompt: String
    @Binding var text: String
    var onSubmit: (() -> Void)?

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @FocusState private var isFocused: Bool
    @State private var isClearHovering = false

    public var body: some View {
        HStack(spacing: -RagnarokMetrics.borderWidth) {
            HStack(spacing: metrics.isLarge ? 6 : 4) {
                if onSubmit == nil {
                    SearchMagnifierShape()
                        .stroke(
                            isEnabled ? .ragnarokTextSecondary : .ragnarokTextDisabled,
                            style: StrokeStyle(lineWidth: metrics.isLarge ? 1.5 : 1.2, lineCap: .round)
                        )
                        .frame(width: iconSize, height: iconSize)
                }

                TextField(prompt, text: $text)
                    .textFieldStyle(.plain)
                    .font(metrics.font.body)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .focused($isFocused)
                    .onSubmit {
                        onSubmit?()
                    }

                if !text.isEmpty && isEnabled {
                    Button {
                        text = ""
                    } label: {
                        ClearMarkShape()
                            .stroke(
                                isClearHovering ? .ragnarokTextAccent : .ragnarokTextSecondary,
                                style: StrokeStyle(lineWidth: metrics.isLarge ? 1.5 : 1.2, lineCap: .round)
                            )
                            .frame(width: clearIconSize, height: clearIconSize)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .onHover { hovering in
                        isClearHovering = hovering
                    }
                    .accessibilityLabel("Clear")
                }
            }
            .padding(.horizontal, metrics.isLarge ? 10 : 6)
            .frame(height: metrics.textFieldHeight)
            .background {
                InsetSurface(isFocused: isFocused)
            }
            .zIndex(isFocused && isEnabled ? 1 : 0)

            if let onSubmit {
                Button(action: onSubmit) {
                    SearchMagnifierShape()
                        .stroke(
                            isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled,
                            style: StrokeStyle(lineWidth: metrics.isLarge ? 1.7 : 1.4, lineCap: .round)
                        )
                        .frame(width: iconSize, height: iconSize)
                        .frame(width: submitButtonWidth, height: metrics.textFieldHeight)
                }
                .buttonStyle(RagnarokSearchSubmitButtonStyle())
                .accessibilityLabel("Search")
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var iconSize: CGFloat {
        metrics.isLarge ? 14 : 11
    }

    private var clearIconSize: CGFloat {
        metrics.isLarge ? 10 : 8
    }

    private var submitButtonWidth: CGFloat {
        metrics.isLarge ? 36 : 24
    }

    public init(
        _ prompt: String = "Search",
        text: Binding<String>,
        onSubmit: (() -> Void)? = nil
    ) {
        self.prompt = prompt
        self._text = text
        self.onSubmit = onSubmit
    }
}

// MARK: - Internal Implementation

private struct RagnarokSearchSubmitButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        RagnarokSearchSubmitButtonBody(configuration: configuration)
    }
}

private struct RagnarokSearchSubmitButtonBody: View {
    var configuration: ButtonStyle.Configuration

    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false

    var body: some View {
        configuration.label
            .offset(
                x: configuration.isPressed ? 0.5 : 0,
                y: configuration.isPressed ? 0.5 : 0
            )
            .background {
                GelSurface(tone: tone, corners: .trailing)
            }
            .contentShape(ChamferedRectangle(corners: .trailing))
            .onHover { hovering in
                isHovering = hovering
            }
    }

    private var tone: GelSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        if configuration.isPressed || isHovering {
            return .iceBlue
        }
        return .silver
    }
}

private struct SearchMagnifierShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let lensDiameter = min(rect.width, rect.height) * 0.64
        let lensRect = CGRect(
            x: rect.minX + rect.width * 0.08,
            y: rect.minY + rect.height * 0.08,
            width: lensDiameter,
            height: lensDiameter
        )
        path.addEllipse(in: lensRect)

        let handleStart = CGPoint(
            x: lensRect.midX + (lensDiameter / 2) * 0.72,
            y: lensRect.midY + (lensDiameter / 2) * 0.72
        )
        let handleEnd = CGPoint(
            x: rect.maxX - rect.width * 0.06,
            y: rect.maxY - rect.height * 0.06
        )
        path.move(to: handleStart)
        path.addLine(to: handleEnd)
        return path
    }
}

private struct ClearMarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let inset = min(rect.width, rect.height) * 0.12
        path.move(to: CGPoint(x: rect.minX + inset, y: rect.minY + inset))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY - inset))
        path.move(to: CGPoint(x: rect.maxX - inset, y: rect.minY + inset))
        path.addLine(to: CGPoint(x: rect.minX + inset, y: rect.maxY - inset))
        return path
    }
}
