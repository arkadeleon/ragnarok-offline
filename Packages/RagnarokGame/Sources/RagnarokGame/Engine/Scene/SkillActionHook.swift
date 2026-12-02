//
//  SkillActionHook.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokConstants
import RagnarokEffects
import simd

struct SkillActionHook: Sendable, Equatable {
    enum EffectTarget: Sendable, Equatable {
        case id(EffectID)
        case named(String)
    }

    enum EffectAnchor: Sendable, Equatable {
        case source
        case target
        case sourceWorld
        case targetWorld
        case ground
        case sourceToTarget
        case sourceOffset(SIMD3<Float>)
        case targetOffset(SIMD3<Float>)
        case groundOffset(SIMD3<Float>)
    }

    enum AngleMode: Sendable, Equatable {
        case none
        case fixed(Float)
        case screenAngle(offset: Float)
        case dragonicPierce
        case radiantSpearSide
    }

    enum FlipMode: Sendable, Equatable {
        case none
        case always
        case casterFacingLeft
    }

    struct EffectSpawn: Sendable, Equatable {
        var target: EffectTarget
        var anchor: EffectAnchor
        var level: Int = 0
        var delay: TimeInterval = 0
        var duration: TimeInterval? = nil
        var angleMode: AngleMode = .none
        var scale: Float? = nil
        var flipXMode: FlipMode = .none
        var forcesGroundRender: Bool = false
    }

    struct SoundCue: Sendable, Equatable {
        var name: String
        var delay: TimeInterval = 0
    }

    var effects: [EffectSpawn] = []
    var sounds: [SoundCue] = []

    var isEmpty: Bool {
        effects.isEmpty && sounds.isEmpty
    }
}

extension SkillActionHook {
    static func isSupport(for skillID: SkillID) -> Bool {
        switch skillID {
        case .soa_soul_of_heaven_and_earth, .soa_talisman_of_five_elements, .soa_talisman_of_magician, .soa_talisman_of_protection, .soa_talisman_of_warrior, .sh_blessing_of_mystical_creatures:
            true
        default:
            false
        }
    }

    static func castMotion(for skillID: SkillID) -> Int? {
        switch skillID {
        case .ss_akumukesu, .ss_ankokuryuuakumu, .ss_antenpou, .ss_hitouakumu, .ss_kageakumu,
             .ss_kinryuuhou, .ss_raidenpou, .ss_reiketsuhou, .ss_sekienhou, .ss_shinkirou:
            55
        case .wh_crescive_bolt:
            18
        default:
            nil
        }
    }

    static func attackMotion(for skillID: SkillID) -> Int? {
        switch skillID {
        case .shc_cross_slash, .shc_dancing_knife, .shc_impact_crater, .shc_shadow_stab, .abc_chasing_break,
             .abc_chasing_shot, .abc_hit_and_sliding, .iq_blazing_flame_blast, .bo_explosive_powder, .bo_mayhemic_thorns,
             .dk_chargingpierce, .dk_dragonic_breath, .dk_dragonic_pierce, .dk_hackandslasher, .dk_madness_crusher,
             .dk_servant_w_phantom, .dk_servant_w_sign, .dk_stormslash, .npc_aimed_shower, .ig_cross_rain,
             .ig_grand_judgement, .ig_guardian_shield, .ig_imperial_cross, .ig_judgement_cross, .ig_overslash,
             .ig_radiant_spear, .ig_shield_shooting, .mt_energy_cannonade, .mt_mighty_smash, .mt_powerful_swing,
             .mt_rush_strike, .mt_spark_blaster, .mt_triple_laser, .nw_auto_firing_launcher, .nw_basic_grenade,
             .nw_grenades_dropping, .nw_hasty_fire_in_the_hole, .nw_hidden_card, .nw_intensive_aim, .nw_magazine_for_one,
             .nw_midnight_fallen, .nw_mission_bombard, .nw_only_one_bullet, .nw_spiral_shooting, .nw_the_vigilante_at_night_gun_gatling,
             .nw_the_vigilante_at_night_gun_shotgun, .nw_wild_fire, .nw_wild_shot, .ss_kagegissen, .ss_kagenomai,
             .ske_sky_moon, .ske_sky_sun, .tr_metalic_fury, .wh_crescive_bolt, .wh_galestorm:
            2
        case .dk_hackandslasher_atk:
            0
        case .dk_servantweapon_atk:
            -1
        case .hn_breakinglimit, .hn_doublebowlingbash, .hn_mega_sonic_blow, .hn_rulebreak, .hn_spiral_pierce_max:
            58
        case .hn_ground_gravitation, .hn_hells_drive, .hn_jack_frost_nova, .hn_jupitel_thunder_storm, .hn_napalm_vulcan_strike,
             .hn_shield_chain_rush:
            59
        case .ig_attack_stance, .ig_guard_stance:
            7
        case .ss_akumukesu, .ss_kunaikussetsu, .ss_shinkirou:
            56
        case .ss_ankokuryuuakumu, .ss_antenpou, .ss_hitouakumu, .ss_kageakumu, .ss_kinryuuhou,
             .ss_raidenpou, .ss_reiketsuhou, .ss_sekienhou:
            57
        case .ss_fuumakouchiku, .ss_fuumashouaku, .ss_kunaikaiten, .ss_kunaiwaikyoku, .tr_rhythmshooting:
            9
        case .ske_all_in_the_sky, .ske_dawn_break, .ske_midnight_kick, .ske_rising_moon:
            53
        case .ske_noon_blast, .ske_rising_sun, .ske_sunset_blast:
            52
        case .sh_chul_ho_battering, .sh_chul_ho_sonic_claw, .sh_hogogong_strike, .sh_howling_of_chul_ho:
            54
        default:
            nil
        }
    }

    static func keepsAttackMotion(for skillID: SkillID) -> Bool {
        switch skillID {
        case .abc_abyss_flame_atk, .hn_ground_gravitation, .hn_jack_frost_nova, .hn_meteor_storm_buster, .nw_grenades_dropping, .nw_hasty_fire_in_the_hole, .nw_midnight_fallen, .nw_mission_bombard, .ske_star_burst, .ske_star_cannon, .ske_twinkling_galaxy, .sh_hyun_roks_breeze:
            true
        default:
            false
        }
    }

    static func isWithoutMotion(for skillID: SkillID) -> Bool {
        switch skillID {
        case .dk_madness_crusher:
            true
        default:
            false
        }
    }

    static func keepsAttackSpeed(for skillID: SkillID) -> Bool {
        switch skillID {
        case .bo_explosive_powder, .mt_mighty_smash, .ske_star_cannon, .ske_twinkling_galaxy:
            true
        default:
            false
        }
    }

    static func suppressesSupportSkillArrow(for skillID: SkillID) -> Bool {
        switch skillID {
        case .wh_crescive_bolt:
            true
        default:
            false
        }
    }

    static func suppressesAttackSkillArrow(for skillID: SkillID) -> Bool {
        switch skillID {
        case .abc_chasing_break, .abc_chasing_shot, .wh_crescive_bolt:
            true
        default:
            false
        }
    }

    static func usesGroundSkillLastFrame(for skillID: SkillID) -> Bool {
        switch skillID {
        case .hn_meteor_storm_buster:
            true
        default:
            false
        }
    }

    static func scopeType(for skillID: SkillID) -> Int? {
        switch skillID {
        case .hn_jack_frost_nova:
            -2
        case .hn_meteor_storm_buster, .nw_midnight_fallen, .soa_totem_of_tutelary:
            7
        case .ig_cross_rain, .nw_mission_bombard, .soa_talisman_of_black_tortoise, .sh_hyun_roks_breeze:
            9
        case .nw_basic_grenade, .nw_grenades_dropping:
            3
        case .nw_hasty_fire_in_the_hole, .nw_wild_fire:
            5
        default:
            nil
        }
    }

