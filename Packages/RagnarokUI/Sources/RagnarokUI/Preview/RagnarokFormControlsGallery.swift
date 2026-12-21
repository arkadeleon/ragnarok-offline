//
//  RagnarokFormControlsGallery.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

struct RagnarokFormControlsGallery: View {
    @Environment(\.controlSize) private var controlSize

    @State private var characterName = "Leon"
    @State private var emptyInput = ""
    @State private var password = "secret"
    @State private var searchQuery = "Poring"
    @State private var liveFilterQuery = ""
    @State private var lastSearch = "Idle"
    @State private var zenyAmount = 1_250_000
    @State private var quantity = 50
    @State private var saveAccount = true
    @State private var autoLogin = false
    @State private var partyDistribution = "Even Share"
    @State private var selectedServer = "Chaos"
    @State private var statSTR = 12
    @State private var buyCount = 10

    private let servers = ["Chaos", "Loki", "Iris", "Sakray", "Thor"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                textInputsSection
                RagnarokDivider()
                searchFieldSection
                RagnarokDivider()
                numberFieldSection
                RagnarokDivider()
                checkboxAndRadioSection
                RagnarokDivider()
                comboBoxSection
                RagnarokDivider()
                stepperSection
            }
            .padding(16)
        }
        .background(.ragnarokSurface)
    }

    private var textInputsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("TextField & SecureField")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 8) {
                TextField("Character Name", text: $characterName)
                    .textFieldStyle(.ragnarok)

                RagnarokSecureField("Password", text: $password)
            }

            HStack(spacing: 8) {
                TextField("Placeholder...", text: $emptyInput)
                    .textFieldStyle(.ragnarok)

                TextField("Disabled", text: .constant("Read only"))
                    .textFieldStyle(.ragnarok)
                    .disabled(true)
            }
        }
    }

    private var searchFieldSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("SearchField")
                    .font(metrics.font.sectionHeader)
                    .foregroundStyle(.ragnarokTextAccent)

                Spacer(minLength: 0)

                Text(lastSearch)
                    .font(metrics.font.caption)
                    .foregroundStyle(.ragnarokTextSecondary)
            }

            RagnarokSearchField("Search item or monster...", text: $searchQuery) {
                lastSearch = "Searched: \(searchQuery)"
            }

            HStack(spacing: 8) {
                RagnarokSearchField("Filter live...", text: $liveFilterQuery)

                RagnarokSearchField("Disabled", text: .constant("Locked")) {}
                    .disabled(true)
            }
        }
    }

    private var numberFieldSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("NumberField (Zeny Coloring)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 8) {
                RagnarokNumberField(
                    value: $zenyAmount,
                    in: 0...999_999_999,
                    step: 100_000,
                    currencyColoring: true
                )
                .frame(width: metrics.isLarge ? 180 : 136)

                Text("Zeny")
                    .font(metrics.font.body)
                    .foregroundStyle(.ragnarokTextSecondary)

                Spacer(minLength: 0)

                RagnarokNumberField(
                    value: $quantity,
                    in: 1...999,
                    step: 1,
                    usesGroupingSeparator: false
                )
                .frame(width: metrics.isLarge ? 110 : 84)
            }

            HStack(spacing: 8) {
                RagnarokNumberField(
                    value: .constant(50_000),
                    currencyColoring: true
                )
                .frame(width: metrics.isLarge ? 180 : 136)
                .disabled(true)

                Text("Disabled")
                    .font(metrics.font.caption)
                    .foregroundStyle(.ragnarokTextSecondary)
            }
        }
    }

    private var checkboxAndRadioSection: some View {
        HStack(alignment: .top, spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Checkbox (.ragnarokCheckbox)")
                    .font(metrics.font.sectionHeader)
                    .foregroundStyle(.ragnarokTextAccent)

                VStack(alignment: .leading, spacing: 2) {
                    Toggle("Save Account ID", isOn: $saveAccount)
                    Toggle("Auto Login", isOn: $autoLogin)
                    Toggle("Disabled Checked", isOn: .constant(true))
                        .disabled(true)
                }
                .toggleStyle(.ragnarokCheckbox)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Radio Button")
                    .font(metrics.font.sectionHeader)
                    .foregroundStyle(.ragnarokTextAccent)

                VStack(alignment: .leading, spacing: 2) {
                    RagnarokRadioButton("Each Take", value: "Each Take", selection: $partyDistribution)
                    RagnarokRadioButton("Even Share", value: "Even Share", selection: $partyDistribution)
                    RagnarokRadioButton("Locked Option", value: "Locked", selection: $partyDistribution)
                        .disabled(true)
                }
            }
        }
    }

    private var comboBoxSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ComboBox")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 8) {
                RagnarokComboBox(
                    selection: $selectedServer,
                    options: servers,
                    menuEdge: .top,
                    title: { $0 }
                )
                .frame(width: metrics.isLarge ? 180 : 136)

                RagnarokComboBox(
                    selection: .constant("Locked"),
                    options: ["Locked"],
                    menuEdge: .top,
                    title: { $0 }
                )
                .frame(width: metrics.isLarge ? 140 : 108)
                .disabled(true)
            }
        }
        .zIndex(10)
    }

    private var stepperSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Stepper")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 16) {
                RagnarokStepper("STR", value: $statSTR, in: 1...99)
                RagnarokStepper(value: $buyCount, in: 0...100, step: 5) { "\($0)x" }
                RagnarokStepper(value: .constant(99), in: 1...99)
                    .disabled(true)
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }
}

#Preview("Form Controls — Regular") {
    RagnarokFormControlsGallery()
        .controlSize(.regular)
        .frame(width: 460, height: 560)
}

#Preview("Form Controls — Large") {
    RagnarokFormControlsGallery()
        .controlSize(.large)
        .frame(width: 460, height: 560)
}
