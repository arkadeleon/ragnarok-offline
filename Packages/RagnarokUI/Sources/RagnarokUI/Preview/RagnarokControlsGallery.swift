//
//  RagnarokControlsGallery.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

struct RagnarokControlsGallery: View {
    @Environment(\.controlSize) private var controlSize

    @State private var showBattleMessage = false
    @State private var showBattleFieldInfo = true
    @State private var showCallMessage = true
    @State private var selectedCategory = "Items"
    @State private var selectedZoom = "1×"
    @State private var lastAction = "Ready"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                buttonsSection
                RagnarokDivider()
                titleBarButtonsSection
                RagnarokDivider()
                iconButtonsSection
                RagnarokDivider()
                toggleButtonsSection
                RagnarokDivider()
                segmentedControlSection
                RagnarokDivider()
                contextMenuSection
            }
            .padding(16)
        }
        .background(.ragnarokSurface)
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var buttonsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Buttons (.ragnarok / .ragnarokCompact)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 8) {
                Button("OK") { lastAction = "OK" }
                    .buttonStyle(.ragnarokCompact)
                Button("Cancel") { lastAction = "Cancel" }
                    .buttonStyle(.ragnarokCompact)
                Button("Confirm Trade") { lastAction = "Confirm Trade" }
                    .buttonStyle(.ragnarok)
                Button("Disabled") {}
                    .buttonStyle(.ragnarokCompact)
                    .disabled(true)
            }
        }
    }

    private var titleBarButtonsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Title Bar Buttons")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 10) {
                ForEach(RagnarokTitleBarButton.Kind.allCases, id: \.self) { kind in
                    VStack(spacing: 3) {
                        RagnarokTitleBarButton(kind) {
                            lastAction = "TitleBar: \(kind.rawValue)"
                        }
                        Text(kind.rawValue)
                            .font(metrics.font.caption)
                            .foregroundStyle(.ragnarokTextSecondary)
                    }
                }
            }
        }
    }

    private var iconButtonsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Icon Buttons (Vector Shapes, Zero SF Symbols)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 6) {
                ForEach(RagnarokIconButton.Icon.allCases, id: \.self) { icon in
                    RagnarokIconButton(icon) {
                        lastAction = "Icon: \(icon.rawValue)"
                    }
                }
            }

            HStack(spacing: 6) {
                RagnarokIconButton(.plus) {}
                    .disabled(true)
                RagnarokIconButton(.minus) {}
                    .disabled(true)
                RagnarokIconButton(.help) {}
                    .disabled(true)
                Text("Disabled state")
                    .font(metrics.font.caption)
                    .foregroundStyle(.ragnarokTextSecondary)
            }
        }
    }

    private var toggleButtonsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Toggle (.ragnarok ON/OFF)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            VStack(alignment: .leading, spacing: 2) {
                Toggle("Battle message", isOn: $showBattleMessage)
                Toggle("Shows Battle field information", isOn: $showBattleFieldInfo)
                Toggle("Show call message", isOn: $showCallMessage)
                Toggle("Disabled option", isOn: .constant(false))
                    .disabled(true)
            }
            .toggleStyle(.ragnarok)
        }
    }

    private var segmentedControlSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Segmented Control")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            RagnarokSegmentedControl(
                selection: $selectedCategory,
                options: ["All", "Items", "Equipment", "Cards"],
                title: { $0 }
            )

            HStack(spacing: 12) {
                RagnarokSegmentedControl(
                    selection: $selectedZoom,
                    options: ["1×", "2×", "4×"],
                    title: { $0 }
                )
                .fixedSize(horizontal: true, vertical: false)

                RagnarokSegmentedControl(
                    selection: .constant("Normal"),
                    options: ["Normal", "Hard"],
                    title: { $0 }
                )
                .disabled(true)
            }
        }
    }

    private var contextMenuSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Menu")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 10) {
                RagnarokMenu("Channel", menuEdge: .top) {
                    Button("Public") { lastAction = "Channel: Public" }
                    Button("Party") { lastAction = "Channel: Party" }
                    Button("Guild") { lastAction = "Channel: Guild" }
                    RagnarokDivider()
                        .padding(.vertical, 2)
                    Button("Whisper") { lastAction = "Channel: Whisper" }
                        .disabled(true)
                }

                RagnarokMenu("Sort") {
                    Button("By Name") { lastAction = "Sort: Name" }
                    Button("By Weight") { lastAction = "Sort: Weight" }
                }
                .disabled(true)

                Spacer(minLength: 0)

                Text(lastAction)
                    .font(metrics.font.caption)
                    .foregroundStyle(.ragnarokTextSecondary)
            }
        }
    }
}

#Preview("Buttons & Menus — Regular") {
    RagnarokControlsGallery()
        .controlSize(.regular)
        .frame(width: 460, height: 560)
}

#Preview("Buttons & Menus — Large") {
    RagnarokControlsGallery()
        .controlSize(.large)
        .frame(width: 460, height: 560)
}
