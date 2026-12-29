//
//  SkillList.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/3/1.
//

import RagnarokNetwork
import RagnarokPackets

struct SkillList {
    var skills: [Int : SkillInfo] = [:]

    var sortedSkills: [SkillInfo] {
        skills.values.sorted()
    }

    mutating func replace(from packet: PACKET_ZC_SKILLINFO_LIST) {
        let skills = packet.skills.map(SkillInfo.init(from:))
        self.skills = Dictionary(uniqueKeysWithValues: skills.map({ ($0.skillID, $0) }))
    }

    mutating func add(from packet: PACKET_ZC_ADD_SKILL) {
        let skill = SkillInfo(from: packet.skill)
        skills[skill.skillID] = skill
    }

    mutating func delete(from packet: PACKET_ZC_SKILLINFO_DELETE) {
        let skillID = Int(packet.skillID)
        skills[skillID] = nil
    }

    mutating func update(from packet: PACKET_ZC_SKILLINFO_UPDATE) {
        let skillID = Int(packet.skillId)

        if var skill = skills[skillID] {
            skill.level = Int(packet.level)
            skill.spCost = Int(packet.sp)
            skill.attackRange = Int(packet.range2)
            skill.isUpgradable = (packet.upFlag != 0)
            skills[skillID] = skill
        }
    }

    mutating func update(from packet: PACKET_ZC_SKILLINFO_UPDATE2) {
        let skillID = Int(packet.id)

        if var skill = skills[skillID] {
            skill.flag = Int(packet.inf)
            skill.level = Int(packet.level)
            skill.spCost = Int(packet.sp)
            skill.attackRange = Int(packet.range2)
            skill.isUpgradable = (packet.upFlag != 0)
            skill.maxLevel = Int(packet.level2)
            skills[skillID] = skill
        }
    }
}
