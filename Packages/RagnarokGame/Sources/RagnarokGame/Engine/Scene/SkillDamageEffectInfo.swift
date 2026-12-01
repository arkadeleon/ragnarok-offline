//
//  SkillDamageEffectInfo.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokEffects
import RagnarokModels

struct SkillDamageEffectInfo: Sendable, Equatable {
    enum EffectAnchor: Sendable, Equatable {
        case target
        case source
        case sourceToTarget
        case targetToSource
    }

    struct EffectSpawn: Sendable, Equatable {
        var effectID: EffectID
        var anchor: EffectAnchor
        var count: Int = 0
        var delay: TimeInterval = 0
    }

    struct SoundCue: Sendable, Equatable {
        enum Anchor: Sendable, Equatable {
            case source
            case global
        }

        var name: String
        var anchor: Anchor = .global
    }

    var shakesCamera: Bool = false
    var spawnsArrowShower: Bool = false
    var sounds: [SoundCue] = []
    var effects: [EffectSpawn] = []
}

extension SkillDamageEffectInfo {
    static func keepsAttackMotion(for skillID: SkillID, damageType: DamageType) -> Bool {
        if SkillActionHook.keepsAttackMotion(for: skillID) {
            return true
        }
        switch skillID {
        case .sr_fallenempire,
             .lg_overbrand_brandish,
             .sj_newmoonkick,
             .abc_chain_reaction_shot_atk:
            return true
        case .nc_armscannon:
            return damageType == .multi_hit
        default:
            return false
        }
    }

    static func firstHitExtraDelay(for skillID: SkillID) -> TimeInterval {
        switch skillID {
        case .wl_tetravortex_water, .pr_turnundead:
            0.5
        case .wl_tetravortex_wind:
            1.0
        case .wl_tetravortex_ground:
            1.5
        case .tk_downkick, .tk_turnkick, .sj_solarburst, .sj_prominencekick:
            0.3
        default:
            0
        }
    }

    static func multiHitInterval(for skillID: SkillID) -> TimeInterval {
        skillID == .kn_pierce ? 0.28 : MapObjectHit.multiHitInterval
    }

