//
//  LocalClientSettingsView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/7.
//

import SwiftUI
import UniformTypeIdentifiers

#if os(macOS)
import AppKit
#endif

struct LocalClientSettingsView: View {
    var showsCloseButton = false

    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.fileSystem) private var fileSystem

    @State private var hasGRF = false
    @State private var hasBGM = false
    @State private var isFileImporterPresented = false
    @State private var isRestartAlertPresented = false

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "folder.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                        .frame(width: 72, height: 72)
                        .background(Color.accentColor.gradient, in: RoundedRectangle(cornerRadius: 16))

                    Text("Local Client", tableName: "Settings")
                        .font(.title)
                        .bold()

                    Text("""
                        **Local Client** loads game resources directly from your device so you can use the app entirely offline. Add your **data.grf** file and optional **BGM** folder to the local client directory, then restart the app to apply changes.
                        You must have the rights or permission to use these files.
                        """, tableName: "Settings")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical)

                LabeledContent {
                    if hasGRF {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else {
                        Image(systemName: "xmark.circle")
                            .foregroundStyle(.secondary)
                    }
                } label: {
                    Text(verbatim: "data.grf")
                }

                LabeledContent {
                    if hasBGM {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else {
                        Image(systemName: "xmark.circle")
                            .foregroundStyle(.secondary)
                    }
                } label: {
                    Text(verbatim: "BGM")
                }

                #if os(macOS)
                Button {
                    NSWorkspace.shared.open(localClientURL)
                } label: {
                    Label {
                        Text("Open Local Client Folder", tableName: "Settings")
                    } icon: {
                        Image(systemName: "folder")
                    }
                }
                #else
                Button {
                    isFileImporterPresented = true
                } label: {
                    Label {
                        Text("Import Local Files", tableName: "Settings")
                    } icon: {
                        Image(systemName: "square.and.arrow.down")
                    }
                }
                #endif
            }
        }
        .formStyle(.grouped)
        .navigationTitle(Text("Local Client", tableName: "Settings"))
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
            if showsCloseButton {
                ToolbarCloseButton {
                    dismiss()
                }
            }
        }
        .fileImporter(
            isPresented: $isFileImporterPresented,
            allowedContentTypes: [.data, .folder],
            onCompletion: onFileImporterCompletion
        )
        .alert(Text("Restart Required", tableName: "Settings"), isPresented: $isRestartAlertPresented) {
            Button {
            } label: {
                Text("OK", tableName: "Settings")
            }
        } message: {
            Text("Restart the app to load the imported client files.", tableName: "Settings")
        }
        .onAppear {
            refreshStatus()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                refreshStatus()
            }
        }
    }

    private func refreshStatus() {
        let fileManager = FileManager.default

        let grfURL = localClientURL.appending(path: "data.grf")
        hasGRF = fileManager.fileExists(atPath: grfURL.path(percentEncoded: false))

        let bgmURL = localClientURL.appending(path: "BGM")
        var isDirectory: ObjCBool = false
        hasBGM = fileManager.fileExists(atPath: bgmURL.path(percentEncoded: false), isDirectory: &isDirectory) && isDirectory.boolValue
    }

    private func onFileImporterCompletion(_ result: Result<URL, any Error>) {
        switch result {
        case .success(let url):
            do {
                try fileSystem.importFile(from: url, to: localClientURL)
                refreshStatus()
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
    NavigationStack {
        LocalClientSettingsView()
    }
}