    static func castHook(for skillID: SkillID, castTime: TimeInterval, usesMinimalEffects: Bool = false) -> SkillActionHook {
        var hook = SkillActionHook()
        switch skillID {
        case .ag_energy_conversion:
            hook.effects.append(EffectSpawn(target: .named("energy_conversion_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("energy_conversion_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .cd_divinus_flos:
            hook.effects.append(EffectSpawn(target: .named("divinus_flos_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("divinus_flos_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .shc_dancing_knife:
            hook.effects.append(EffectSpawn(target: .named("dancing_knife_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("dancing_knife_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .shc_enchanting_shadow:
            hook.effects.append(EffectSpawn(target: .named("enchanting_shadow_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("enchanting_shadow"), anchor: .source))
        case .shc_shadow_exceed:
            hook.effects.append(EffectSpawn(target: .named("shadow_exceed_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .abc_abyss_flame:
            hook.effects.append(EffectSpawn(target: .named("abyss_flame_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("abyss_flame_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .abc_chasing_shot:
            hook.effects.append(EffectSpawn(target: .named("chasing_shot_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("chasing_shot_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .em_psychic_stream:
            hook.effects.append(EffectSpawn(target: .named("psychic_stream_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .iq_blazing_flame_blast:
            hook.effects.append(EffectSpawn(target: .named("blazing_flame_blast_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("blazing_flame_blast_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .bo_mayhemic_thorns:
            hook.effects.append(EffectSpawn(target: .id(.ef_acidified_zone_ground_cast), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .id(.ef_acidified_zone_ground_cast_bottom), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .dk_chargingpierce:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .dk_dragonic_breath:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .dk_dragonic_pierce:
            hook.effects.append(EffectSpawn(target: .named("dragonic_pierce_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .dk_madness_crusher:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .dk_servant_w_phantom:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .npc_aimed_shower:
            hook.effects.append(EffectSpawn(target: .id(.ef_bluecasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .npc_blazing_eruption:
            hook.effects.append(EffectSpawn(target: .id(.ef_bluecasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .npc_block_explosion:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .npc_block_seal:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .npc_frost_field:
            hook.effects.append(EffectSpawn(target: .id(.ef_bluecasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .npc_lightning_judgement:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_breakinglimit:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_white), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_doublebowlingbash:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_ground_gravitation:
            hook.effects.append(EffectSpawn(target: .id(.ef_enhance), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_hells_drive:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_earthdrive_cast), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_jack_frost_nova:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_frostmisty), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_jupitel_thunder_storm:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell5), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_meteor_storm_buster:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell3), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_napalm_vulcan_strike:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_rulebreak:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_white), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_shield_chain_rush:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .hn_spiral_pierce_max:
            hook.effects.append(EffectSpawn(target: .id(.ef_piercebody), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_attack_stance:
            hook.effects.append(EffectSpawn(target: .named("new_attack_stance_cast_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_attack_stance_cast"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_attack_stance_cast_bottom"), anchor: .source))
        case .ig_cross_rain:
            hook.effects.append(EffectSpawn(target: .named("new_cross_rain_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("new_cross_rain_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_grand_judgement:
            hook.effects.append(EffectSpawn(target: .named("new_grand_judgement_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("new_grand_judgement_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_guardian_shield:
            hook.sounds.append(SoundCue(name: "effect\\EF_BeginSpell.wav"))
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_guard_stance:
            hook.effects.append(EffectSpawn(target: .named("new_guard_stance_cast_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_guard_stance_cast"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_guard_stance_cast_bottom"), anchor: .source))
        case .ig_holy_shield:
            hook.effects.append(EffectSpawn(target: .named("new_holy_shield_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("new_holy_shield_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_imperial_pressure:
            hook.effects.append(EffectSpawn(target: .named("imperal_pressure_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_judgement_cross:
            hook.effects.append(EffectSpawn(target: .named("new_judgement_cross_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("new_judgement_cross_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_overslash:
            hook.effects.append(EffectSpawn(target: .named("new_overslash_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_radiant_spear:
            hook.effects.append(EffectSpawn(target: .named("radiant_spear_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_rebound_shield:
            hook.effects.append(EffectSpawn(target: .named("new_rebound_shield_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("new_rebound_shield_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_shield_shooting:
            hook.effects.append(EffectSpawn(target: .named("shield_shooting_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ig_ultimate_sacrifice:
            hook.sounds.append(SoundCue(name: "effect\\EF_BeginSpell.wav"))
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .mt_energy_cannonade:
            hook.effects.append(EffectSpawn(target: .named("energy_cannonade_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("energy_cannonade_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .mt_spark_blaster:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_battle_w_entity), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .mt_triple_laser:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_battle_w_entity), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_auto_firing_launcher:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n1), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_basic_grenade:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n1), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_grenades_dropping:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n1), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_hasty_fire_in_the_hole:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n1), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_hidden_card:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n3), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_magazine_for_one:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_midnight_fallen:
            hook.effects.append(EffectSpawn(target: .named("midnight_fallen_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_mission_bombard:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n3), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_only_one_bullet:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_spiral_shooting:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_the_vigilante_at_night:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_wild_fire:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .nw_wild_shot:
            hook.effects.append(EffectSpawn(target: .named("wild_shot_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_akumukesu:
            hook.effects.append(EffectSpawn(target: .id(.ef_gumgang6), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_ankokuryuuakumu:
            hook.effects.append(EffectSpawn(target: .id(.ef_blackbody), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_new_epiclesis_cast), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_antenpou:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell7), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_fuumakouchiku:
            hook.effects.append(EffectSpawn(target: .id(.ef_darkcasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .id(.ef_rotate_line_gray), anchor: .source))
        case .ss_fuumashouaku:
            hook.effects.append(EffectSpawn(target: .id(.ef_darkcasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .id(.ef_rotate_line_gray), anchor: .source))
        case .ss_hitouakumu:
            hook.effects.append(EffectSpawn(target: .id(.ef_blackbody), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_new_epiclesis_cast), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_kageakumu:
            hook.effects.append(EffectSpawn(target: .id(.ef_blackbody), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_new_epiclesis_cast), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_kagegissen:
            hook.effects.append(EffectSpawn(target: .id(.ef_darkcasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_kagenomai:
            hook.effects.append(EffectSpawn(target: .id(.ef_darkcasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_kinryuuhou:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_kunaikussetsu:
            hook.effects.append(EffectSpawn(target: .id(.ef_darkcasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .id(.ef_rotate_line_gray), anchor: .source))
        case .ss_kunaiwaikyoku:
            hook.effects.append(EffectSpawn(target: .id(.ef_darkcasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .id(.ef_rotate_line_gray), anchor: .source))
        case .ss_raidenpou:
            hook.effects.append(EffectSpawn(target: .named("new_raidenpou_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_reiketsuhou:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell2), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_sekienhou:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell3), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ss_shinkirou:
            hook.effects.append(EffectSpawn(target: .id(.ef_volcano_black), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .id(.ef_mystery_illusion_cast_bottom), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ske_all_in_the_sky:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n8), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ske_dawn_break:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ske_enchanting_sky:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n2), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ske_midnight_kick:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ske_sky_moon:
            hook.effects.append(EffectSpawn(target: .named("sky_moon_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("sky_moon_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ske_star_burst:
            hook.effects.append(EffectSpawn(target: .id(.ef_bluecasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ske_star_cannon:
            hook.effects.append(EffectSpawn(target: .id(.ef_bluecasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .ske_twinkling_galaxy:
            hook.effects.append(EffectSpawn(target: .id(.ef_bluecasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_circle_of_directions_and_elementals:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_heal_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_exorcism_of_malicious_soul:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_soul_gathering:
            hook.effects.append(EffectSpawn(target: .id(.ef_darkcasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_soul_of_heaven_and_earth:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_heal_blue), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_black_tortoise:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_swirl), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_blue_dragon:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n8), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_five_elements:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n1), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_four_bearing_god:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_white), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_magician:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n1), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_protection:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n1), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_red_phoenix:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n3), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_soul_stealing:
            hook.effects.append(EffectSpawn(target: .id(.ef_bluecasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_warrior:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n1), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_talisman_of_white_tiger:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .soa_totem_of_tutelary:
            hook.effects.append(EffectSpawn(target: .id(.ef_greencasting), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_blessing_of_mystical_creatures:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_chul_ho_battering:
            hook.effects.append(EffectSpawn(target: .named("chul_ho_battering_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_colors_of_hyun_rok:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_hogogong_strike:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n3), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_howling_of_chul_ho:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n3), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_hyun_roks_breeze:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n4), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_hyun_rok_cannon:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n4), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_hyun_rok_spirit_power:
            hook.effects.append(EffectSpawn(target: .named("hyun_rok_spirit_power_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("hyun_rok_spirit_power_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_ki_sul_rampage:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n2), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_ki_sul_water_spraying:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell6), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_marine_festival_of_ki_sul:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n8), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_sandy_festival_of_ki_sul:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_n5), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .sh_temporary_communion:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell_ring_yellow), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_ain_rhapsody:
            hook.effects.append(EffectSpawn(target: .named("ain_rhapsody_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_gef_nocturn:
            hook.effects.append(EffectSpawn(target: .named("gef_nocturn_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("gef_nocturn_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_jawaii_serenade:
            hook.effects.append(EffectSpawn(target: .named("jawaii_serenade_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("jawaii_serenade_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_kvasir_sonata:
            hook.effects.append(EffectSpawn(target: .named("kvasirsonata_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("kvasirsonata_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_mystic_symphony:
            hook.effects.append(EffectSpawn(target: .named("mysticsymphony_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_pron_march:
            hook.effects.append(EffectSpawn(target: .named("pronmarch_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("pronmarch_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_rhythmical_wave:
            hook.effects.append(EffectSpawn(target: .named("rhythmical_wave_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("rhythmical_wave_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_rhythmshooting:
            hook.effects.append(EffectSpawn(target: .named("rhythmshooting_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("rhythmshooting_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_roki_capriccio:
            hook.effects.append(EffectSpawn(target: .named("roki_capriccio_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("roki_capriccio_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .tr_roseblossom:
            hook.effects.append(EffectSpawn(target: .named("roseblossom_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("roseblossom_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .wh_calamitygale:
            hook.effects.append(EffectSpawn(target: .named("calumitygale_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .wh_crescive_bolt:
            hook.effects.append(EffectSpawn(target: .named("crescivebolt_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .wh_galestorm:
            hook.effects.append(EffectSpawn(target: .named("galestorm_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        case .wh_wild_walk:
            hook.effects.append(EffectSpawn(target: .named("wild_walk_cast"), anchor: .source, duration: castTime > 0 ? castTime : nil))
            hook.effects.append(EffectSpawn(target: .named("wild_walk_cast_bottom"), anchor: .source, duration: castTime > 0 ? castTime : nil))
        default:
            break
        }
        return hook
    }

    static func targetCastHook(for skillID: SkillID, castTime: TimeInterval, usesMinimalEffects: Bool = false) -> SkillActionHook {
        var hook = SkillActionHook()
        switch skillID {
        case .dk_servant_w_sign:
            hook.effects.append(EffectSpawn(target: .named("servant_sign_down_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("servant_sign_down"), anchor: .source))
        case .nw_only_one_bullet:
            hook.effects.append(EffectSpawn(target: .named("only_one_bullet"), anchor: .target))
        case .ske_all_in_the_sky:
            hook.effects.append(EffectSpawn(target: .named("ske_all_in_the_sky"), anchor: .target))
        default:
            break
        }
        return hook
    }

    static func groundCastHook(for skillID: SkillID, castTime: TimeInterval, usesMinimalEffects: Bool = false) -> SkillActionHook {
        var hook = SkillActionHook()
        switch skillID {
        case .hn_jack_frost_nova:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_jackfrost_art), anchor: .ground, duration: castTime > 0 ? castTime * 16.0 / 24.0 : nil))
        default:
            break
        }
        return hook
    }

    static func effectHook(for skillID: SkillID, level: Int, attackDelay: TimeInterval = 0, usesMinimalEffects: Bool = false) -> SkillActionHook {
        var hook = SkillActionHook()
        switch skillID {
        case .ag_energy_conversion:
            hook.effects.append(EffectSpawn(target: .named("energy_conversion"), anchor: .source))
        case .cd_divinus_flos:
            hook.effects.append(EffectSpawn(target: .named("divinus_flos"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("divinus_flos_bottom"), anchor: .target))
        case .shc_cross_slash:
            hook.effects.append(EffectSpawn(target: .named("cross_slash"), anchor: .target))
        case .shc_impact_crater:
            hook.effects.append(EffectSpawn(target: .named("impact_crater"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("impact_crater_bottom"), anchor: .source))
        case .shc_shadow_exceed:
            hook.effects.append(EffectSpawn(target: .id(.ef_shc_shadow_exceed), anchor: .source))
        case .shc_shadow_stab:
            hook.effects.append(EffectSpawn(target: .named("shadow_stab"), anchor: .source, angleMode: .screenAngle(offset: 0)))
        case .abc_abyss_flame:
            hook.effects.append(EffectSpawn(target: .named("abyss_flame"), anchor: .source))
        case .abc_abyss_flame_atk:
            hook.effects.append(EffectSpawn(target: .named("abyss_flame_target"), anchor: .target))
        case .abc_chasing_break:
            hook.effects.append(EffectSpawn(target: .id(.ef_abc_chasing_line), anchor: .sourceToTarget))
            for index in 0..<8 {
                let delay = TimeInterval(Int.random(in: 0..<150)) / 1000.0
                hook.effects.append(EffectSpawn(
                    target: .named("chasing_break"),
                    anchor: .target,
                    delay: delay,
                    angleMode: .fixed(Float(index * 45)),
                    scale: 0.15,
                    forcesGroundRender: true
                ))
            }
        case .abc_chasing_shot:
            hook.effects.append(EffectSpawn(target: .id(.ef_abc_chasing_line), anchor: .sourceToTarget))
            for angle in stride(from: 0, to: 360, by: 45) {
                hook.effects.append(EffectSpawn(
                    target: .named("chasing_shot_single"),
                    anchor: .target,
                    angleMode: .fixed(Float(angle)),
                    scale: 0.15,
                    forcesGroundRender: true
                ))
            }
        case .em_psychic_stream:
            hook.effects.append(EffectSpawn(target: .named("psychic_stream"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("psychic_stream_bottom"), anchor: .target))
        case .iq_blazing_flame_blast:
            hook.effects.append(EffectSpawn(target: .named("blazing_flame_blast"), anchor: .target))
        case .bo_dust_explosion:
            for delayMs in stride(from: 0, to: 600, by: 200) {
                let quadrant = Int.random(in: 0..<4)
                for q in [quadrant, (quadrant + 2) % 4] {
                    let rx = Float(Int.random(in: 0..<15)) * EffectSpace.effectToWorldScale
                    let rz = Float(Int.random(in: 0..<15)) * EffectSpace.effectToWorldScale
                    let ox: Float = (q == 1 || q == 2) ? rx : -rx
                    let oz: Float = (q == 0 || q == 1) ? rz : -rz
                    hook.effects.append(EffectSpawn(
                        target: .named("dust_explosion"),
                        anchor: .targetOffset([ox, 0, oz]),
                        delay: TimeInterval(delayMs) / 1000.0
                    ))
                }
            }
        case .bo_explosive_powder:
            hook.effects.append(EffectSpawn(target: .named("explosive_powder"), anchor: .source))
        case .bo_mayhemic_thorns:
            hook.effects.append(EffectSpawn(target: .named("mayhemic_thorns"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("mayhemic_thorns_bottom"), anchor: .target))
        case .bo_mystery_powder:
            hook.effects.append(EffectSpawn(target: .named("mistery_powder"), anchor: .target))
        case .dk_chargingpierce:
            hook.effects.append(EffectSpawn(target: .named("chargingpierce_cast_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("chargingpierce_cast"), anchor: .source))
        case .dk_dragonic_breath:
            hook.effects.append(EffectSpawn(target: .named("dragonic_breath_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("dragonic_breath"), anchor: .target))
        case .dk_dragonic_pierce:
            let delay = max(0, attackDelay)
            hook.effects.append(EffectSpawn(
                target: .named("dragonic_pierce_horizon"),
                anchor: .target,
                delay: delay,
                angleMode: .dragonicPierce
            ))
            hook.effects.append(EffectSpawn(
                target: .named("dragonic_pierce_bottom"),
                anchor: .target,
                delay: delay
            ))
        case .dk_hackandslasher:
            hook.effects.append(EffectSpawn(target: .named("hackandslash_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("hackandslash"), anchor: .source))
        case .dk_stormslash:
            let clampedLevel = max(1, min(level, 5))
            let delay = attackDelay > 0 ? attackDelay * 0.5 + 0.03 : 0.08
            hook.effects.append(EffectSpawn(
                target: .named("stormslash_\(clampedLevel)"),
                anchor: .source,
                delay: delay
            ))
            for index in 0..<clampedLevel {
                let variant = Int.random(in: 1...4)
                hook.sounds.append(SoundCue(
                    name: "effect\\DK_STORMSLASH\(variant).wav",
                    delay: delay + TimeInterval(index * 15) / 60.0
                ))
            }
        case .dk_vigor:
            hook.effects.append(EffectSpawn(target: .named("vigor_cast"), anchor: .source))
        case .npc_aimed_shower:
            hook.sounds.append(SoundCue(name: "effect\\NPC_AIMED_SHOWER.wav"))
            hook.effects.append(EffectSpawn(target: .id(.ef_tetra_vortex_wind_exp), anchor: .source))
        case .npc_blazing_eruption:
            hook.sounds.append(SoundCue(name: "effect\\NPC_BLAZING_ERUPTION.wav"))
            hook.effects.append(EffectSpawn(target: .id(.ef_volcano), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_tetra_vortex_fire_ground), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_tetra_vortex_fire_exp), anchor: .source))
        case .npc_block_explosion:
            hook.effects.append(EffectSpawn(target: .id(.ef_the_w_protection_reuse), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_elemental_buster_fire_reuse), anchor: .target))
        case .npc_frost_field:
            hook.sounds.append(SoundCue(name: "effect\\NPC_FROST_FIELD.wav"))
            hook.effects.append(EffectSpawn(target: .id(.ef_destructive_hurricane_bottom_reuse), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_crystal_impact_bottom_reuse), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_new_diamonddust_bottom), anchor: .target))
        case .npc_lightning_judgement:
            hook.sounds.append(SoundCue(name: "effect\\NPC_LIGHTNING_JUDGEMENT.wav"))
            hook.effects.append(EffectSpawn(target: .named("spark_blaster_bottom"), anchor: .source))
        case .npc_reset_efst:
            hook.sounds.append(SoundCue(name: "effect\\NPC_RESET_EFST.wav"))
            hook.effects.append(EffectSpawn(target: .id(.ef_new_judex_target_reuse), anchor: .source))
        case .hn_breakinglimit:
            hook.effects.append(EffectSpawn(target: .named("breakinglimit"), anchor: .source))
        case .hn_doublebowlingbash:
            hook.effects.append(EffectSpawn(target: .named("double_bowlingbash"), anchor: .source))
        case .hn_hells_drive:
            let count = max(1, (max(1, level) - 1) / 3 * 2 + 3)
            let columns = Array(0..<count).shuffled()
            let rows = Array(0..<count).shuffled()
            for index in 0..<count {
                let offsetX = Float(columns[index] - count / 2)
                let offsetZ = -Float(rows[index] - count / 2)
                let delay = TimeInterval(index * 32) / 1000.0
                hook.effects.append(EffectSpawn(
                    target: .named("hells_drive_bottom"),
                    anchor: .sourceOffset([offsetX, 0, offsetZ]),
                    delay: delay
                ))
                let variant = Int.random(in: 0...3)
                hook.effects.append(EffectSpawn(
                    target: .named(String(format: "hells_drive_%02d", variant)),
                    anchor: .sourceOffset([offsetX, 0, offsetZ]),
                    delay: delay
                ))
            }
        case .hn_jupitel_thunder_storm:
            hook.effects.append(EffectSpawn(target: .id(.ef_beginspell), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_hn_jupitel_thunder_storm), anchor: .source))
        case .hn_mega_sonic_blow:
            hook.effects.append(EffectSpawn(target: .id(.ef_sonicblow), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("mega_sonic_blow"), anchor: .source))
        case .hn_overcoming_crisis:
            hook.effects.append(EffectSpawn(target: .named("overcoming_crisis"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("overcoming_crisis_bottom"), anchor: .source))
        case .hn_rulebreak:
            hook.effects.append(EffectSpawn(target: .named("rulebreak"), anchor: .source))
        case .hn_shield_chain_rush:
            hook.effects.append(EffectSpawn(target: .named("shield_chain_rush"), anchor: .target))
        case .hn_spiral_pierce_max:
            if !usesMinimalEffects {
                hook.effects.append(EffectSpawn(target: .named("spiral_pierce_max_aura_bottom"), anchor: .source))
            }
            hook.effects.append(EffectSpawn(target: .named("spiral_pierce_max_aura"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("spiral_pierce_max"), anchor: .sourceWorld, angleMode: .screenAngle(offset: 0)))
        case .ig_attack_stance:
            hook.effects.append(EffectSpawn(target: .named("new_attack_stance"), anchor: .source))
        case .ig_grand_judgement:
            hook.effects.append(EffectSpawn(target: .named("new_grand_judgement"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("new_grand_judgement_bottom"), anchor: .target))
            for index in 0..<8 {
                let quadrant = index & 3
                var offset = SIMD3<Float>.zero
                let rx = Float(Int.random(in: 0...8)) * EffectSpace.effectToWorldScale
                let rz = Float(Int.random(in: 0...8)) * EffectSpace.effectToWorldScale
                switch quadrant {
                case 1:
                    offset = [rx, 0, -rz]
                case 2:
                    offset = [rx, 0, rz]
                case 3:
                    offset = [-rx, 0, -rz]
                default:
                    break
                }
                hook.effects.append(EffectSpawn(
                    target: .named("new_grand_judgement_sub"),
                    anchor: .targetOffset(offset),
                    delay: TimeInterval(140 * (index + 1)) / 1000.0
                ))
            }
        case .ig_guardian_shield:
            hook.effects.append(EffectSpawn(target: .named("new_guardianshield"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_guardianshield_bottom"), anchor: .source))
        case .ig_guard_stance:
            hook.effects.append(EffectSpawn(target: .named("new_guard_stance"), anchor: .source))
        case .ig_holy_shield:
            hook.effects.append(EffectSpawn(target: .named("new_holy_shield"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_holy_shield_bottom"), anchor: .source))
        case .ig_imperial_cross:
            hook.effects.append(EffectSpawn(target: .named("imperial_cross"), anchor: .target))
        case .ig_imperial_pressure:
            hook.effects.append(EffectSpawn(target: .named("imperial_pressure"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("imperial_pressure_bottom"), anchor: .target))
        case .ig_judgement_cross:
            hook.effects.append(EffectSpawn(target: .named("new_judgement_cross_shot"), anchor: .source))
        case .ig_overslash:
            hook.effects.append(EffectSpawn(target: .named("new_overslash"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("new_overslash_bottom"), anchor: .target))
        case .ig_radiant_spear:
            hook.effects.append(EffectSpawn(target: .named("radiant_spear_leftdown_bottom"), anchor: .targetWorld, angleMode: .radiantSpearSide))
            hook.effects.append(EffectSpawn(target: .named("radiant_spear_leftdown"), anchor: .targetWorld, angleMode: .radiantSpearSide))
        case .ig_rebound_shield:
            hook.effects.append(EffectSpawn(target: .named("new_rebound_shield"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_rebound_shield_bottom"), anchor: .source))
        case .ig_shield_shooting:
            hook.sounds.append(SoundCue(name: "effect\\IG_SHIELD_SHOOTING.wav"))
            hook.effects.append(EffectSpawn(target: .id(.ef_shield_shooting), anchor: .source))
        case .ig_ultimate_sacrifice:
            hook.effects.append(EffectSpawn(target: .named("ultimatesacrifice_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("ultimatesacrifice"), anchor: .source))
        case .mt_energy_cannonade:
            hook.effects.append(EffectSpawn(target: .named("energy_cannonade"), anchor: .sourceWorld, angleMode: .screenAngle(offset: 180.0)))
        case .mt_mighty_smash:
            hook.effects.append(EffectSpawn(target: .named("mighty_smash"), anchor: .source))
        case .mt_powerful_swing:
            if !usesMinimalEffects {
                hook.effects.append(EffectSpawn(target: .named("powerful_swing_bottom"), anchor: .source, angleMode: .screenAngle(offset: 180.0)))
            }
            hook.effects.append(EffectSpawn(target: .named("powerful_swing"), anchor: .target, flipXMode: .casterFacingLeft))
        case .mt_rush_strike:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_crossimpact_hit), anchor: .sourceToTarget))
            hook.effects.append(EffectSpawn(target: .named("rush_strike_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("rush_strike"), anchor: .target, flipXMode: .casterFacingLeft))
        case .mt_spark_blaster:
            hook.effects.append(EffectSpawn(target: .named("spark_blaster"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("spark_blaster_bottom"), anchor: .target))
        case .nw_auto_firing_launcher:
            hook.effects.append(EffectSpawn(target: .named("auto_firing_launcher"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("auto_firing_launcher_bottom"), anchor: .target))
        case .nw_grenade_fragment:
            let suffix: String? = switch level {
            case 1: "water"
            case 2: "wind"
            case 3: "earth"
            case 4: "fire"
            case 5: "darkness"
            case 6: "saint"
            case 7: "reset"
            default: nil
            }
            if let suffix {
                hook.effects.append(EffectSpawn(target: .named("grenade_fragment_\(suffix)"), anchor: .source))
            }
        case .nw_hidden_card:
            hook.effects.append(EffectSpawn(target: .named("hiddencard"), anchor: .source))
        case .nw_intensive_aim:
            hook.effects.append(EffectSpawn(target: .named("intensiveaim_helix"), anchor: .source))
        case .nw_magazine_for_one:
            hook.effects.append(EffectSpawn(target: .named("magazine_for_one"), anchor: .target))
        case .nw_spiral_shooting:
            hook.effects.append(EffectSpawn(target: .named("spiral_shooting"), anchor: .target))
        case .nw_the_vigilante_at_night_gun_gatling:
            hook.effects.append(EffectSpawn(target: .named("the_vigilante_at_night_bottom"), anchor: .source))
            for index in 0..<7 {
                let ox = Float((index % 2) * 15 - Int.random(in: 0..<15)) * EffectSpace.effectToWorldScale
                let oy = Float(((index % 4) / 2) * 15 - Int.random(in: 0..<15)) * EffectSpace.effectToWorldScale
                let scale = Float(Int.random(in: 0..<51) + 50) * 0.01
                hook.effects.append(EffectSpawn(
                    target: .named("the_vigilante_at_night_crack"),
                    anchor: .targetOffset([ox, -oy, 0]),
                    delay: TimeInterval(index * 32) / 1000.0,
                    scale: scale
                ))
            }
        case .nw_the_vigilante_at_night_gun_shotgun:
            hook.effects.append(EffectSpawn(target: .named("the_vigilante_at_night_bottom"), anchor: .source))
            for index in 0..<4 {
                let ox = Float((index % 2) * 10 - Int.random(in: 0..<10)) * EffectSpace.effectToWorldScale
                let oy = Float(((index % 4) / 2) * 10 - Int.random(in: 0..<10)) * EffectSpace.effectToWorldScale
                let scale = Float(Int.random(in: 0..<31) + 70) * 0.01
                hook.effects.append(EffectSpawn(
                    target: .named("the_vigilante_at_night_crack"),
                    anchor: .targetOffset([ox, -oy, 0]),
                    delay: TimeInterval(index * 32) / 1000.0,
                    scale: scale
                ))
            }
        case .nw_wild_shot:
            for (index, angle) in stride(from: 0, to: 360, by: 45).enumerated() {
                let rad = Float(angle) * .pi / 180.0
                let distZ = Float(max(3, Int.random(in: 0..<5)))
                let distX = Float(max(3, Int.random(in: 0..<5)))
                let offsetX = sinf(rad) * distX
                let offsetZ = -cosf(rad) * distZ
                hook.effects.append(EffectSpawn(
                    target: .named("wild_shot"),
                    anchor: .targetOffset([offsetX, 0, offsetZ]),
                    delay: TimeInterval(index * 32) / 1000.0
                ))
            }
        case .ss_akumukesu:
            hook.effects.append(EffectSpawn(target: .named("akumukesu"), anchor: .target))
        case .ss_ankokuryuuakumu:
            hook.effects.append(EffectSpawn(target: .named("ankokuryuuakumu_00"), anchor: .source))
        case .ss_antenpou:
            hook.effects.append(EffectSpawn(target: .named("antenpou"), anchor: .sourceWorld))
        case .ss_four_charm:
            let suffix: String = switch level {
            case 1: "ice"
            case 2: "earth"
            case 3: "fire"
            default: "wind"
            }
            hook.effects.append(EffectSpawn(target: .named("four_charm_\(suffix)_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("four_charm_\(suffix)"), anchor: .source))
        case .ss_hitouakumu:
            hook.effects.append(EffectSpawn(target: .named("hitouakumu"), anchor: .sourceWorld))
            for ring in 0..<3 {
                let count = Int.random(in: 0..<5) + 15
                let step = 360.0 / Float(count)
                let order = Array(0..<count).shuffled()
                for index in 0..<count {
                    let jitter = step >= 1 ? Float(Int.random(in: 0..<Int(step))) : 0
                    hook.effects.append(EffectSpawn(
                        target: .named(String(format: "hitouakumu_%02d", ring)),
                        anchor: .sourceWorld,
                        delay: TimeInterval((order[index] + ring * 10) * 32) / 1000.0,
                        angleMode: .fixed(Float(index) * step + jitter)
                    ))
                }
            }
        case .ss_kagegissen:
            hook.effects.append(EffectSpawn(target: .named("new_kagegissen"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_kagegissen_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_kagegissen_moon_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("new_kagegissen_hit"), anchor: .target))
        case .ss_kagenomai:
            hook.effects.append(EffectSpawn(target: .named("kagenomai"), anchor: .target))
        case .ss_kinryuuhou:
            hook.effects.append(EffectSpawn(target: .named("kinryuuhou"), anchor: .sourceWorld, angleMode: .screenAngle(offset: 0)))
        case .ss_kunaikaiten:
            let names = ["kunaikaiten_bottom", "kunaikaiten_00", "kunaikaiten_01", "kunaikaiten_02"]
            for wave in 0..<4 {
                let delay = TimeInterval(wave * 480) / 1000.0
                for name in names {
                    hook.effects.append(EffectSpawn(target: .named(name), anchor: .sourceWorld, delay: delay))
                }
            }
        case .ss_kunaikussetsu:
            hook.effects.append(EffectSpawn(target: .named("kunaikussetsu"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("kunaikussetsu_end"), anchor: .target))
            if !usesMinimalEffects {
                hook.effects.append(EffectSpawn(target: .named("kunaikussetsu_bottom"), anchor: .target))
            }
            hook.effects.append(EffectSpawn(target: .named("kunaikussetsu_bottom_end"), anchor: .target))
        case .ss_raidenpou:
            hook.effects.append(EffectSpawn(target: .named("new_raidenpou_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("new_raidenpou"), anchor: .target))
        case .ss_sekienhou:
            hook.effects.append(EffectSpawn(target: .id(.ef_tetra_vortex_fire_ground), anchor: .targetWorld))
            hook.effects.append(EffectSpawn(target: .named("new_sekienhou"), anchor: .targetWorld, angleMode: .fixed(270.0)))
        case .ske_dawn_break:
            hook.effects.append(EffectSpawn(target: .named("ske_dawn_break"), anchor: .source))
        case .ske_midnight_kick:
            hook.effects.append(EffectSpawn(target: .named("ske_midnight_kick"), anchor: .source))
        case .ske_noon_blast:
            hook.effects.append(EffectSpawn(target: .named("ske_noon_blast"), anchor: .target))
        case .ske_sky_moon:
            hook.effects.append(EffectSpawn(target: .named("sky_moon"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("sky_moon_bottom"), anchor: .target))
        case .ske_sky_sun:
            hook.effects.append(EffectSpawn(target: .named("sky_sun"), anchor: .source))
            for index in 0..<6 {
                let ox = Float(15 - Int.random(in: 0..<30)) * EffectSpace.effectToWorldScale
                let oz = -Float(15 - Int.random(in: 0..<30)) * EffectSpace.effectToWorldScale
                hook.effects.append(EffectSpawn(
                    target: .named("sky_sun_small"),
                    anchor: .targetOffset([ox, 0, oz]),
                    delay: TimeInterval(index * 32) / 1000.0
                ))
            }
        case .ske_star_light_kick:
            hook.effects.append(EffectSpawn(target: .named("star_light_kick"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("star_light_kick_bottom"), anchor: .target))
        case .ske_sunset_blast:
            hook.effects.append(EffectSpawn(target: .named("sunset_blast"), anchor: .target))
            for index in 0..<6 {
                let ox = Float(15 - Int.random(in: 0..<30)) * EffectSpace.effectToWorldScale
                let oz = -Float(15 - Int.random(in: 0..<30)) * EffectSpace.effectToWorldScale
                hook.effects.append(EffectSpawn(
                    target: .named("sunset_blast_small"),
                    anchor: .targetOffset([ox, 0, oz]),
                    delay: TimeInterval(index * 32) / 1000.0
                ))
            }
        case .soa_circle_of_directions_and_elementals:
            hook.effects.append(EffectSpawn(target: .named("circle_directions_elements"), anchor: .target))
        case .soa_exorcism_of_malicious_soul:
            hook.effects.append(EffectSpawn(target: .named("exorcism_of_malicuous_soul"), anchor: .target))
        case .soa_soul_gathering:
            hook.effects.append(EffectSpawn(target: .named("soul_gathering"), anchor: .target))
        case .soa_soul_of_heaven_and_earth:
            hook.effects.append(EffectSpawn(target: .named("soul_of_heaven_and_earth"), anchor: .source))
        case .soa_talisman_of_blue_dragon:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_blue_dragon"), anchor: .target))
        case .soa_talisman_of_five_elements:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_the_five_elements"), anchor: .target))
        case .soa_talisman_of_four_bearing_god:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_four_bearing_god"), anchor: .target))
        case .soa_talisman_of_magician:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_magician"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("talisman_of_magician_bottom"), anchor: .target))
        case .soa_talisman_of_protection:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_protection"), anchor: .target))
        case .soa_talisman_of_red_phoenix:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_red_phoenix_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("talisman_of_red_phoenix"), anchor: .target))
        case .soa_talisman_of_soul_stealing:
            hook.effects.append(EffectSpawn(target: .id(.ef_absorbspirits), anchor: .target))
        case .soa_talisman_of_warrior:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_warrior"), anchor: .target))
        case .soa_talisman_of_white_tiger:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_white_tiger"), anchor: .target))
        case .sh_blessing_of_mystical_creatures:
            hook.effects.append(EffectSpawn(target: .named("blessing_of_mystical_creatures"), anchor: .target))
        case .sh_chul_ho_battering:
            hook.effects.append(EffectSpawn(target: .named("chul_ho_battering"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("chul_ho_battering_bottom"), anchor: .target))
        case .sh_chul_ho_sonic_claw:
            hook.effects.append(EffectSpawn(target: .named("chul_ho_sonic_claw"), anchor: .source))
        case .sh_colors_of_hyun_rok:
            let suffix: String? = switch level {
            case 1: "water"
            case 2: "wind"
            case 3: "earth"
            case 4: "fire"
            case 5: "darkness"
            case 6: "saint"
            case 7: "reset"
            default: nil
            }
            if let suffix {
                hook.effects.append(EffectSpawn(target: .named("colors_of_hyun_rok_\(suffix)"), anchor: .source))
            }
        case .sh_howling_of_chul_ho:
            hook.effects.append(EffectSpawn(target: .named("howling_of_chul_ho"), anchor: .source))
        case .sh_hyun_rok_cannon:
            hook.effects.append(EffectSpawn(target: .named("hyun_rok_cannon"), anchor: .sourceWorld, angleMode: .screenAngle(offset: 0)))
        case .sh_hyun_rok_spirit_power:
            hook.effects.append(EffectSpawn(target: .named("hyun_rok_spirit_power"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("hyun_rok_spirit_power_bottom"), anchor: .target))
        case .sh_ki_sul_rampage:
            hook.effects.append(EffectSpawn(target: .named("ki_sul_rampage_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("ki_sul_rampage"), anchor: .source))
        case .sh_ki_sul_water_spraying:
            hook.effects.append(EffectSpawn(target: .named("ki_sul_water_spraying"), anchor: .source))
        case .sh_marine_festival_of_ki_sul:
            hook.effects.append(EffectSpawn(target: .named("marine_festival_of_ki_sul_bottom"), anchor: .source))
        case .sh_sandy_festival_of_ki_sul:
            hook.effects.append(EffectSpawn(target: .named("sandy_festival_of_ki_sul_bottom"), anchor: .source))
        case .sh_temporary_communion:
            hook.effects.append(EffectSpawn(target: .named("temporary_communion"), anchor: .source))
        case .tr_ain_rhapsody:
            hook.effects.append(EffectSpawn(target: .named("ain_rhapsody"), anchor: .source))
        case .tr_gef_nocturn:
            hook.effects.append(EffectSpawn(target: .named("gef_nocturn"), anchor: .source))
        case .tr_jawaii_serenade:
            hook.effects.append(EffectSpawn(target: .named("jawaii_serenade"), anchor: .source))
        case .tr_kvasir_sonata:
            hook.effects.append(EffectSpawn(target: .named("kvasirsonata"), anchor: .source))
        case .tr_metalic_fury:
            hook.effects.append(EffectSpawn(target: .named("metalic_fury"), anchor: .target))
        case .tr_mystic_symphony:
            hook.effects.append(EffectSpawn(target: .named("mysticsymphony"), anchor: .source))
        case .tr_pron_march:
            hook.effects.append(EffectSpawn(target: .named("pronmarch"), anchor: .source))
        case .tr_rhythmical_wave:
            hook.effects.append(EffectSpawn(target: .named("rhythmical_wave_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("rhythmical_wave"), anchor: .target))
        case .tr_rhythmshooting:
            hook.effects.append(EffectSpawn(target: .named("rhythmshooting_shot"), anchor: .source, angleMode: .screenAngle(offset: 180.0)))
        case .tr_roki_capriccio:
            hook.effects.append(EffectSpawn(target: .named("roki_capriccio"), anchor: .source))
        case .tr_roseblossom:
            hook.effects.append(EffectSpawn(target: .named("roseblossom_shot"), anchor: .source, angleMode: .screenAngle(offset: 180.0)))
        case .wh_calamitygale:
            hook.effects.append(EffectSpawn(target: .named("calumitygale"), anchor: .source))
        case .wh_galestorm:
            hook.effects.append(EffectSpawn(target: .id(.ef_gale_storm), anchor: .target))
        case .wh_wild_walk:
            hook.effects.append(EffectSpawn(target: .named("wild_walk"), anchor: .source))
        default:
            break
        }
        return hook
    }

    static func groundEffectHook(for skillID: SkillID, level: Int, usesMinimalEffects: Bool = false) -> SkillActionHook {
        var hook = SkillActionHook()
        switch skillID {
        case .hn_meteor_storm_buster:
            hook.effects.append(EffectSpawn(target: .named("meteor_storm_buster_meteor_bottom"), anchor: .ground))
            hook.effects.append(EffectSpawn(target: .named("meteor_storm_buster_meteor"), anchor: .ground))
            hook.effects.append(EffectSpawn(target: .named("meteor_storm_buster_bottom"), anchor: .ground))
            hook.effects.append(EffectSpawn(target: .named("meteor_storm_buster"), anchor: .ground))
        case .nw_basic_grenade:
            hook.effects.append(EffectSpawn(target: .named("basic_grenade"), anchor: .ground))
            hook.effects.append(EffectSpawn(target: .named("basic_grenade_bottom"), anchor: .ground))
        case .nw_hasty_fire_in_the_hole:
            for index in 0..<3 {
                let delay = TimeInterval(index * 288) / 1000.0
                hook.effects.append(EffectSpawn(target: .named("hasty_fire_in_the_hole_\(index)"), anchor: .ground, delay: delay))
                hook.effects.append(EffectSpawn(target: .named("hasty_fire_in_the_hole_bottom_\(index)"), anchor: .ground, delay: delay))
            }
        case .nw_midnight_fallen:
            for (index, angle) in stride(from: 45, to: 405, by: 120).enumerated() {
                let rad = Float(angle) * .pi / 180.0
                let offsetX = cosf(rad) * 2.0
                let offsetZ = -sinf(rad) * 2.0
                hook.effects.append(EffectSpawn(
                    target: .named("midnight_fallen_bottom"),
                    anchor: .groundOffset([offsetX, 0, offsetZ]),
                    delay: TimeInterval(index * 96) / 1000.0
                ))
            }
        case .nw_wild_fire:
            hook.effects.append(EffectSpawn(target: .named("wild_fire"), anchor: .ground))
            hook.effects.append(EffectSpawn(target: .named("wild_fire_bottom"), anchor: .ground))
        case .ss_fuumakouchiku:
            hook.effects.append(EffectSpawn(target: .named("new_fuumakouchiku"), anchor: .ground))
        case .ss_kagegari:
            hook.effects.append(EffectSpawn(target: .named("kagegari"), anchor: .ground))
        case .ss_kunaiwaikyoku:
            hook.effects.append(EffectSpawn(target: .named("kunaiwaikyoku"), anchor: .source, angleMode: .screenAngle(offset: 0)))
        case .ss_reiketsuhou:
            hook.effects.append(EffectSpawn(target: .named("reiketsuhou_bottom"), anchor: .ground))
            let counts = [5, 5, 5, 5, 5, 6, 6, 6, 7, 7]
            let count = counts[max(1, min(level, 10)) - 1]
            let span = count * 50
            for index in 0..<count {
                let ox = (Float(Int.random(in: 0...span)) - Float(span) * 0.5) * 0.1 * EffectSpace.effectToWorldScale
                let oz = -(Float(Int.random(in: 0...span)) - Float(span) * 0.5) * 0.1 * EffectSpace.effectToWorldScale
                hook.effects.append(EffectSpawn(
                    target: .named("reiketsuhou"),
                    anchor: .groundOffset([ox, 0, oz]),
                    delay: TimeInterval(index * 80) / 1000.0
                ))
            }
        case .ss_tokedasu:
            hook.effects.append(EffectSpawn(target: .named("tokedasu_shadow"), anchor: .source))
        case .soa_talisman_of_black_tortoise:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_black_tortoise_bottom"), anchor: .ground))
            hook.effects.append(EffectSpawn(target: .named("talisman_of_black_tortoise"), anchor: .ground))
        default:
            break
        }
        return hook
    }

    static func hitHook(for skillID: SkillID, attackDelay: TimeInterval = 0, usesMinimalEffects: Bool = false) -> SkillActionHook {
        var hook = SkillActionHook()
        switch skillID {
        case .abc_chasing_shot:
            hook.effects.append(EffectSpawn(target: .named("chasing_shot_hitsub"), anchor: .target))
        case .dk_dragonic_breath:
            for index in 0..<4 {
                let jitterX = Float((index % 2) * 10 - Int.random(in: 0..<10)) * EffectSpace.effectToWorldScale
                let jitterY = Float(((index % 4) / 2) * 10 - Int.random(in: 0..<10)) * EffectSpace.effectToWorldScale
                hook.effects.append(EffectSpawn(
                    target: .named("dragonic_breath_hit"),
                    anchor: .targetOffset([jitterX, -jitterY, 0])
                ))
            }
        case .dk_servantweapon_atk:
            hook.effects.append(EffectSpawn(target: .named("servantweapon_down"), anchor: .target))
        case .dk_servant_w_demol:
            let collectDelay = attackDelay > 0 ? attackDelay + 0.1 : 0.2
            hook.effects.append(EffectSpawn(
                target: .named("servant_demolition_collect"),
                anchor: .source,
                delay: collectDelay
            ))
            let side = Bool.random() ? "servant_demolition_leftdown" : "servant_demolition_rightdown"
            hook.effects.append(EffectSpawn(target: .named(side), anchor: .target))
        case .dk_servant_w_phantom:
            hook.effects.append(EffectSpawn(target: .named("servant_phantom_down"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("servantweapon_hit_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("servantweapon_hit"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("servant_phantom_sub_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("servant_phantom_sub"), anchor: .target))
        case .hn_napalm_vulcan_strike:
            hook.effects.append(EffectSpawn(target: .named("napalm_vulcan_strike"), anchor: .target))
        case .ig_judgement_cross:
            hook.effects.append(EffectSpawn(target: .named("new_judgement_cross_bottom"), anchor: .targetWorld))
            hook.effects.append(EffectSpawn(target: .named("new_judgement_cross"), anchor: .targetWorld))
        case .mt_energy_cannonade:
            hook.effects.append(EffectSpawn(target: .named("energy_cannonade_hit_big"), anchor: .target))
        case .mt_triple_laser:
            hook.effects.append(EffectSpawn(target: .named("triple_laser"), anchor: .target))
        case .ss_ankokuryuuakumu:
            hook.effects.append(EffectSpawn(target: .named("ankokuryuuakumu_01"), anchor: .target))
        case .ss_fuumakouchiku_blasting:
            hook.effects.append(EffectSpawn(target: .named("fuumakouchiku_blasting"), anchor: .targetWorld))
        case .ss_kageakumu:
            hook.effects.append(EffectSpawn(target: .named("kageakumu"), anchor: .target))
        case .soa_talisman_of_soul_stealing:
            hook.effects.append(EffectSpawn(target: .named("talisman_of_soul_stealing"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("talisman_of_magician"), anchor: .target))
        case .sh_hogogong_strike:
            hook.effects.append(EffectSpawn(target: .named("hogogong_strike"), anchor: .target))
        case .tr_rhythmshooting:
            hook.effects.append(EffectSpawn(target: .named("rhythmshooting_hit"), anchor: .target))
        case .wh_crescive_bolt:
            hook.effects.append(EffectSpawn(target: .named("crescivebolt"), anchor: .source, angleMode: .screenAngle(offset: 180.0)))
        default:
            break
        }
        return hook
    }

    static func damageHook(for skillID: SkillID, hitIndex: Int, usesMinimalEffects: Bool = false) -> SkillActionHook {
        var hook = SkillActionHook()
        switch skillID {
        case .cd_divinus_flos:
            hook.effects.append(EffectSpawn(target: .named("divinus_flos_hit"), anchor: .target))
        case .shc_cross_slash:
            hook.effects.append(EffectSpawn(target: .named("cross_slash_hit"), anchor: .target))
        case .shc_dancing_knife:
            hook.effects.append(EffectSpawn(target: .named("dancing_knife_hit"), anchor: .target))
        case .shc_impact_crater:
            hook.effects.append(EffectSpawn(target: .named("impact_crater_hit"), anchor: .target))
        case .shc_shadow_stab:
            let variant = Int.random(in: 1...2)
            hook.effects.append(EffectSpawn(target: .named("shadow_stab_hit\(variant)"), anchor: .target))
        case .abc_abyss_flame:
            hook.effects.append(EffectSpawn(target: .named("abyss_flame_hit"), anchor: .target))
        case .abc_abyss_flame_atk:
            hook.effects.append(EffectSpawn(target: .named("abyss_flame_hit"), anchor: .target))
        case .abc_chasing_break:
            hook.effects.append(EffectSpawn(target: .named("chasing_break_hit"), anchor: .target))
        case .abc_chasing_shot:
            hook.effects.append(EffectSpawn(target: .named("chasing_shot_hit"), anchor: .target))
        case .abc_hit_and_sliding:
            hook.effects.append(EffectSpawn(target: .named("hit_and_sliding_hit"), anchor: .target))
        case .em_psychic_stream:
            hook.effects.append(EffectSpawn(target: .named("psychic_stream_hit"), anchor: .target))
        case .iq_blazing_flame_blast:
            hook.effects.append(EffectSpawn(target: .named("blazing_flame_blast_hit"), anchor: .target))
        case .bo_dust_explosion:
            hook.effects.append(EffectSpawn(target: .named("dust_explosion_hit_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("dust_explosion_hit"), anchor: .target))
        case .bo_mystery_powder:
            hook.effects.append(EffectSpawn(target: .named("mistery_powder_hit"), anchor: .target))
        case .dk_dragonic_pierce:
            hook.effects.append(EffectSpawn(target: .named("dragonic_pierce_hit_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("dragonic_pierce_hit"), anchor: .target))
        case .dk_hackandslasher:
            hook.effects.append(EffectSpawn(target: .named("hackandslash_hit"), anchor: .target))
        case .dk_hackandslasher_atk:
            hook.effects.append(EffectSpawn(target: .named("hackandslash_hit"), anchor: .target))
        case .dk_madness_crusher:
            hook.effects.append(EffectSpawn(target: .named("madness_crusher_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("madness_crusher"), anchor: .target))
        case .dk_servantweapon_atk:
            hook.effects.append(EffectSpawn(target: .named("servantweapon_hit_bottom"), anchor: .target))
            hook.effects.append(EffectSpawn(target: .named("servantweapon_hit"), anchor: .target))
        case .dk_servant_w_demol:
            hook.effects.append(EffectSpawn(target: .named("servant_demolition_hit"), anchor: .target))
        case .npc_aimed_shower:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_pramen_reuse), anchor: .target))
        case .npc_frost_field:
            hook.effects.append(EffectSpawn(target: .id(.ef_new_rampageblaster), anchor: .target))
        case .npc_lightning_judgement:
            hook.effects.append(EffectSpawn(target: .id(.ef_npc_lightning_judgement_hit), anchor: .target))
        case .hn_doublebowlingbash:
            hook.effects.append(EffectSpawn(target: .id(.ef_bowlingbash), anchor: .target))
        case .ig_imperial_cross:
            hook.effects.append(EffectSpawn(target: .named("imperial_cross_hit"), anchor: .target))
        case .ig_imperial_pressure:
            hook.effects.append(EffectSpawn(target: .named("imperial_pressure_hit"), anchor: .target))
        case .ig_judgement_cross:
            hook.effects.append(EffectSpawn(target: .named("new_judgement_cross_hit"), anchor: .target))
        case .ig_overslash:
            hook.effects.append(EffectSpawn(target: .named("new_overslash_hit"), anchor: .target))
        case .ig_radiant_spear:
            hook.effects.append(EffectSpawn(target: .named("radiant_spear_hit"), anchor: .target))
        case .ig_shield_shooting:
            hook.effects.append(EffectSpawn(target: .named("shield_shooting_hit"), anchor: .target))
        case .mt_energy_cannonade:
            hook.effects.append(EffectSpawn(target: .named("energy_cannonade_hit"), anchor: .target))
        case .mt_powerful_swing:
            hook.effects.append(EffectSpawn(target: .named("powerful_swing_hit"), anchor: .target))
        case .mt_rush_strike:
            hook.effects.append(EffectSpawn(target: .named("rush_strike_hit"), anchor: .target))
        case .nw_midnight_fallen:
            hook.effects.append(EffectSpawn(target: .named("midnight_fallen_hit"), anchor: .target))
        case .nw_only_one_bullet:
            hook.effects.append(EffectSpawn(target: .named("only_one_bullet_hit"), anchor: .target, angleMode: .screenAngle(offset: 0)))
        case .nw_wild_shot:
            hook.effects.append(EffectSpawn(target: .named("wild_shot_hit"), anchor: .target, scale: 0.8))
        case .ss_kinryuuhou:
            hook.effects.append(EffectSpawn(target: .named("kinryuuhou_hit"), anchor: .target))
        case .ss_raidenpou:
            hook.effects.append(EffectSpawn(target: .named("new_raidenpou_hit"), anchor: .target))
        case .ske_sky_moon:
            hook.effects.append(EffectSpawn(target: .named("sky_moon_hit"), anchor: .target))
        case .ske_sky_sun:
            hook.effects.append(EffectSpawn(target: .named("sky_sun_hit"), anchor: .target))
        case .ske_star_light_kick:
            hook.effects.append(EffectSpawn(target: .named("star_light_kick_hit"), anchor: .target))
        case .sh_chul_ho_battering:
            hook.effects.append(EffectSpawn(target: .named("chul_ho_battering_hit"), anchor: .target))
        case .sh_hyun_rok_spirit_power:
            hook.effects.append(EffectSpawn(target: .named("hyun_rok_spirit_power_hit"), anchor: .target))
        case .tr_rhythmical_wave:
            hook.effects.append(EffectSpawn(target: .named("rhythmical_wave_hit"), anchor: .target))
        case .tr_roseblossom:
            hook.effects.append(EffectSpawn(target: .named("roseblossom_hit"), anchor: .target))
        case .tr_roseblossom_atk:
            hook.effects.append(EffectSpawn(target: .named("roseblossom_rose"), anchor: .target))
        case .wh_crescive_bolt:
            hook.effects.append(EffectSpawn(target: .named("crescivebolt_hit"), anchor: .target))
        case .wh_galestorm:
            hook.effects.append(EffectSpawn(target: .named("galestorm_hit"), anchor: .target))
        case .wh_wild_walk:
            hook.effects.append(EffectSpawn(target: .named("wild_walk_hit"), anchor: .target, angleMode: .screenAngle(offset: 0)))
        default:
            break
        }
        return hook
    }
}
