//
//  SkillCooldown.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/10/14.
//

import Foundation
import RagnarokPackets

struct SkillCooldown: Sendable {
    let skillID: Int
    let startTime: TimeInterval
    let duration: TimeInterval

    var endTime: TimeInterval {
        startTime + duration
    }

    init(skillID: Int, startTime: TimeInterval, duration: TimeInterval) {
        self.skillID = skillID
        self.startTime = startTime
        self.duration = duration
    }

    init(from packet: PACKET_ZC_SKILL_POSTDELAY, startTime: TimeInterval) {
        self.skillID = Int(packet.SKID)
        self.startTime = startTime
        self.duration = TimeInterval(packet.DelayTM) / 1000
    }
}
