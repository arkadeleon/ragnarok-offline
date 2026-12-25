//
//  GameView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2024/9/5.
//

import RagnarokLocalization
import RagnarokResources
import SwiftUI

public struct GameView: View {
    public var configuration: GameSession.Configuration
    public var resourceManager: ResourceManager

    @Environment(\.exitGame) private var exitGame
    @Environment(\.gameSessionChange) private var onGameSessionChange

    @State private var gameSession: GameSession?

    public var body: some View {
        ZStack {
            if let gameSession {
                Group {
                    switch gameSession.stage {
                    case .login(let loginPhase):
                        LoginStageView(loginPhase: loginPhase)
                    case .play(let playSession):
                        Group {
                            switch playSession.mapPhase {
                            case .connecting, .loading:
                                MapLoadingView(progress: loadingProgress(for: playSession.mapPhase))
                            case .loaded(let runtime):
                                MapSceneView(runtime: runtime)
                            }
                        }
                        .environment(playSession)
                    }
                }
                .overlay(alignment: .center) {
                    ZStack {
                        ForEach(gameSession.errorMessages.reversed()) { errorMessage in
                            MessageBoxView(errorMessage.content) {
                                // btn_ok.bmp
                                Button {
                                    errorMessage.performAction(in: gameSession)
                                } label: {
                                    Text("OK", bundle: #bundle)
                                }
                                .buttonStyle(.game)
                                .frame(width: 42, height: 20)
                            }
                        }
                    }
                    .offset(y: -120)
                }
                .overlay(alignment: .center) {
                    if gameSession.isDisconnected {
                        MessageBoxView(gameSession.context.messageStringTable.localizedMessageString(forID: 2)) {
                            // btn_ok.bmp
                            Button {
                                exitGame()
                            } label: {
                                Text("OK", bundle: #bundle)
                            }
                            .buttonStyle(.game)
                            .frame(width: 42, height: 20)
                        }
                    }
                }
                .environment(gameSession)
                .environment(gameSession.context)
                .onIncrementStatusProperty { sp, amount in
                    gameSession.playSession?.incrementStatusProperty(sp, by: amount)
                }
                .onUpgradeSkillLevel { skillID in
                    gameSession.playSession?.upgradeSkillLevel(skillID: skillID)
                }
            }
        }
        .observeGameLayout()
        .persistentSystemOverlays(.hidden)
        #if os(iOS)
        .statusBarHidden()
        #endif
        .onAppear {
            let gameSession = self.gameSession ?? GameSession(configuration: configuration, resourceManager: resourceManager)
            self.gameSession = gameSession
            onGameSessionChange(gameSession)
            #if os(iOS)
            UIApplication.shared.isIdleTimerDisabled = true
            #endif
        }
        .onDisappear {
            gameSession?.stop()
            gameSession = nil
            onGameSessionChange(nil)
            #if os(iOS)
            UIApplication.shared.isIdleTimerDisabled = false
            #endif
        }
        .onChange(of: gameSession?.didExit) { _, didExit in
            if didExit == true {
                exitGame()
            }
        }
    }

    public init(
        configuration: GameSession.Configuration,
        resourceManager: ResourceManager
    ) {
        self.configuration = configuration
        self.resourceManager = resourceManager
    }

    private func loadingProgress(for mapPhase: PlaySession.MapPhase) -> Progress {
        if case .loading(let progress) = mapPhase {
            progress
        } else {
            Progress()
        }
    }
}

#Preview {
    GameView(
        configuration: GameSession.Configuration(serverAddress: "127.0.0.1", serverPort: 6900),
        resourceManager: .testing
    )
}