    static func info(
        for objectSkill: MapObjectSkill,
        performCastEffectID: EffectID,
        isTargetPlayer: Bool,
        usesMinimalEffects: Bool = false
    ) -> SkillDamageEffectInfo {
        guard let skillID = objectSkill.skillID else {
            return SkillDamageEffectInfo()
        }

        var info = SkillDamageEffectInfo()
        let isMultiHitType = objectSkill.damageType == .multi_hit
            || objectSkill.damageType == .multi_hit_endure
            || objectSkill.damageType == .multi_hit_critical
        let rawCount = objectSkill.count > 0 && objectSkill.count <= 36 ? objectSkill.count : 1
        let hitCount = isMultiHitType ? rawCount : 1
        let effectiveLevel = skillID == .kn_pierce ? hitCount : objectSkill.level
        let baseDelay = TimeInterval(objectSkill.attackDelay) / 1000

        info.appendNotifySkillEffects(for: skillID, usesMinimalEffects: usesMinimalEffects)

        // Splash damage skills only trigger target hit/follow effects for select modern skills.
        if objectSkill.damageType == .splash {
            info.appendSkillEffects(for: skillID, hitCount: hitCount, usesMinimalEffects: usesMinimalEffects)
            switch skillID {
            case .ag_destructive_hurricane,
                 .ag_crystal_impact,
                 .ag_crystal_impact_atk,
                 .ag_storm_cannon,
                 .ag_crimson_arrow,
                 .ag_crimson_arrow_atk,
                 .ag_frozen_slash,
                 .iq_oleum_sanctum,
                 .iq_exposion_blaster,
                 .iq_first_brand,
                 .shc_fatal_shadow_crow,
                 .mt_axe_stomp,
                 .mt_rush_quake,
                 .mt_a_machine,
                 .abc_abyss_dagger,
                 .abc_abyss_strike,
                 .wh_hawkboomerang,
                 .abc_from_the_abyss_atk:
                if let hitEffect = effectID(for: skillID) {
                    info.effects.append(EffectSpawn(effectID: hitEffect, anchor: .target, delay: baseDelay))
                }
                if let followEffect = followEffectID(for: skillID, level: effectiveLevel) {
                    info.effects.append(EffectSpawn(effectID: followEffect, anchor: .target, delay: baseDelay))
                }
            default:
                break
            }
            return info
        }

        if objectSkill.damageType == .splash_endure {
            info.appendSkillEffects(for: skillID, hitCount: hitCount, usesMinimalEffects: usesMinimalEffects)
            return info
        }

        let showsCastEffect: Bool = switch skillID {
        case .mg_napalmbeat,
             .mg_safetywall,
             .mg_soulstrike,
             .mg_coldbolt,
             .mg_frostdiver,
             .mg_stonecurse,
             .mg_fireball,
             .mg_firewall,
             .mg_firebolt,
             .mg_lightningbolt,
             .mg_thunderstorm,
             .al_warp,
             .al_incagi,
             .al_decagi,
             .al_crucis,
             .al_angelus,
             .pr_turnundead,
             .wz_waterball,
             .npc_darkstrike,
             .cash_incagi,
             .npc_dragonbreath,
             .rk_dragonbreath,
             .all_odins_recall,
             .return_to_eldicastes,
             .all_guardian_recall,
             .rk_dragonbreath_water:
            false
        default:
            true
        }
        if showsCastEffect, objectSkill.level != -2, performCastEffectID != .ef_none {
            info.effects.append(EffectSpawn(effectID: performCastEffectID, anchor: .source, count: hitCount))
        }

        info.appendSkillEffects(for: skillID, hitCount: hitCount, usesMinimalEffects: usesMinimalEffects)

        switch skillID {
        case .abr_battle_buster:
            info.sounds.append(SoundCue(name: "effect\\MT_SUMMON_ABR_BATTLE_WARIOR.wav", anchor: .source))
        case .abr_dual_cannon_fire:
            info.sounds.append(SoundCue(name: "effect\\MT_SUMMON_ABR_DUAL_CANNON.wav", anchor: .source))
        case .abr_infinity_buster:
            info.sounds.append(SoundCue(name: "effect\\MT_SUMMON_ABR_INFINITY.wav", anchor: .source))
        default:
            break
        }

        if let casterEffect = effectID(for: skillID) {
            info.effects.append(EffectSpawn(effectID: casterEffect, anchor: .sourceToTarget, count: hitCount))
        }

        var followEffect = followEffectID(for: skillID, level: effectiveLevel)

        let rawSkillID = skillID.rawValue
        let isTaekwonRange = rawSkillID >= SkillID.tk_run.rawValue && rawSkillID <= SkillID.sl_ska.rawValue
        var hitEffect: EffectID? = (!isTaekwonRange && rawSkillID < SkillID.tk_mission.rawValue) ? .ef_hit1 : nil

        switch skillID {
        case .sm_magnum, .mg_fireball, .mg_firebolt, .ms_magnum:
            hitEffect = .ef_firehit
        case .mg_coldbolt, .mg_frostdiver:
            hitEffect = .ef_coldhit
        case .mg_lightningbolt:
            hitEffect = .ef_windhit
        case .all_resurrection:
            if objectSkill.damage != 0 {
                hitEffect = .ef_holyhit
                followEffect = nil
            }
        case .kn_pierce, .kn_brandishspear, .kn_spearstab, .kn_spearboomerang,
             .ht_blitzbeat, .npc_waterattack, .npc_groundattack, .npc_fireattack,
             .npc_windattack, .npc_poisonattack, .npc_holyattack, .npc_undeadattack,
             .lk_spiralpierce, .npc_firebreath:
            hitEffect = nil
        case .wz_earthspike, .wz_heavendrive, .npc_grounddrive:
            hitEffect = .ef_earthhit
        case .as_sonicblow:
            hitEffect = .ef_hit1
        case .npc_darknessattack, .sp_curseexplosion, .sp_spa:
            hitEffect = .ef_hitdark
        case .sl_stin, .sl_stun:
            hitEffect = .ef_blue_hit
        case .gc_crossimpact:
            hitEffect = .ef_new_crossimpact_target
        case .wl_soulexpansion:
            hitEffect = .ef_new_soulexpansion_hit
            followEffect = .ef_new_soulexpansion_hit_bottom
        case .lg_cannonspear:
            followEffect = .ef_new_criticalattack
        case .lg_overbrand, .lg_overbrand_brandish:
            hitEffect = .ef_new_overbrand_hit
        case .lg_earthdrive:
            if !isTargetPlayer {
                hitEffect = .ef_new_earthdrive_target
            }
        case .wm_reverberation:
            hitEffect = .ef_new_reverberation_hit
        case .so_earthgrave:
            hitEffect = .ef_new_earthgrave_hit
        case .iq_massive_f_blaster:
            hitEffect = .ef_massive_flame_blaster_hit
            followEffect = .ef_massive_flame_blaster_hit_bottom
        case .cd_arbitrium_atk:
            hitEffect = .ef_arbitrium_hit
        case .abc_deft_stab:
            hitEffect = .ef_deft_stab
        case .abc_frenzy_shot:
            hitEffect = .ef_frenzy_shot_hit
        default:
            break
        }

        let firstHitDelay = baseDelay + firstHitExtraDelay(for: skillID)
        if objectSkill.damage > 0 {
            if let hitEffect {
                info.effects.append(EffectSpawn(effectID: hitEffect, anchor: .target, delay: firstHitDelay))
            }
            if let followEffect {
                info.effects.append(EffectSpawn(effectID: followEffect, anchor: .target, delay: firstHitDelay))
            }
        }

        // Combo and post-execution effects.
        switch skillID {
        case .mo_chaincombo:
            info.effects.append(EffectSpawn(effectID: .ef_teihit1, anchor: .target))
            info.effects.append(EffectSpawn(effectID: .ef_gumgang3, anchor: .source))
            info.effects.append(EffectSpawn(effectID: .ef_chaincombo, anchor: .target))
        case .mo_combofinish:
            info.shakesCamera = true
            info.sounds.append(SoundCue(name: K2L("effect\\mon_맹룡과강.wav")))
            info.effects.append(EffectSpawn(effectID: .ef_gumgang3, anchor: .source))
            info.effects.append(EffectSpawn(effectID: .ef_hitline, anchor: .source))
        case .ch_palmstrike:
            info.shakesCamera = true
            info.sounds.append(SoundCue(name: K2L("effect\\맹호경파산.wav")))
            info.effects.append(EffectSpawn(effectID: .ef_hitline2, anchor: .target))
        case .ch_tigerfist:
            info.shakesCamera = true
            info.effects.append(EffectSpawn(effectID: .ef_bash3d2, anchor: .source))
            info.effects.append(EffectSpawn(effectID: .ef_gumgang3, anchor: .source))
        case .ch_chaincrush:
            info.effects.append(EffectSpawn(effectID: .ef_gumgang3, anchor: .source))
            info.effects.append(EffectSpawn(effectID: .ef_chemical2dash, anchor: .sourceToTarget))
        case .sr_earthshaker:
            info.shakesCamera = true
            info.sounds.append(SoundCue(name: "effect\\SR_EARTHSHAKER.wav"))
            info.effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            info.effects.append(EffectSpawn(effectID: .ef_electric4, anchor: .source))
        case .sr_fallenempire:
            info.shakesCamera = true
            info.sounds.append(SoundCue(name: "effect\\SR_FALLENEMPIRE.wav"))
            info.effects.append(EffectSpawn(effectID: .ef_new_fallenempire, anchor: .target))
            info.effects.append(EffectSpawn(effectID: .ef_new_fallenempire_bottom, anchor: .target))
        case .sr_rampageblaster:
            if objectSkill.sourceObjectID != objectSkill.targetObjectID {
                info.effects.append(EffectSpawn(effectID: .ef_blue_hit, anchor: .target))
                info.effects.append(EffectSpawn(effectID: .ef_quakebody3, anchor: .target))
                info.effects.append(EffectSpawn(effectID: .ef_fireball4, anchor: .sourceToTarget))
            }
        case .rl_qd_shot:
            info.effects.append(EffectSpawn(effectID: .ef_teihit1, anchor: .target))
            info.effects.append(EffectSpawn(effectID: .ef_chaincombo, anchor: .target))
        default:
            break
        }

        let allowsMultiHitLoop = objectSkill.damageType == .normal
            || objectSkill.damageType == .multi_hit
            || objectSkill.damageType == .multi_hit_endure
            || objectSkill.damageType == .multi_hit_critical
        guard allowsMultiHitLoop, hitCount > 1, objectSkill.damage > 0 else {
            return info
        }

        let interval = multiHitInterval(for: skillID)
        var currentHitEffect = hitEffect
        for hitIndex in 1..<hitCount {
            let previousIndex = hitIndex - 1
            let hitDelay = firstHitDelay + interval * TimeInterval(hitIndex)
            var stepFollowEffect: EffectID? = nil

            if skillID == .mo_chaincombo {
                stepFollowEffect = .ef_sonicblowhit
            } else if skillID == .wl_crimsonrock {
                stepFollowEffect = usesMinimalEffects ? nil : .ef_new_crimsonrock_sub
            } else if skillID == .wl_comet {
                if (previousIndex & 1) != 0 {
                    currentHitEffect = nil
                } else if usesMinimalEffects {
                    currentHitEffect = .ef_mineffect_comet_sub_exp
                    stepFollowEffect = .ef_mineffect_comet_sub_exp_bottom
                } else {
                    currentHitEffect = .ef_new_comet_sub_exp
                    stepFollowEffect = .ef_new_comet_sub_exp_bottom
                }
            } else if skillID == .lg_rayofgenesis || skillID == .npc_rayofgenesis {
                stepFollowEffect = .ef_new_rayofgenesis_hit
            }

            switch skillID {
            case .ag_soul_vc_strike,
                 .iq_second_faith,
                 .iq_second_judgement,
                 .cd_effligo,
                 .shc_savage_impact,
                 .shc_eternal_slash,
                 .bo_acidified_zone_water,
                 .bo_acidified_zone_ground,
                 .bo_acidified_zone_wind,
                 .bo_acidified_zone_fire,
                 .em_diamond_storm,
                 .em_terra_drive,
                 .abc_chain_reaction_shot_atk,
                 .em_elemental_buster_fire,
                 .em_elemental_buster_water,
                 .em_elemental_buster_wind,
                 .em_elemental_buster_ground,
                 .em_elemental_buster_poison,
                 .mh_twister_cutter,
                 .mh_absolute_zephyr,
                 .mh_blazing_and_furious:
                stepFollowEffect = followEffectID(for: skillID, level: effectiveLevel)
            case .abc_deft_stab:
                currentHitEffect = nil
                stepFollowEffect = followEffectID(for: skillID, level: effectiveLevel)
            default:
                break
            }

            if let currentHitEffect {
                info.effects.append(EffectSpawn(effectID: currentHitEffect, anchor: .target, delay: hitDelay))
            }
            if let stepFollowEffect {
                info.effects.append(EffectSpawn(effectID: stepFollowEffect, anchor: .target, delay: hitDelay))
            }
        }

        return info
    }

