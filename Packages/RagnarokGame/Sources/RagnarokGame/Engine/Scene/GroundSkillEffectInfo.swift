//
//  GroundSkillEffectInfo.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokEffects
import simd

struct GroundSkillEffectInfo: Sendable, Equatable {
    enum CasterMotion: Sendable, Equatable {
        case defaultPerform
        case holdLastCastFrame
    }

    enum EffectAnchor: Sendable, Equatable {
        case ground
        case groundOffset(SIMD3<Float>)
        case caster
        case casterWithGroundTarget
    }

    struct EffectSpawn: Sendable, Equatable {
        var effectID: EffectID
        var anchor: EffectAnchor = .ground
        var usesSkillLevel: Bool = false
        var durationTicks: Int? = nil
        var delay: TimeInterval = 0
    }

    var casterMotion: CasterMotion = .defaultPerform
    var effects: [EffectSpawn] = []
    var soundNames: [String] = []
}

extension GroundSkillEffectInfo {
    static func info(
        for skillID: SkillID,
        level: Int,
        usesMinimalEffects: Bool = false
    ) -> GroundSkillEffectInfo {
        let casterMotion: CasterMotion = switch skillID {
        case .wz_meteor,
             .npc_rainofmeteor,
             .npc_lockon_laser_atk,
             .su_cn_meteor,
             .su_cn_meteor2,
             .ag_violent_quake_atk,
             .ag_all_bloom_atk,
             .ag_all_bloom_atk2,
             .ag_astral_strike_atk,
             .ag_crimson_arrow_atk:
            .holdLastCastFrame
        default:
            .defaultPerform
        }

        var effects: [EffectSpawn] = []
        var soundNames: [String] = []

        switch skillID {
        case .pr_magnus:
            effects.append(EffectSpawn(effectID: .ef_magnus, durationTicks: EffectID.ef_magnus.defaultLifetimeTicks + 10))
        case .pr_sanctuary:
            effects.append(EffectSpawn(effectID: .ef_sanctuary, durationTicks: EffectID.ef_sanctuary.defaultLifetimeTicks + 10))
        case .wz_heavendrive:
            effects.append(EffectSpawn(effectID: .ef_heavensdrive, durationTicks: EffectID.ef_heavensdrive.defaultLifetimeTicks + 10))
        case .wz_quagmire:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_quagmire_visual))
            } else {
                effects.append(EffectSpawn(effectID: .ef_quagmire, durationTicks: EffectID.ef_quagmire.defaultLifetimeTicks + 10))
            }
        case .wz_vermilion:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_lord_of_vermillion_visual))
            } else {
                effects.append(EffectSpawn(effectID: .ef_lord, durationTicks: EffectID.ef_lord.defaultLifetimeTicks + 10))
            }
        case .wz_meteor:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_meteor_storm_visual))
            } else {
                effects.append(EffectSpawn(effectID: .ef_meteorstorm, durationTicks: EffectID.ef_meteorstorm.defaultLifetimeTicks + 10))
            }
        case .ht_skidtrap:
            effects.append(EffectSpawn(effectID: .ef_skidtrap, durationTicks: EffectID.ef_skidtrap.defaultLifetimeTicks + 10))
        case .ht_detecting:
            effects.append(EffectSpawn(effectID: .ef_detecting, durationTicks: EffectID.ef_detecting.defaultLifetimeTicks + 10))
        case .as_venomdust:
            effects.append(EffectSpawn(effectID: .ef_venomdust, durationTicks: EffectID.ef_venomdust.defaultLifetimeTicks + 10))
        case .bs_hammerfall:
            effects.append(EffectSpawn(effectID: .ef_crashearth, durationTicks: EffectID.ef_crashearth.defaultLifetimeTicks + 10))
        case .wz_icewall:
            effects.append(EffectSpawn(effectID: .ef_icewall, durationTicks: EffectID.ef_icewall.defaultLifetimeTicks + 10))
        case .mg_thunderstorm:
            effects.append(EffectSpawn(effectID: .ef_thunderstorm, durationTicks: EffectID.ef_thunderstorm.defaultLifetimeTicks + 10))
        case .pr_benedictio, .all_angel_protect:
            effects.append(EffectSpawn(effectID: .ef_benedictio, durationTicks: EffectID.ef_benedictio.defaultLifetimeTicks + 10))
        case .wz_stormgust, .npc_stormgust2:
            let effectID: EffectID = usesMinimalEffects ? .ef_storm_min : .ef_stormgust
            effects.append(EffectSpawn(effectID: effectID, durationTicks: EffectID.ef_stormgust.defaultLifetimeTicks + 10))
        case .bs_adrenaline, .bs_adrenaline2:
            effects.append(EffectSpawn(effectID: .ef_hasteup, durationTicks: EffectID.ef_hasteup.defaultLifetimeTicks + 10))
        case .sa_volcano:
            effects.append(EffectSpawn(effectID: .ef_volcano, durationTicks: EffectID.ef_volcano.defaultLifetimeTicks + 10))
        case .sa_deluge:
            effects.append(EffectSpawn(effectID: .ef_deluge, durationTicks: EffectID.ef_deluge.defaultLifetimeTicks + 10))
        case .sa_violentgale:
            effects.append(EffectSpawn(effectID: .ef_violentgale, durationTicks: EffectID.ef_violentgale.defaultLifetimeTicks + 10))
        case .sa_landprotector:
            effects.append(EffectSpawn(effectID: .ef_landprotector, durationTicks: EffectID.ef_landprotector.defaultLifetimeTicks + 10))
        case .cr_slimpitcher:
            soundNames.append("assulter_attack.wav")
            let effectID: EffectID = if level < 6 {
                .ef_slim
            } else if level < 10 {
                .ef_slim2
            } else {
                .ef_slim3
            }
            effects.append(EffectSpawn(effectID: effectID, durationTicks: effectID.defaultLifetimeTicks + 10))
        case .hw_ganbantein:
            soundNames.append("effect\\EF_FireWall.wav")
            effects.append(EffectSpawn(effectID: .ef_ganbantein, durationTicks: EffectID.ef_ganbantein.defaultLifetimeTicks + 10))
        case .hw_gravitation:
            soundNames.append("effect\\wizard_earthspike.wav")
            effects.append(EffectSpawn(effectID: .ef_gravitation, durationTicks: 260))
        case .gs_grounddrift:
            soundNames.append(K2L("effect\\그라운드.wav"))
        case .nj_suiton:
            soundNames.append(K2L("effect\\수둔.wav"))
        case .cr_cultivation:
            effects.append(EffectSpawn(effectID: .ef_beginspell6, anchor: .caster))
        case .npc_iceexplo:
            soundNames.append("effect\\ef_frostdiver.wav")
            effects.append(EffectSpawn(effectID: .ef_icecrash, anchor: .caster))
        case .npc_maxpain_atk:
            effects.append(EffectSpawn(effectID: .ef_maxpain, anchor: .caster))
        case .npc_rayofgenesis, .lg_rayofgenesis:
            soundNames.append("effect\\LG_RAYOFGENESIS.wav")
            effects.append(EffectSpawn(effectID: .ef_new_rayofgenesis))
        case .npc_rainofmeteor:
            let offset = SIMD3<Float>(0, -5.0, 0)
            soundNames.append("effect\\wizard_meteor.wav")
            effects.append(EffectSpawn(effectID: .ef_new_meteorstorm_bottom, anchor: .groundOffset(offset)))
            effects.append(EffectSpawn(effectID: .ef_new_meteorstorm, anchor: .groundOffset(offset)))
        case .npc_grounddrive:
            effects.append(EffectSpawn(effectID: .ef_new_heavens_drive, durationTicks: EffectID.ef_new_heavens_drive.defaultLifetimeTicks + 10))
        case .npc_lockon_laser_atk, .rl_hammer_of_god:
            effects.append(EffectSpawn(effectID: .ef_hammer_of_god))
        case .nc_coldslower:
            effects.append(EffectSpawn(effectID: .ef_coldthrow, anchor: .casterWithGroundTarget))
        case .so_diamonddust:
            soundNames.append("effect\\wl_jackfrost.wav")
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_mineffect_diamonddust, usesSkillLevel: true))
                effects.append(EffectSpawn(effectID: .ef_mineffect_diamonddust_bottom, usesSkillLevel: true))
            } else {
                effects.append(EffectSpawn(effectID: .ef_new_diamonddust, usesSkillLevel: true))
                effects.append(EffectSpawn(effectID: .ef_new_diamonddust_bottom, usesSkillLevel: true))
            }
        case .npc_magma_eruption, .nc_magma_eruption:
            effects.append(EffectSpawn(effectID: .ef_crashearth, durationTicks: EffectID.ef_crashearth.defaultLifetimeTicks + 10))
        case .su_cn_meteor:
            effects.append(EffectSpawn(effectID: .ef_su_cn_meteor_fall))
        case .su_cn_meteor2:
            effects.append(EffectSpawn(effectID: .ef_su_cn_meteor_fall2))
        case .ag_violent_quake_atk:
            effects.append(EffectSpawn(effectID: .ef_violentquake))
        case .ag_all_bloom_atk:
            effects.append(EffectSpawn(effectID: .ef_all_bloom_ground))
        case .abc_abyss_strike:
            effects.append(EffectSpawn(effectID: .ef_abyss_strike))
            effects.append(EffectSpawn(effectID: .ef_abyss_strike_bottom))
            effects.append(EffectSpawn(effectID: .ef_abyss_strike_ground, delay: 0.88))
            effects.append(EffectSpawn(effectID: .ef_abyss_strike_ground_bottom, delay: 0.88))
        default:
            break
        }

        return GroundSkillEffectInfo(
            casterMotion: casterMotion,
            effects: effects,
            soundNames: soundNames
        )
    }
}
