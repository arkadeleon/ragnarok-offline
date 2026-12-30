//
//  SkillMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/30.
//

import RagnarokPackets

public struct SkillMessage: Sendable {
    public let messageID: Int

    public init?(from packet: PACKET_ZC_SKILLMSG) {
        let messageID: Int? = switch packet.msgId {
        case 21: 889    // All abnormal status effects have been removed.
        case 22: 890    // You will be immune to abnormal status effects for the next minute.
        case 23: 891    // Your Max HP will stay increased for the next minute.
        case 24: 892    // Your Max SP will stay increased for the next minute.
        case 25: 893    // All of your Stats will stay increased for the next minute.
        case 28: 894    // Your weapon will remain blessed with Holy power for the next minute.
        case 29: 895    // Your armor will remain blessed with Holy power for the next minute.
        case 30: 896    // Your Defense will stay increased for the next 10 seconds.
        case 31: 897    // Your Attack strength will be increased for the next minute.
        case 32: 898    // Your Accuracy and Flee Rate will be increased for the next minute.
        case 40: 915    // Full Divestment cannot pierce the target. The target is fully shielded.
        default: nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }
}
