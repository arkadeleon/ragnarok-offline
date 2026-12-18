//
//  GameClientView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2025/10/13.
//

import Network
import RagnarokGame
import RagnarokResources
import StoreKit
import SwiftUI

struct GameClientView: View {
    var resourceManager: ResourceManager
    var isClientResourceAvailable: Bool

    @Environment(\.requestReview) private var requestReview
    @Environment(SettingsModel.self) private var settings

    #if os(macOS)
    @Environment(\.openWindow) private var openWindow
    #else
    @State private var gameConfiguration: GameSession.Configuration?
    #endif

    #if os(visionOS)
    @Environment(AppModel.self) private var appModel
    #endif

    @State private var serverAddress = ""
    @State private var serverPort = ""
    @State private var isLocalClientSettingsPresented = false
    @State private var isRemoteClientSettingsPresented = false

    private enum Field: Hashable {
        case serverAddress
        case serverPort
    }

    @FocusState private var focusedField: GameClientView.Field?

    private enum StartState: Equatable {
        case idle
        case started
        case testingServerConnection
        case serverConnectionUnavailable(NWError)

        var failureMessage: String? {
            switch self {
            case .serverConnectionUnavailable(let error):
                error.localizedDescription
            default:
                nil
            }
        }
    }

    @State private var startState: StartState = .idle

