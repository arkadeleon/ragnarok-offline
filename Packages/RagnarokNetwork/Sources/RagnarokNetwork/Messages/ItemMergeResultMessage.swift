//
//  ItemMergeResultMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/27.
//

import RagnarokPackets

public struct ItemMergeResultMessage: Sendable {
    public let messageID: Int

    public init?(from packet: PACKET_ZC_ACK_MERGE_ITEM) {
        let messageID: Int? = switch packet.reason {
        case 0: 2171    // Item combination succeeded.
        case 1: 2172    // Item combination is only possible for 1 types of item each.
        case 2: 2173    // Item quantity is more than 30000.
        default: nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }
}
