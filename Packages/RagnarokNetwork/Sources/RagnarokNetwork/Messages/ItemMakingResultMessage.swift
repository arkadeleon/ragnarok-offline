//
//  ItemMakingResultMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/27.
//

import RagnarokPackets

public struct ItemMakingResultMessage: Sendable {
    public let messageID: Int

    public init?(from packet: PACKET_ZC_ACK_REQMAKINGITEM) {
        let messageID: Int? = switch packet.result {
        case 0, 2, 4, 6: 431    // %s has been made.
        case 1, 3, 5, 7: 430    // Failed to make %s.
        default        : nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }
}
