//
//  macOSApp.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/2/28.
//

#if os(macOS)

import RagnarokGame
import RagnarokResources
import StoreKit
import SwiftUI

@main
struct macOSApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @State private var appModel = AppModel()

    var body: some Scene {
        WindowGroup(id: appModel.mainWindowID) {
            ContentView()
                .environment(appModel)
                .onAppear {
                    appDelegate.appModel = appModel
                }
        }

        WindowGroup("Game", id: GameSession.windowID, for: GameSession.Configuration.self) { configuration in
            let configuration = configuration.wrappedValue ?? GameSession.Configuration(
                serverAddress: appModel.settings.serverAddress,
                serverPort: UInt16(appModel.settings.serverPort)!
            )
            GameWindowView(configuration: configuration, resourceManager: appModel.resourceManager)
                .frame(minWidth: 640, minHeight: 480)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .restorationBehavior(.disabled)
    }

    init() {
        configureTips()
    }
}

private struct GameWindowView: View {
    var configuration: GameSession.Configuration
    var resourceManager: ResourceManager

    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        GameView(configuration: configuration, resourceManager: resourceManager)
            .onExitGame {
                dismissWindow()
                requestReview()
            }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    var appModel: AppModel?

    private var isTerminating = false

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let appModel else {
            return .terminateNow
        }

        guard !isTerminating else {
            return .terminateLater
        }

        isTerminating = true

        Task {
            await appModel.serverManager.stopAllServers()
            NSApp.reply(toApplicationShouldTerminate: true)
        }

        return .terminateLater
    }
}

#endif
