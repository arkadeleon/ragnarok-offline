//
//  GameSessionChangeAction.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct GameSessionChangeAction {
    var action: (GameSession?) -> Void

    func callAsFunction(_ gameSession: GameSession?) {
        action(gameSession)
    }
}

extension EnvironmentValues {
    @Entry var gameSessionChange = GameSessionChangeAction(action: { _ in })
}

extension View {
    nonisolated public func onGameSessionChange(
        perform action: @escaping (GameSession?) -> Void
    ) -> some View {
        environment(\.gameSessionChange, GameSessionChangeAction(action: action))
    }
}
