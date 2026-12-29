//
//  WarpPointRememberedMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/24.
//

import RagnarokPackets

public struct WarpPointRememberedMessage: Sendable {
    public let messageID: Int

    public init?(from packet: PACKET_ZC_ACK_REMEMBER_WARPPOINT) {
        let messageID: Int? = switch packet.type {
        case 0: 217     // Saved location as a Memo Point for Warp Skill.
        case 1: 214     // Skill Level is not high enough
        case 2: 216     // You haven't learned Warp.
        case 3: 2535    // The warp spot cannot be memorized in current position.
        default: nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }
}
