//
//  ItemPickupFailedMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/26.
//

import RagnarokPackets

public struct ItemPickupFailedMessage: Sendable {
    public let messageID: Int

    public init(from packet: PACKET_ZC_ITEM_PICKUP_ACK) {
        messageID = switch packet.result {
        case  2: 52     // You cannot carry more items because you are overweight.
        case  4: 220    // You can't have this item because you will exceed the weight limit.
        case  5: 279    // You cannot carry more than 30,000 of one kind of item.
        case  7: 1418   // You can't possess items over its maximum limitation of each
        default: 53     // You cannot get the item.
        }
    }
}
