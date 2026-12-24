//
//  RagnarokEmptyState.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/24.
//

import SwiftUI

/// Classic Ragnarok Online centered empty-state placeholder with cool-toned icon, caption, and optional actions.
public struct RagnarokEmptyState<Icon: View, Actions: View>: View {
    private var title: Text
    private var description: Text?
    private var icon: Icon?
    private var actions: Actions

    @Environment(\.controlSize) private var controlSize

    public var body: some View {
        VStack(spacing: metrics.isLarge ? 10 : 7) {
            if let icon {
                icon
            } else {
                EmptyStateIconView(size: iconSize)
            }

            VStack(spacing: metrics.isLarge ? 4 : 3) {
                title
                    .font(metrics.font.sectionHeader)
                    .foregroundStyle(.ragnarokTextAccent)
                    .multilineTextAlignment(.center)

                if let description {
                    description
                        .font(metrics.font.caption)
                        .foregroundStyle(.ragnarokTextSecondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: metrics.isLarge ? 280 : 220)
                }
            }

            if Actions.self != EmptyView.self {
                HStack(spacing: 8) {
                    actions
                }
                .buttonStyle(.ragnarokCompact)
                .padding(.top, metrics.isLarge ? 4 : 2)
            }
        }
        .padding(.horizontal, metrics.isLarge ? 24 : 16)
        .padding(.vertical, metrics.isLarge ? 24 : 16)
        .frame(maxWidth: .infinity)
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var iconSize: CGFloat {
        metrics.isLarge ? 34 : 26
    }

    public init(
        _ titleKey: LocalizedStringKey,
        description: LocalizedStringKey? = nil,
        @ViewBuilder icon: () -> Icon,
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = Text(titleKey)
        self.description = description.map { Text($0) }
        self.icon = icon()
        self.actions = actions()
    }

    public init<S: StringProtocol>(
        _ title: S,
        description: S? = nil,
        @ViewBuilder icon: () -> Icon,
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = Text(title)
        self.description = description.map { Text($0) }
        self.icon = icon()
        self.actions = actions()
    }
}

public extension RagnarokEmptyState where Icon == EmptyView, Actions == EmptyView {
    init(
        _ titleKey: LocalizedStringKey,
        description: LocalizedStringKey? = nil
    ) {
        self.title = Text(titleKey)
        self.description = description.map { Text($0) }
        self.icon = nil
        self.actions = EmptyView()
    }

    init<S: StringProtocol>(
        _ title: S,
        description: S? = nil
    ) {
        self.title = Text(title)
        self.description = description.map { Text($0) }
        self.icon = nil
        self.actions = EmptyView()
    }
}

public extension RagnarokEmptyState where Icon == EmptyView {
    init(
        _ titleKey: LocalizedStringKey,
        description: LocalizedStringKey? = nil,
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = Text(titleKey)
        self.description = description.map { Text($0) }
        self.icon = nil
        self.actions = actions()
    }

    init<S: StringProtocol>(
        _ title: S,
        description: S? = nil,
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = Text(title)
        self.description = description.map { Text($0) }
        self.icon = nil
        self.actions = actions()
    }
}

// MARK: - Internal Implementation

/// Classic tilted empty card outline matching `empty_card_slot.bmp` (17x12 silhouette).
private struct EmptyStateIconView: View {
    var size: CGFloat

    var body: some View {
        EmptyCardSlotShape()
            .stroke(
                Color(#colorLiteral(red: 0.6509803922, green: 0.7098039216, blue: 0.831372549, alpha: 1)),
                style: StrokeStyle(lineWidth: size > 30 ? 1.8 : 1.5, lineJoin: .miter)
            )
            .frame(width: size, height: size * (12.0 / 17.0))
            .padding(.vertical, 2)
    }
}

private struct EmptyCardSlotShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * (6.0 / 17.0), y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * (11.0 / 17.0), y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}
