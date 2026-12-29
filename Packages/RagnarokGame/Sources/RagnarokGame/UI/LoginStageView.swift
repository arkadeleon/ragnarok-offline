//
//  LoginStageView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2025/12/5.
//

import SwiftUI

struct LoginStageView: View {
    var loginPhase: LoginStage.Phase

    @Environment(GameContext.self) private var gameContext
    @Environment(GameSession.self) private var gameSession

    var body: some View {
        GeometryReader { geometry in
            ScrollView([.horizontal, .vertical]) {
                ZStack {
                    switch loginPhase {
                    case .login:
                        LoginView()
                    case .charServerList(let charServers):
                        CharServerListView(charServers: charServers)
                    case .characterSelect(let characters):
                        CharacterSelectView(characters: characters)
                    case .characterMake(let slot):
                        CharacterMakeView(slot: slot)
                    case .loggingIn, .connectingCharServer, .waitingForMapServer:
                        MessageBoxView(gameContext.messageStringTable[121])
                    }
                }
                .frame(minWidth: geometry.size.width, minHeight: geometry.size.height)
            }
            .scrollBounceBehavior(.basedOnSize, axes: [.horizontal, .vertical])
        }
        .background {
            GameImage("bgi_temp.bmp") { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            Task {
                await gameSession.audioPlayer.playLoginBGM()
            }
        }
        .onDisappear {
            gameSession.audioPlayer.stopBGM()
        }
    }
}

#Preview {
    LoginStageView(loginPhase: .login)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameSession.testing)
        .environment(GameContext.testing)
}
