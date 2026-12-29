//
//  ItemRefinedMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/26.
//

import RagnarokPackets

public struct ItemRefinedMessage: Sendable {
    public let messageID: Int

    public init?(from packet: PACKET_ZC_ACK_ITEMREFINING) {
        let messageID: Int? = switch packet.result {
        case 0: 498     // Upgrade has been completed sucessfully.
        case 1, 3: 499  // Upgrade has failed.
        case 2: 1537    // training point is adjusted downward
        default: nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }
}
