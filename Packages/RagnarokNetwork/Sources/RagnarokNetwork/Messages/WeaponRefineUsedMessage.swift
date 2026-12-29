//
//  WeaponRefineUsedMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/26.
//

import RagnarokPackets

public struct WeaponRefineUsedMessage: Sendable {
    public let messageID: Int

    public init?(from packet: PACKET_ZC_ACK_WEAPONREFINE) {
        let messageID: Int? = switch packet.result {
        case 0: 911     // %s has been upgraded!
        case 1: 912     // %s failed to upgrade.
        case 2: 913     // %s cannot be upgraded because of its level.
        case 3: 914     // %s is needed to upgrade.
        default: nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }
}
