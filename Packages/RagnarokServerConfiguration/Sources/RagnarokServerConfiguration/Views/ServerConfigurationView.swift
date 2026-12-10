//
//  ServerConfigurationView.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/9.
//

import SwiftUI

public struct ServerConfigurationView: View {
    private struct ProfileDestination: Hashable {
        let profileID: ServerConfigurationProfile.ID
    }

    public var mode: ServerConfigurationMode
    @Binding public var preferences: ServerConfigurationPreferences
    public var isEditable: Bool

    public var body: some View {
        Form {
            Section {
                ForEach(preferences.presetProfiles) { profile in
                    profileRow(profile)
                }
            } header: {
                Text(String(localized: "view.section.presets", bundle: .module))
            }

            Section {
                ForEach(preferences.customProfiles) { profile in
                    profileRow(profile)
                }

                if isEditable {
                    Button {
                        withAnimation {
                            _ = preferences.addCustomProfile()
                        }
                    } label: {
                        Label(
                            String(localized: "view.profile.add", bundle: .module),
                            systemImage: "plus"
                        )
                    }
                }
            } header: {
                Text(String(localized: "view.section.custom", bundle: .module))
            }
        }
        .formStyle(.grouped)
        .safeAreaInset(edge: .bottom) {
            if preferences.hasCustomizations(for: mode) {
                ConfigurationRestartNotice()
            }
        }
        .navigationTitle(String(localized: "view.title", bundle: .module))
        .navigationDestination(for: ProfileDestination.self) { destination in
            ConfigurationProfileView(
                profileID: destination.profileID,
                mode: mode,
                preferences: $preferences,
                isEditable: isEditable
            )
        }
    }

    @ViewBuilder
    private func profileRow(_ profile: ServerConfigurationProfile) -> some View {
        NavigationLink(value: ProfileDestination(profileID: profile.id)) {
            let isSelected = preferences.isSelected(profile.id, for: mode)
            HStack(spacing: 12) {
                Image(systemName: "checkmark")
                    .fontWeight(.semibold)
                    .foregroundStyle(.tint)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(!isSelected)

                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.name)
                        .foregroundStyle(.primary)
                    if let description = profile.description, !description.isEmpty {
                        Text(description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    public init(
        mode: ServerConfigurationMode,
        preferences: Binding<ServerConfigurationPreferences>,
        isEditable: Bool = true
    ) {
        self.mode = mode
        self._preferences = preferences
        self.isEditable = isEditable
    }
}

#Preview {
    @Previewable @State var preferences = ServerConfigurationPreferences()

    NavigationStack {
        ServerConfigurationView(
            mode: .renewal,
            preferences: $preferences,
            isEditable: true
        )
    }
}
