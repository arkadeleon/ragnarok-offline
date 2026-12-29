//
//  AttackFailedMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/10/15.
//

import RagnarokConstants
import RagnarokPackets

public struct AttackFailedMessage: Sendable {
    public let messageID: Int

    public init?(from packet: PACKET_ZC_ACTION_FAILURE, jobID: JobID? = nil) {
        let messageID: Int? = switch packet.type {
        case 0: 242     // Ammunition is needed
        case 1: 243     // Weight is too heavy to attack or use skills
        case 2: 244     // Weight is too heavy to use skills
        case 3:
            switch jobID {
            case .assassin, .assassin_cross, .baby_assassin,
                 .guillotine_cross, .guillotine_cross_t, .baby_guillotine_cross,
                 .shadow_cross:
                1040    // Venom Knife has been equipped
            case .gunslinger:
                1175    // Bullet has been equipped
            case .ninja, .baby_ninja:
                nil
            default:
                245     // Ammunition has been equipped
            }
        default: nil
        }

        guard let messageID else {
            return nil
        }

        self.messageID = messageID
    }
}
