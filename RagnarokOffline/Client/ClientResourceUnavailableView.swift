//
//  ClientResourceUnavailableView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/7.
//

import SwiftUI

struct ClientResourceUnavailableView: View {
    @Environment(SettingsModel.self) private var settings

    @State private var isLocalClientSettingsPresented = false
    @State private var isRemoteClientSettingsPresented = false

    var body: some View {
        ContentUnavailableView {
            Label("Client Resources Required", systemImage: "folder.badge.questionmark")
        } description: {
            Text("Set up a local or remote client to use this feature.")
        } actions: {
            Button {
                isLocalClientSettingsPresented = true
            } label: {
                Label("Set Up Local Client", systemImage: "folder")
                    .font(.title3)
                    .fontWeight(.medium)
                    .padding(.horizontal)
            }
            .adaptiveGlassButtonStyle(prominent: true)

            Button {
                isRemoteClientSettingsPresented = true
            } label: {
                Label("Set Up Remote Client", systemImage: "cloud")
                    .font(.title3)
                    .fontWeight(.medium)
                    .padding(.horizontal)
            }
            .adaptiveGlassButtonStyle(prominent: false)
        }
        .sheet(isPresented: $isLocalClientSettingsPresented) {
            NavigationStack {
                LocalClientSettingsView(showsCloseButton: true)
            }
            #if os(macOS)
            .frame(width: 480, height: 520)
            #endif
        }
        .sheet(isPresented: $isRemoteClientSettingsPresented) {
            NavigationStack {
                RemoteClientSettingsView(showsCloseButton: true)
            }
            #if os(macOS)
            .frame(width: 480, height: 520)
            #endif
            .environment(settings)
        }
    }
}

#Preview {
    ClientResourceUnavailableView()
        .environment(SettingsModel())
}
