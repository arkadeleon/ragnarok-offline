//
//  GameSession+Testing.swift
//  RagnarokGame
//
//  Created by Leon Li on 2025/8/28.
//

import RagnarokResources

extension GameSession {
    public static let testing = GameSession(
        configuration: GameSession.Configuration(serverAddress: "127.0.0.1", serverPort: 6900),
        resourceManager: .testing
    )
}
