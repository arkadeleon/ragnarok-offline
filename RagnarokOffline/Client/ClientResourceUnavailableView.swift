//
//  ClientResourceUnavailableView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/7.
//

import SwiftUI
import UniformTypeIdentifiers

#if os(macOS)
import AppKit
#endif

struct ClientResourceUnavailableView: View {
    @Environment(\.fileSystem) private var fileSystem
    @Environment(SettingsModel.self) private var settings

    @State private var isFileImporterPresented = false
    @State private var isRestartAlertPresented = false
    @State private var isRemoteClientSettingsPresented = false

    var body: some View {
        ContentUnavailableView {
            Label("Client Resources Required", systemImage: "folder.badge.questionmark")
        } description: {
            Text("Add data.grf to Local Client Files and restart the app, or set up a remote client to use this feature.")
        } actions: {
            #if os(macOS)
            Button {
                NSWorkspace.shared.open(localClientURL)
            } label: {
                Label("Open Local Client Folder", systemImage: "folder")
                    .font(.title3)
                    .fontWeight(.medium)
                    .padding(.horizontal)
            }
            .adaptiveGlassButtonStyle(prominent: true)
            #else
            Button {
                isFileImporterPresented = true
            } label: {
                Label("Import Local Files", systemImage: "square.and.arrow.down")
                    .font(.title3)
                    .fontWeight(.medium)
                    .padding(.horizontal)
            }
            .adaptiveGlassButtonStyle(prominent: true)
            #endif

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
        .fileImporter(
            isPresented: $isFileImporterPresented,
            allowedContentTypes: [.data],
            onCompletion: onFileImporterCompletion
        )
        .alert("Restart Required", isPresented: $isRestartAlertPresented) {
            Button("OK") {
            }
        } message: {
            Text("Restart the app to load the imported client files.")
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

    private func onFileImporterCompletion(_ result: Result<URL, any Error>) {
        switch result {
        case .success(let url):
            do {
                try fileSystem.importFile(from: url, to: localClientURL)
                isRestartAlertPresented = true
            } catch {
                logger.warning("\(error)")
            }
        case .failure(let error):
            logger.warning("\(error)")
        }
    }
}

#Preview {
    ClientResourceUnavailableView()
        .environment(SettingsModel())
}