    private static func effectID(for skillID: SkillID) -> EffectID? {
        switch skillID {
        case .mg_soulstrike, .ag_soul_vc_strike: .ef_soulstrike
        case .sm_magnum, .tf_steal, .tf_hiding, .tf_poison, .tf_detoxify: .ef_bash
        case .wz_sightrasher: .ef_sightrasher
        case .wz_stormgust, .npc_widefreeze, .npc_stormgust2, .npc_widefreeze2: .ef_stormgust
        case .wz_jupitel, .npc_darkthunder: .ef_yufitel
        case .wz_firepillar: .ef_firepillar
        case .bs_repairweapon: .ef_repairweapon
        case .bs_weaponperfect: .ef_perfection
        case .bs_maximize: .ef_maxpower
        case .npc_changedarkness: .ef_changedark
        case .npc_changefire: .ef_changefire
        case .npc_changewater: .ef_changecold
        case .npc_changewind: .ef_changewind
        case .npc_changetelekinesis: .ef_changeflame
        case .npc_changeground: .ef_changeearth
        case .npc_changeholy: .ef_chaingeholy
        case .npc_changepoison: .ef_changepoison
        case .npc_selfdestruction: .ef_sui_explosion
        case .npc_suicide: .ef_suicide
        case .npc_darkstrike: .ef_soulstrike2
        case .npc_widesilence, .npc_widestone, .npc_wideconfuse, .npc_widesleep, .npc_widestun, .npc_widesilence2, .npc_widestun2, .npc_widestone2, .npc_widesleep2, .npc_wideconfuse2: .ef_darkcasting
        case .npc_firestorm: .ef_npc_wideweb
        default: nil
        }
    }

