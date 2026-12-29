//
//  UnequippedItem.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2025/6/30.
//

import RagnarokConstants
import RagnarokPackets

public struct UnequippedItem: Sendable {
    public let index: Int
    public let location: EquipPositions

    public init(from packet: PACKET_ZC_REQ_TAKEOFF_EQUIP_ACK) {
        self.index = Int(packet.index)
        self.location = EquipPositions(rawValue: Int(packet.wearLocation))
    }
}
