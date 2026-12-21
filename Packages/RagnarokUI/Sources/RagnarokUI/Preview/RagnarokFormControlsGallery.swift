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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                textInputsSection
                RagnarokDivider()
                searchFieldSection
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