    var body: some View {
        ScrollView {
            HStack {
                Spacer()

                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("* This **Game Client** is still in beta. Some windows and buttons may not work yet.")
                        Text("* Start the **Login Server**, **Char Server**, and **Map Server** first. The **Game Client** cannot log in before these servers are running.")
                        Text("* To create a new account, enter a username that ends with **_M** or **_F**, such as **ragnarok_M**, in the login window.")
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.background.secondary)
                    .foregroundStyle(Color.secondary)
                    .cornerRadius(12)

                    VStack(spacing: 0) {
                        HStack {
                            Text("Server Address")
                                .foregroundColor(.primary)
                            Spacer()
                            TextField(String(), text: $serverAddress)
                                .multilineTextAlignment(.trailing)
                                .focused($focusedField, equals: .serverAddress)
                                .textFieldStyle(.plain)
                        }
                        .padding()

                        Divider()
                            .padding(.horizontal)

                        HStack {
                            Text("Server Port")
                                .foregroundColor(.primary)
                            Spacer()
                            TextField(String(), text: $serverPort)
                                .multilineTextAlignment(.trailing)
                                .focused($focusedField, equals: .serverPort)
                                .textFieldStyle(.plain)
                        }
                        .padding()
                    }
                    .background(.background.secondary)
                    .cornerRadius(12)

                    if isClientResourceAvailable {
                        Button {
                            focusedField = nil

                            Task {
                                await startGameSession()
                            }
                        } label: {
                            Text("Start Game")
                                .font(.title3)
                                .fontWeight(.medium)
                                .frame(maxWidth: .infinity)
                        }
                        .adaptiveGlassButtonStyle(prominent: true)
                        .disabled(startState == .testingServerConnection)

                        if startState == .testingServerConnection {
                            ProgressView()
                        }

                        if let failureMessage = startState.failureMessage {
                            Text(failureMessage)
                                .foregroundStyle(.red)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Client Resources Required", systemImage: "folder.badge.questionmark")
                                .font(.headline)

                            Text("Set up a local or remote client to use this feature.")
                                .foregroundStyle(.secondary)

                            HStack(spacing: 8) {
                                Button {
                                    isLocalClientSettingsPresented = true
                                } label: {
                                    Text("Set Up Local Client")
                                        .padding(.vertical, 4)
                                        .frame(maxWidth: .infinity)
                                }
                                .adaptiveGlassButtonStyle(prominent: true, size: .regular)

                                Button {
                                    isRemoteClientSettingsPresented = true
                                } label: {
                                    Text("Set Up Remote Client")
                                        .padding(.vertical, 4)
                                        .frame(maxWidth: .infinity)
                                }
                                .adaptiveGlassButtonStyle(prominent: false, size: .regular)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.background.secondary)
                        .cornerRadius(12)
                    }
                }
                .padding()
                .frame(maxWidth: 640)

                Spacer()
            }
        }
        .navigationTitle("Game Client Beta")
        .onAppear {
            serverAddress = settings.serverAddress
            serverPort = settings.serverPort
        }
        .onChange(of: focusedField) { oldValue, newValue in
            if oldValue == GameClientView.Field.serverAddress {
                let regex = /^((?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)|[a-zA-Z0-9\-\.]+\.[a-zA-Z]{2,}|localhost)$/
                if let _ = try? regex.wholeMatch(in: serverAddress) {
                    settings.serverAddress = serverAddress
                } else {
                    serverAddress = settings.serverAddress
                }
            }

            if oldValue == GameClientView.Field.serverPort {
                let regex = /^((6553[0-5])|(655[0-2][0-9])|(65[0-4][0-9]{2})|(6[0-4][0-9]{3})|([1-5][0-9]{4})|([0-5]{0,5})|([0-9]{1,4}))$/
                if let _ = try? regex.wholeMatch(in: serverPort) {
                    settings.serverPort = serverPort
                } else {
                    serverPort = settings.serverPort
                }
            }
        }
        .sheet(isPresented: $isLocalClientSettingsPresented) {
            NavigationStack {
                LocalClientSettingsView(showsCloseButton: true)
            }
            .adaptiveSheetSizing()
        }
        .sheet(isPresented: $isRemoteClientSettingsPresented) {
            NavigationStack {
                RemoteClientSettingsView(showsCloseButton: true)
            }
            .adaptiveSheetSizing()
            .environment(settings)
        }
        #if !os(macOS)
        .fullScreenCover(item: $gameConfiguration) { configuration in
            GameView(configuration: configuration, resourceManager: resourceManager)
                .onExitGame {
                    gameConfiguration = nil
                    requestReview()
                }
                #if os(visionOS)
                .onGameSessionChange { gameSession in
                    appModel.gameSession = gameSession
                }
                #endif
        }
        #endif
    }

    private func startGameSession() async {
        startState = .testingServerConnection

        let configuration = GameSession.Configuration(
            serverAddress: settings.serverAddress,
            serverPort: UInt16(settings.serverPort)!
        )
        let error = await testConnection(configuration)
        if let error {
            startState = .serverConnectionUnavailable(error)
            return
        }

        startState = .started

        #if os(macOS)
        openWindow(id: GameSession.windowID, value: configuration)
        #else
        gameConfiguration = configuration
        #endif
    }

    private func testConnection(_ configuration: GameSession.Configuration) async -> NWError? {
        await withCheckedContinuation { continuation in
            let tcp = NWProtocolTCP.Options()
            tcp.connectionTimeout = 10

            let connection = NWConnection(
                host: NWEndpoint.Host(configuration.serverAddress),
                port: NWEndpoint.Port(rawValue: configuration.serverPort)!,
                using: NWParameters(tls: nil, tcp: tcp)
            )

            connection.stateUpdateHandler = { state in
                logger.info("Game session testing connection state changed: \(String(describing: state))")

                switch state {
                case .ready:
                    continuation.resume(returning: nil)
                    connection.cancel()
                case .waiting(let error), .failed(let error):
                    continuation.resume(returning: error)
                    connection.cancel()
                default:
                    break
                }
            }

            connection.start(queue: .global())
        }
    }
}

#Preview {
    let appModel = AppModel()

    GameClientView(
        resourceManager: appModel.resourceManager,
        isClientResourceAvailable: appModel.clientResourceStatus.isAvailable
    )
    .environment(appModel.settings)
    #if os(visionOS)
    .environment(appModel)
    #endif
}
