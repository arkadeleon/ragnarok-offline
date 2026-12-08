//
//  ClientResourceTipView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/7.
//

import SwiftUI
import TipKit
import UniformTypeIdentifiers

#if os(macOS)
import AppKit
#endif

struct ClientResourceTip: Tip {
    enum ActionID {
        static let openLocalClient = "open-local-client"
        static let setUpRemoteClient = "set-up-remote-client"
    }

    @Parameter(.transient)
    static var isClientResourceAvailable: Bool = false

    var title: Text {
        Text("Client Resources Required")
    }

    var message: Text? {
        Text("Client resources are not set up. Icons and sprites won't appear.")
    }

    var image: Image? {
        Image(systemName: "folder.badge.questionmark")
    }

    var actions: [Action] {
        #if os(macOS)
        Action(id: ActionID.openLocalClient, title: String(localized: "Open Local Client Folder"))
        #else
        Action(id: ActionID.openLocalClient, title: String(localized: "Import Local Files"))
        #endif
        Action(id: ActionID.setUpRemoteClient, title: String(localized: "Set Up Remote Client"))
    }

    var rules: [Rule] {
        #Rule(Self.$isClientResourceAvailable) {
            !$0
        }
    }
}

struct ClientResourceTipView: View {
    @Environment(\.fileSystem) private var fileSystem
    @Environment(SettingsModel.self) private var settings

    private let tip = ClientResourceTip()

    @State private var isFileImporterPresented = false
    @State private var isRestartAlertPresented = false
    @State private var isRemoteClientSettingsPresented = false

    var body: some View {
        TipView(tip) { action in
            switch action.id {
            case ClientResourceTip.ActionID.openLocalClient:
                #if os(macOS)
                NSWorkspace.shared.open(localClientURL)
                #else
                isFileImporterPresented = true
                #endif
            case ClientResourceTip.ActionID.setUpRemoteClient:
                isRemoteClientSettingsPresented = true
            default:
                break
            }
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
    List {
        ClientResourceTipView()
    }
    .environment(SettingsModel())
}
