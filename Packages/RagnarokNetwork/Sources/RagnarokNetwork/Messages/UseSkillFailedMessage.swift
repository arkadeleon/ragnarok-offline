//
//  UseSkillFailedMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/9/13.
//

import RagnarokConstants
import RagnarokPackets

public struct UseSkillFailedMessage: Sendable {
    public let messageID: Int

    public init(from packet: PACKET_ZC_ACK_TOUSESKILL) {
        let messageID = switch packet.cause {
        case  0:
            switch SkillID(rawValue: Int(packet.skillId)) {
            case .nv_basic:
                switch packet.btype {
                case  0: 159    // Basic skill level is insufficient for trading
                case  1: 160    // Basic skill level is insufficient for emotions
                case  2: 161    // Basic skill level is insufficient for sitting
                case  3: 162    // Basic skill level is insufficient for chat rooms
                case  4: 163    // Basic skill level is insufficient for party creation
                case  5: 164    // Basic skill level is insufficient for shouting
                case  6: 165    // Basic skill level is insufficient for PK
                case  7: 383    // Insufficient manner points
                case  8: 1304   // Basic skill level is insufficient for party joining
                default: 204    // Skill level is insufficient
                }
            case .al_warp:
                214             // Insufficient Warp Portal skill level
            case .tf_steal:
                205             // Insufficient Steal skill level
            case .tf_poison:
                207             // Insufficient Envenom skill level
            default:
                204             // Skill level is insufficient
            }
        case  1: 202    // SP is insufficient
        case  2: 203    // HP is insufficient
        case  3: 808    // Requirements are not met
        case  4: 219    // Skill has not cooled down yet
        case  5: 233    // Zeny is insufficient
        case  6: 239    // This weapon cannot be used
        case  7: 246    // A Red Gemstone is needed
        case  8: 247    // A Blue Gemstone is needed
        case  9: 580    // Weight is over 50%
        case 13: 1398   // Holy Water is needed
        case 83: 1954   // Chat rooms and vending cannot be used at this location
        case 87: 2563   // This skill cannot be used on this map
        default: 285    // Skill failed
        }

        self.messageID = messageID
    }
}
