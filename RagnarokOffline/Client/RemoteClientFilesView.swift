//
//  RemoteClientFilesView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/6/18.
//

import SwiftUI

struct RemoteClientFilesView: View {
    var directory: File

    @Environment(SettingsModel.self) private var settings

    @State private var isRemoteClientSettingsPresented = false

    var body: some View {
        Group {
            if settings.isRemoteClientEnabled {
                FilesView("Remote Client Files", directory: directory)
            } else {
                ContentUnavailableView {
                    Label("Remote Client Not in Use", systemImage: "folder.fill")
                } description: {
                    Text("Set up a remote client to browse cached files.")
                } actions: {
                    Button {
                        isRemoteClientSettingsPresented = true
                    } label: {
                        Label("Set Up Remote Client", systemImage: "cloud")
                            .font(.title3)
                            .fontWeight(.medium)
                            .padding(.horizontal)
                    }
                    .adaptiveGlassButtonStyle(prominent: true)
                }
                .navigationTitle("Remote Client Files")
            }
        }
        .sheet(isPresented: $isRemoteClientSettingsPresented) {
            NavigationStack {
                RemoteClientSettingsView(showsCloseButton: true)
            }
            .adaptiveSheetSizing()
            .environment(settings)
        }
    }
}
