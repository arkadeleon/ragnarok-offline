//
//  InventoryExpansionMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/26.
//

import RagnarokPackets

public struct InventoryExpansionMessage: Sendable {
    public let messageID: Int

    public init?(from packet: PACKET_ZC_ACK_OPEN_MSGBOX_EXTEND_BODYITEM_SIZE) {
        let messageID: Int? = switch packet.result {
        case  1: 3562   // Failed to expand maximum number of items.
        case  2: 3563   // Please close other tasks before you expand the maximum number of items.
        case  3: 3564   // You do not own the required item to expand the maximum number of items.
        case  4: 3565   // Cannot expand the maximum number of items you can have.
        default: nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }

    public init?(from packet: PACKET_ZC_ACK_EXTEND_BODYITEM_SIZE) {
        let messageID: Int? = switch packet.result {
        case 0: 3566    // Successfully expanded the maximum number of items you can have.
        case 1: 3562    // Failed to expand maximum number of items.
        case 2: 3563    // Please close other tasks before you expand the maximum number of items.
        case 3: 3564    // You do not own the required item to expand the maximum number of items.
        case 4: 3565    // Cannot expand the maximum number of items you can have.
        default: nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }
}