    private static func followEffectID(for skillID: SkillID, level: Int = 1) -> EffectID? {
        let base: EffectID? = switch skillID {
        case .nv_basic, .sm_sword, .sm_twohand, .sm_recovery, .sm_bash, .sm_provoke, .sm_endure, .mg_srecovery, .mg_sight, .mg_napalmbeat, .mg_soulstrike, .mg_fireball, .al_dp, .al_demonbane, .al_ruwach, .al_pneuma, .al_teleport, .al_warp, .al_heal, .al_incagi, .al_decagi, .al_holywater, .al_crucis, .al_angelus, .al_blessing, .al_cure, .mc_inccarry, .mc_discount, .mc_overcharge, .mc_pushcart, .mc_identify, .mc_vending, .ac_owl, .ac_vulture, .ac_concentration, .ac_double, .ac_shower, .tf_double, .tf_miss, .tf_steal, .tf_hiding, .tf_poison, .tf_detoxify, .as_cloaking, .mo_fingeroffensive, .mo_combofinish, .ch_tigerfist, .ch_chaincrush, .sn_sharpshooting, .cg_arrowvulcan, .ht_power, .cash_blessing, .cash_incagi, .npc_poison_buster, .kn_chargeatk, .ht_phantasmic, .gc_venompressure, .gc_cloakingexceed, .sr_fallenempire, .so_poison_buster, .sr_rideinlightning: .ef_hit2
        case .mo_balkyoung: .ef_hit3
        case .kn_spearboomerang: .ef_hit4
        case .mc_mammonite: .ef_coin
        case .sm_magnum, .ms_magnum: .ef_magnumbreak
        case .mg_stonecurse: .ef_stonecurse
        case .mg_frostdiver, .wz_frostnova: .ef_frostdiver2
        case .wz_firepillar, .wz_sightrasher, .wz_meteor, .npc_fireattack, .nj_kouenka, .npc_firebreath: .ef_firehit
        case .wz_stormgust, .npc_waterattack, .nj_hyousensou, .npc_jackfrost, .npc_stormgust2, .wl_frostmisty, .wl_jackfrost, .so_diamonddust: .ef_coldhit
        case .wz_vermilion, .npc_windattack: .ef_windhit
        case .wz_estimation: .ef_lockon
        case .kn_bowlingbash, .ht_skidtrap: .ef_bowlingbash
        case .pr_gloria: .ef_gloria
        case .pr_magnificat: .ef_magnificat
        case .kn_pierce, .kn_spearstab, .lk_spiralpierce: .ef_pierce
        case .pr_impositio: .ef_impositio
        case .pr_lexaeterna: .ef_lexaeterna
        case .pr_lexdivina: .ef_lexdivina
        case .pr_suffragium: .ef_suffragium
        case .wz_jupitel: .ef_yufitelhit
        case .ht_blitzbeat, .sn_falconassault: .ef_blitzbeat
        case .as_sonicblow, .mo_chaincombo, .rk_windcutter, .gc_crossimpact: .ef_sonicblowhit
        case .as_venomdust: .ef_venomdust
        case .npc_poison: .ef_enchantpoison
        case .as_grimtooth: .ef_grimtoothatk
        case .all_resurrection: .ef_revive
        case .wz_earthspike, .wz_heavendrive, .wz_quagmire, .npc_groundattack: .ef_earthhit
        case .pr_aspersio, .pr_turnundead, .pr_magnus, .al_holylight, .npc_holyattack: .ef_holyhit
        case .mc_cartrevolution: .ef_cartrevolution
        case .npc_mentalbreaker: .ef_mentalbreak
        case .npc_magicalattack, .npc_psychic_wave, .so_psychic_wave: .ef_magicalatthit
        case .sc_feintbomb: .ef_sui_explosion
        case .npc_darknessattack: .ef_darkattack
        case .npc_comboattack: .ef_comboattack1
        case .npc_guidedattack: .ef_guidedattack
        case .npc_poisonattack: .ef_poisonattack
        case .npc_silenceattack: .ef_silenceattack
        case .npc_stunattack: .ef_stunattack
        case .npc_petrifyattack: .ef_petrifyattack
        case .npc_curseattack: .ef_curseattack
        case .npc_sleepattack: .ef_sleepattack
        case .npc_telekinesisattack: .ef_telekhit
        case .npc_darkbreath: .ef_darkbreath
        case .npc_blooddrain, .wl_drainlife: .ef_blooddrain
        case .npc_energydrain: .ef_energydrain
        case .npc_darkthunder: .ef_yufitel2
        case .npc_widesuck: .ef_blooddrain2
        case .ag_destructive_hurricane, .ag_storm_cannon: .ef_destructive_hurricane_hit
        case .ag_deadly_projection: .ef_deadly_projection_hit
        case .ag_soul_vc_strike: .ef_soul_vc_strike_hit
        case .ag_rock_down: .ef_rockdown_hit
        case .ag_crimson_arrow, .ag_crimson_arrow_atk: .ef_crimson_arrow_hit
        case .ag_frozen_slash: .ef_frozen_slash_hit
        case .shc_savage_impact: .ef_eternal_slash_hit_1
        case .mt_a_machine: .ef_a_machine_hit
        case .cd_effligo: .ef_effligo_hit
        case .ag_crystal_impact, .ag_crystal_impact_atk: .ef_crystal_impact_hit
        case .shc_fatal_shadow_crow: .ef_fatal_shadow_crow_hit
        case .mt_rush_quake: .ef_new_rush_quake_hit
        case .shc_eternal_slash: .ef_eternal_slash_hit_2
        case .mt_axe_stomp: .ef_new_axe_stomp_hit
        case .abc_abyss_dagger, .abc_deft_stab: .ef_abyss_dagger_hit
        case .wh_hawkboomerang: .ef_hawk_boomerang_hit
        case .iq_oleum_sanctum: .ef_oleum_sanctum_hit
        case .iq_exposion_blaster: .ef_explosion_blaster_hit
        case .em_el_deadly_poison: .ef_serpens_hit
        case .abc_chain_reaction_shot_atk: .ef_eternal_slash_hit_3
        case .abc_chain_reaction_shot: .ef_chain_reaction_shot_hitsub
        case .em_el_age_of_ice: .ef_diluvio_hit
        case .em_diamond_storm: .ef_diamond_storm_hit
        case .em_venom_swamp: .ef_venom_swamp_hit
        case .em_el_flamerock: .ef_ardor_hit
        case .em_lightning_land: .ef_lightning_land_hit
        case .iq_first_brand: .ef_first_brand_hit
        case .em_conflagration: .ef_conflagration_hit
        case .tr_soundblend: .ef_sound_blend_red
        case .iq_second_faith: .ef_second_faith_hit
        case .iq_second_judgement: .ef_second_judgement
        case .abc_abyss_strike: .ef_abyss_strike_hit
        case .em_el_storm_wind: .ef_procella_hit
        case .em_el_avalanche: .ef_terremotus_hit
        case .abc_from_the_abyss_atk: .ef_abyss_strike_hit_2
        case .abc_abyss_square: .ef_abyss_dagger_hit_2
        case .em_terra_drive: .ef_terra_drive_hit
        case .em_elemental_buster_fire: .ef_elemental_buster_fire_hit
        case .em_elemental_buster_ground: .ef_elemental_buster_land_hit
        case .em_elemental_buster_poison: .ef_elemental_buster_poison_hit
        case .em_elemental_buster_water: .ef_elemental_buster_water_hit
        case .em_elemental_buster_wind: .ef_elemental_buster_wind_hit
        case .abc_unlucky_rush: .ef_abyss_dagger_hit_3
        case .bo_acidified_zone_fire_atk, .bo_acidified_zone_fire: .ef_acidified_zone_fire_hit
        case .bo_acidified_zone_water_atk, .bo_acidified_zone_water: .ef_acidified_zone_water_hit
        case .bo_acidified_zone_wind_atk, .bo_acidified_zone_wind: .ef_acidified_zone_wind_hit
        case .bo_acidified_zone_ground_atk, .bo_acidified_zone_ground: .ef_acidified_zone_ground_hit
        case .bo_wooden_attack: .ef_wooden_warrior_attack_hit
        case .bo_wooden_throwrock: .ef_wooden_warrior_throwrock_hit
        case .npc_killing_aura: .ef_npc_killing_aura_hit
        case .npc_cane_of_evil_eye: .ef_npc_cane_of_evil_eye
        case .mh_blazing_and_furious, .mh_needle_stinger: .ef_needle_stinger_hit
        case .mh_absolute_zephyr: .ef_absolute_zephyr_hit
        case .mh_twister_cutter: .ef_twister_cutter_hit
        case .mh_glanzen_spies: .ef_glanzen_spies_hit
        case .mh_blast_forge: .ef_blast_forge_hit
        default: nil
        }

        if base == .ef_comboattack1 {
            switch level {
            case 2: return .ef_comboattack2
            case 3: return .ef_comboattack3
            case 4: return .ef_comboattack4
            case 5: return .ef_comboattack5
            default: return .ef_comboattack1
            }
        }
        return base
    }
}
