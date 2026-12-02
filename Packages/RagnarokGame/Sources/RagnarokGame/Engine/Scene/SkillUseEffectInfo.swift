//
//  SkillUseEffectInfo.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokEffects

struct SkillUseEffectInfo: Sendable, Equatable {
    enum CasterMotion: Sendable, Equatable {
        case defaultPerform
        case attack
        case none
    }

    enum EffectAnchor: Sendable, Equatable {
        case target
        case source
        case sourceToTarget
        case targetToSource
    }

    enum RecoveryNumberKind: Sendable, Equatable {
        case hp
        case sp
    }

    struct EffectSpawn: Sendable, Equatable {
        var effectID: EffectID
        var anchor: EffectAnchor = .target
        var usesSkillLevel: Bool = false
        var delay: TimeInterval = 0
        var requiresPlayerTarget: Bool = false
    }

    struct SoundCue: Sendable, Equatable {
        enum Anchor: Sendable, Equatable {
            case target
            case source
            case global
        }

        var name: String
        var anchor: Anchor = .global
    }

    var casterMotion: CasterMotion = .defaultPerform
    var usesLuaFallback: Bool = false
    var shakesCamera: Bool = false
    var recoveryNumber: RecoveryNumberKind? = nil
    var preResultEffects: [EffectSpawn] = []
    var effects: [EffectSpawn] = []
    var sounds: [SoundCue] = []
}

extension SkillUseEffectInfo {
    static func info(
        for skillID: SkillID,
        level: Int,
        result: Bool,
        usesMinimalEffects: Bool = false
    ) -> SkillUseEffectInfo {
        let casterMotion: CasterMotion = switch skillID {
        case .cr_autoguard, .ml_autoguard:
            .attack
        case .mo_tripleattack,
             .mo_chaincombo,
             .mo_combofinish,
             .ch_tigerfist,
             .sr_skynetblow,
             .sr_earthshaker,
             .sr_fallenempire,
             .sj_newmoonkick,
             .abc_chain_reaction_shot,
             .abc_frenzy_shot,
             .wh_hawk_m:
            .none
        default:
            .defaultPerform
        }

        var preResultEffects: [EffectSpawn] = []
        switch skillID {
        case .npc_randombreak:
            preResultEffects.append(EffectSpawn(effectID: .ef_rg_coin_blue_2, anchor: .target))
        case .npc_strip_shadow:
            preResultEffects.append(EffectSpawn(effectID: .ef_rg_coin_blue, anchor: .target))
        default:
            break
        }

        guard result else {
            return SkillUseEffectInfo(
                casterMotion: casterMotion,
                preResultEffects: preResultEffects
            )
        }

        let effectLevel: Int = if level < 1 {
            1
        } else if level > 10 {
            skillID == .mg_srecovery ? level : 10
        } else {
            level
        }

        var info = SkillUseEffectInfo(
            casterMotion: casterMotion,
            preResultEffects: preResultEffects
        )

        switch skillID {
        case .al_heal, .we_male, .npc_cheal, .ab_cheal, .ab_highnessheal, .hlif_heal:
            let healEffectID: EffectID = if level >= 4000 {
                .ef_heal4
            } else if level >= 2000 {
                .ef_heal2
            } else if level >= 200 {
                .ef_heal
            } else {
                .ef_exit
            }
            info.effects = [EffectSpawn(effectID: healEffectID, anchor: .target)]
            info.recoveryNumber = .hp
        case .mg_srecovery:
            info.recoveryNumber = .sp
        case .we_female:
            info.effects = [EffectSpawn(effectID: .ef_absorbspirits, anchor: .target)]
            info.recoveryNumber = .sp
        case .all_resurrection:
            info.effects = [
                EffectSpawn(effectID: .ef_resurrection, anchor: .target),
                EffectSpawn(effectID: .ef_revive, anchor: .target, requiresPlayerTarget: true),
            ]
        case .tk_sevenwind:
            info.sounds = [SoundCue(name: K2L("effect\\T_바람방출.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_stormkick3, anchor: .source),
                EffectSpawn(effectID: EffectID(rawValue: effectLevel + 0x1D2), anchor: .source),
            ]
        case .am_potionpitcher:
            info.effects = [EffectSpawn(effectID: .ef_throwitem2, anchor: .sourceToTarget, usesSkillLevel: true)]
        case .am_berserkpitcher:
            info.effects = [
                EffectSpawn(effectID: .ef_throwitem5, anchor: .sourceToTarget),
                EffectSpawn(effectID: .ef_potion_berserk, anchor: .target),
            ]
        case .gn_spore_explosion:
            info.effects = [EffectSpawn(effectID: .ef_throwitem11, anchor: .sourceToTarget)]
        case .gc_counterslash:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\mon_맹룡과강.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_new_counter_slash, anchor: .source)]
            if !usesMinimalEffects {
                info.effects.append(EffectSpawn(effectID: .ef_new_counter_slash_bottom, anchor: .source))
            }
        case .gc_rollingcutter:
            info.effects = [
                EffectSpawn(effectID: usesMinimalEffects ? .ef_mineffect_rollingcutter_cast : .ef_new_rollingcutter, anchor: .source),
            ]
        case .gn_cart_tornado:
            info.effects = [EffectSpawn(effectID: .ef_new_cart_tornado, anchor: .source)]
            if usesMinimalEffects {
                info.effects.append(EffectSpawn(effectID: .ef_mineffect_cart_tornado, anchor: .source))
                info.effects.append(EffectSpawn(effectID: .ef_mineffect_cart_tornado_bottom, anchor: .source))
            } else {
                info.effects.append(EffectSpawn(effectID: .ef_new_cart_tornado, anchor: .source))
                info.effects.append(EffectSpawn(effectID: .ef_new_cart_tornado_bottom, anchor: .source))
            }
        case .wl_tetravortex_fire:
            info.sounds = [
                SoundCue(name: "effect\\wizard_meteo.wav", anchor: .target),
                SoundCue(name: "effect\\hunter_blastmine.wav", anchor: .target),
                SoundCue(name: "effect\\wl_tetravortex.wav", anchor: .target),
            ]
            info.effects = usesMinimalEffects ? [
                EffectSpawn(effectID: .ef_mineffect_tetra_fire_bottom, anchor: .target),
                EffectSpawn(effectID: .ef_mineffect_tetra_fire, anchor: .target),
            ] : [
                EffectSpawn(effectID: .ef_tetra_vortex_fire_ground, anchor: .target),
                EffectSpawn(effectID: .ef_tetra_vortex_fire_exp, anchor: .target),
            ]
            info.effects.append(EffectSpawn(effectID: .ef_tetra_vortex_fire_sub, anchor: .target))
        case .wl_tetravortex_water:
            info.sounds = [
                SoundCue(name: "effect\\wizard_meteo.wav", anchor: .target),
                SoundCue(name: "effect\\hunter_blastmine.wav", anchor: .target),
                SoundCue(name: "effect\\wl_tetravortex.wav", anchor: .target),
            ]
            info.effects = usesMinimalEffects ? [
                EffectSpawn(effectID: .ef_mineffect_tetra_water_bottom, anchor: .target),
                EffectSpawn(effectID: .ef_mineffect_tetra_water, anchor: .target),
            ] : [
                EffectSpawn(effectID: .ef_tetra_vortex_water_ground, anchor: .target),
                EffectSpawn(effectID: .ef_tetra_vortex_water_exp, anchor: .target),
            ]
            info.effects.append(EffectSpawn(effectID: .ef_tetra_vortex_water_sub, anchor: .target))
        case .wl_tetravortex_wind:
            info.sounds = [
                SoundCue(name: "effect\\wizard_meteo.wav", anchor: .target),
                SoundCue(name: "effect\\hunter_blastmine.wav", anchor: .target),
                SoundCue(name: "effect\\wl_tetravortex.wav", anchor: .target),
            ]
            info.effects = usesMinimalEffects ? [
                EffectSpawn(effectID: .ef_mineffect_tetra_wind_bottom, anchor: .target),
                EffectSpawn(effectID: .ef_mineffect_tetra_wind, anchor: .target),
            ] : [
                EffectSpawn(effectID: .ef_tetra_vortex_wind_ground, anchor: .target),
                EffectSpawn(effectID: .ef_tetra_vortex_wind_exp, anchor: .target),
            ]
            info.effects.append(EffectSpawn(effectID: .ef_tetra_vortex_wind_sub, anchor: .target))
        case .wl_tetravortex_ground:
            info.sounds = [
                SoundCue(name: "effect\\wizard_meteo.wav", anchor: .target),
                SoundCue(name: "effect\\hunter_blastmine.wav", anchor: .target),
                SoundCue(name: "effect\\wl_tetravortex.wav", anchor: .target),
            ]
            info.effects = usesMinimalEffects ? [
                EffectSpawn(effectID: .ef_mineffect_tetra_earth_bottom, anchor: .target),
                EffectSpawn(effectID: .ef_mineffect_tetra_earth, anchor: .target),
            ] : [
                EffectSpawn(effectID: .ef_tetra_vortex_earth_ground, anchor: .target),
                EffectSpawn(effectID: .ef_tetra_vortex_earth_exp, anchor: .target),
            ]
            info.effects.append(EffectSpawn(effectID: .ef_tetra_vortex_earth_sub, anchor: .target))
        case .ab_secrament:
            info.sounds = [SoundCue(name: "effect\\priest_suffragium.wav", anchor: .target)]
            info.effects = [
                EffectSpawn(effectID: usesMinimalEffects ? .ef_mineffect_secrament : .ef_new_secrament, anchor: .target, usesSkillLevel: true),
            ]
        case .cd_competentia:
            info.effects = [EffectSpawn(effectID: .ef_competentia, anchor: .target)]
            if !usesMinimalEffects {
                info.effects.append(EffectSpawn(effectID: .ef_competentia_bottom, anchor: .target))
            }
        case .cd_reparatio:
            if !usesMinimalEffects {
                info.effects.append(EffectSpawn(effectID: .ef_new_reparatio_cast, anchor: .source))
            }
            info.effects.append(EffectSpawn(effectID: .ef_new_reparatio_cast_bottom, anchor: .source))
            info.effects.append(EffectSpawn(effectID: .ef_new_reparatio, anchor: .source, delay: 0.5))
            info.effects.append(EffectSpawn(effectID: .ef_new_reparatio_bottom, anchor: .source, delay: 0.5))
            info.effects.append(EffectSpawn(effectID: .ef_new_reparatio_target, anchor: .target, delay: 0.8))
            info.sounds = [
                SoundCue(name: "effect\\CD_REPARATIO1.wav", anchor: .source),
                SoundCue(name: "effect\\CD_REPARATIO2.wav", anchor: .target),
            ]
        case .sp_soulgolem:
            info.effects = [
                EffectSpawn(effectID: .ef_soullink, anchor: .target),
                EffectSpawn(effectID: .ef_asurabody, anchor: .target),
                EffectSpawn(effectID: .ef_soul_golem, anchor: .target),
            ]
        case .sp_soulshadow:
            info.effects = [
                EffectSpawn(effectID: .ef_soullink, anchor: .target),
                EffectSpawn(effectID: .ef_asurabody, anchor: .target),
                EffectSpawn(effectID: .ef_soul_shadow, anchor: .target),
            ]
        case .sp_soulfalcon:
            info.effects = [
                EffectSpawn(effectID: .ef_soullink, anchor: .target),
                EffectSpawn(effectID: .ef_asurabody, anchor: .target),
                EffectSpawn(effectID: .ef_soul_falcon, anchor: .target),
            ]
        case .sp_soulfairy:
            info.effects = [
                EffectSpawn(effectID: .ef_soullink, anchor: .target),
                EffectSpawn(effectID: .ef_asurabody, anchor: .target),
                EffectSpawn(effectID: .ef_soul_fairy, anchor: .target),
            ]
        case .pf_soulchange:
            info.effects = [
                EffectSpawn(effectID: .ef_linelink2, anchor: .sourceToTarget),
                EffectSpawn(effectID: .ef_linklight, anchor: .source),
                EffectSpawn(effectID: .ef_linklight, anchor: .target),
                EffectSpawn(effectID: .ef_soulchange, anchor: .source),
                EffectSpawn(effectID: .ef_soulchange, anchor: .target),
            ]
        case .cg_marionette:
            info.effects = [
                EffectSpawn(effectID: .ef_linelink3, anchor: .sourceToTarget),
                EffectSpawn(effectID: .ef_pinkbody, anchor: .source),
                EffectSpawn(effectID: .ef_pinkbody, anchor: .target),
            ]
        case .hw_souldrain:
            info.effects = [
                EffectSpawn(effectID: .ef_energydrain2, anchor: .sourceToTarget),
                EffectSpawn(effectID: .ef_transbluebody, anchor: .target),
            ]
        case .npc_widesuck:
            info.effects = [EffectSpawn(effectID: .ef_blooddrain2, anchor: .targetToSource)]
        case .ba_pangvoice:
            info.sounds = [SoundCue(name: "amon_ra_die01.wav")]
            info.effects = [EffectSpawn(effectID: .ef_fvoice, anchor: .sourceToTarget)]
        case .dc_winkcharm:
            info.sounds = [SoundCue(name: "effect\\vallentine.wav")]
            info.effects = [EffectSpawn(effectID: .ef_wink, anchor: .sourceToTarget)]
        case .rk_windcutter:
            info.effects = [EffectSpawn(effectID: .ef_new_windcutter, anchor: .source)]
        case .lg_earthdrive:
            info.effects = [
                EffectSpawn(effectID: .ef_new_earthdrive, anchor: .source),
                EffectSpawn(effectID: .ef_new_earthdrive_bottom, anchor: .source),
            ]
        case .mt_axe_stomp:
            info.effects = [
                EffectSpawn(effectID: .ef_new_axe_stomp_bottom, anchor: .source),
                EffectSpawn(effectID: .ef_new_axe_stomp, anchor: .source),
                EffectSpawn(effectID: .ef_new_axe_stomp_12, anchor: .source),
            ]
        case .mg_safetywall, .mg_frostdiver, .mg_firewall, .al_ruwach, .mo_bodyrelocation,
             .de_instant, .wl_summonfb, .wl_summonbl, .wl_summonwb, .wl_summonstone, .sc_feintbomb:
            break
        case .pr_gloria:
            info.effects = [EffectSpawn(effectID: .ef_gloria, anchor: .source)]
        case .pr_slowpoison:
            info.effects = [EffectSpawn(effectID: .ef_slowpoison)]
        case .bs_weaponperfect:
            info.effects = [EffectSpawn(effectID: .ef_perfection)]
        case .bs_maximize:
            info.effects = [EffectSpawn(effectID: .ef_maxpower, anchor: .source)]
        case .as_enchantpoison, .as_splasher:
            info.effects = [EffectSpawn(effectID: .ef_enchantpoison)]
        case .as_poisonreact:
            info.effects = [EffectSpawn(effectID: .ef_poisonreact)]
        case .kn_twohandquicken, .kn_onehand:
            info.effects = [EffectSpawn(effectID: .ef_twohandquicken, anchor: .source)]
        case .kn_autocounter:
            break
        case .pr_impositio:
            info.effects = [EffectSpawn(effectID: .ef_impositio)]
        case .pr_suffragium:
            info.effects = [EffectSpawn(effectID: .ef_suffragium)]
        case .pr_aspersio:
            info.effects = [EffectSpawn(effectID: .ef_aspersio)]
        case .al_cure:
            info.effects = [EffectSpawn(effectID: .ef_cure)]
        case .pr_strecovery:
            info.effects = [EffectSpawn(effectID: .ef_recovery)]
        case .pr_lexaeterna, .npc_lex_aeterna, .ab_vituperatum:
            info.effects = [EffectSpawn(effectID: .ef_lexaeterna)]
        case .wz_sightrasher:
            info.effects = [EffectSpawn(effectID: .ef_sightrasher, anchor: .source)]
        case .wz_frostnova:
            info.effects = [EffectSpawn(effectID: .ef_frostdiver2)]
        case .ht_springtrap:
            break
        case .ht_removetrap:
            break
        case .tf_detoxify:
            info.effects = [EffectSpawn(effectID: .ef_detoxication)]
        case .tf_steal:
            info.effects = [EffectSpawn(effectID: .ef_steal)]
        case .mg_stonecurse:
            info.sounds = [SoundCue(name: "_stonecurse.wav", anchor: .target)]
            info.effects = [EffectSpawn(effectID: .ef_stonecurse)]
        case .al_decagi:
            info.effects = [EffectSpawn(effectID: .ef_decagility)]
        case .al_holywater:
            info.effects = [EffectSpawn(effectID: .ef_aqua, anchor: .source)]
        case .al_crucis:
            info.effects = [EffectSpawn(effectID: .ef_signum, anchor: .source)]
        case .al_angelus:
            info.effects = [EffectSpawn(effectID: .ef_angelus, anchor: .source)]
        case .sm_endure:
            info.effects = [EffectSpawn(effectID: .ef_endure, anchor: .source)]
        case .sm_provoke:
            info.effects = [EffectSpawn(effectID: .ef_provoke)]
        case .ac_concentration:
            info.effects = [EffectSpawn(effectID: .ef_concentration, anchor: .source)]
        case .mg_energycoat:
            info.effects = [EffectSpawn(effectID: .ef_energycoat, anchor: .source)]
        case .npc_changewater:
            info.effects = [EffectSpawn(effectID: .ef_changecold, anchor: .source)]
        case .npc_changeground:
            info.effects = [EffectSpawn(effectID: .ef_changeearth, anchor: .source)]
        case .npc_changefire:
            info.effects = [EffectSpawn(effectID: .ef_changefire, anchor: .source)]
        case .npc_changewind:
            info.effects = [EffectSpawn(effectID: .ef_changewind, anchor: .source)]
        case .npc_changepoison:
            info.effects = [EffectSpawn(effectID: .ef_changepoison, anchor: .source)]
        case .npc_changeholy:
            info.effects = [EffectSpawn(effectID: .ef_chaingeholy, anchor: .source)]
        case .npc_changedarkness:
            info.effects = [EffectSpawn(effectID: .ef_changedark, anchor: .source)]
        case .npc_changetelekinesis:
            info.effects = [EffectSpawn(effectID: .ef_changeflame, anchor: .source)]
        case .npc_suicide:
            info.effects = [EffectSpawn(effectID: .ef_suicide, anchor: .source)]
        case .npc_summonslave:
            info.effects = [EffectSpawn(effectID: .ef_summonslave, anchor: .source)]
        case .npc_keeping:
            info.effects = [EffectSpawn(effectID: .ef_keeping, anchor: .source)]
        case .npc_defender:
            info.effects = [EffectSpawn(effectID: .ef_deffender, anchor: .source)]
        case .cr_reflectshield:
            info.effects = [EffectSpawn(effectID: .ef_reflectshield, anchor: .source)]
        case .mc_loud:
            info.effects = [EffectSpawn(effectID: .ef_loud, anchor: .source)]
        case .rg_stealcoin:
            info.effects = [
                EffectSpawn(effectID: .ef_rg_coin),
                EffectSpawn(effectID: .ef_stealcoin),
            ]
        case .rg_raid:
            info.effects = [EffectSpawn(effectID: .ef_teihit3, anchor: .source)]
        case .rg_stripshield:
            info.effects = [EffectSpawn(effectID: .ef_stripshield)]
        case .rg_striparmor:
            info.effects = [EffectSpawn(effectID: .ef_striparmor)]
        case .rg_striphelm:
            info.effects = [EffectSpawn(effectID: .ef_striphelm)]
        case .am_cp_weapon, .am_cp_shield, .am_cp_armor, .am_cp_helm:
            info.effects = [EffectSpawn(effectID: .ef_chemicalprotection)]
        case .cr_devotion:
            info.effects = [EffectSpawn(effectID: .ef_devotion, anchor: .source)]
        case .sa_spellbreaker:
            info.effects = [EffectSpawn(effectID: .ef_spellbreaker)]
        case .sa_dispell, .npc_widedispel:
            info.effects = [EffectSpawn(effectID: .ef_dispell)]
        case .sa_magicrod:
            info.effects = [EffectSpawn(effectID: .ef_magicrod, anchor: .source)]
        case .cr_providence:
            info.effects = [EffectSpawn(effectID: .ef_providence)]
        case .cr_spearquicken:
            info.effects = [EffectSpawn(effectID: .ef_spearquicken, anchor: .source)]
        case .mo_absorbspirits:
            info.effects = [EffectSpawn(effectID: .ef_absorbspirits, anchor: .source)]
        case .mo_bladestop:
            break
        case .mo_explosionspirits:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\\\mon_폭기.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_gumgang, anchor: .source),
                EffectSpawn(effectID: .ef_gumgang2, anchor: .source),
            ]
        case .mo_steelbody:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\\\mon_맹룡과강.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_gumgang2, anchor: .source)]
        case .bs_adrenaline, .bs_adrenaline2:
            info.effects = [EffectSpawn(effectID: .ef_hasteup, anchor: .source)]
        case .bs_overthrust, .ws_overthrustmax:
            info.effects = [EffectSpawn(effectID: .ef_overthrust, anchor: .source)]
        case .npc_stop:
            info.effects = [EffectSpawn(effectID: .ef_npc_stop)]
        case .we_baby:
            info.effects = [EffectSpawn(effectID: .ef_baby)]
        case .lk_aurablade:
            info.sounds = [SoundCue(name: K2L("effect\\\\오라 블레이드.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_aurablade, anchor: .source),
                EffectSpawn(effectID: .ef_aurablade2, anchor: .source),
            ]
        case .lk_concentration:
            info.effects = [EffectSpawn(effectID: .ef_lkconcentration, anchor: .source)]
        case .st_fullstrip:
            info.effects = [EffectSpawn(effectID: .ef_rg_coin2)]
        case .st_preserve:
            info.effects = [EffectSpawn(effectID: .ef_guard2, anchor: .source)]
        case .npc_powerup:
            info.sounds = [SoundCue(name: K2L("effect\\\\mon_폭기.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_gumgangnpc, anchor: .source)]
        case .rg_stripweapon, .npc_weaponbraker:
            info.effects = [EffectSpawn(effectID: .ef_stripweapon)]
        case .dc_scream:
            info.effects = [EffectSpawn(effectID: .ef_talk_scream, anchor: .source)]
        case .ba_frostjoker:
            info.effects = [EffectSpawn(effectID: .ef_talk_frostjoke, anchor: .source)]
        case .ba_assassincross:
            info.sounds = [SoundCue(name: K2L("effect\\\\석양의 어쌔신.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n3, anchor: .source)]
        case .ba_poembragi:
            info.sounds = [SoundCue(name: K2L("effect\\\\브라기의 시.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n6, anchor: .source)]
        case .ba_appleidun:
            info.sounds = [SoundCue(name: K2L("effect\\\\이둔의 사과.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n4, anchor: .source)]
        case .dc_humming:
            info.sounds = [SoundCue(name: K2L("effect\\\\흥얼거림.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n7, anchor: .source)]
        case .dc_dontforgetme:
            info.sounds = [SoundCue(name: K2L("effect\\\\나를잊지말아요.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n7, anchor: .source)]
        case .dc_serviceforyou:
            info.sounds = [SoundCue(name: K2L("effect\\\\당신을 위한 서비스.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n3, anchor: .source)]
        case .bd_lullaby:
            info.sounds = [SoundCue(name: K2L("effect\\\\자장가.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n8, anchor: .source)]
        case .cg_hermode:
            info.sounds = [SoundCue(name: K2L("effect\\\\헤르모드의 지팡이.wav"))]
        case .cg_tarotcard:
            info.sounds = [SoundCue(name: "effect\\\\priest_slowpoison.wav")]
            info.effects = [EffectSpawn(effectID: .ef_chemicalbody)]
        case .bd_richmankim:
            info.sounds = [SoundCue(name: K2L("effect\\\\김서방돈.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n5, anchor: .source)]
        case .bd_eternalchaos:
            info.sounds = [SoundCue(name: K2L("effect\\\\영원의 혼돈.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n7, anchor: .source)]
        case .bd_drumbattlefield:
            info.sounds = [SoundCue(name: K2L("effect\\\\전장의.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n5, anchor: .source)]
        case .bd_ringnibelungen:
            info.sounds = [SoundCue(name: K2L("effect\\\\니벨룽겐의 반지.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n5, anchor: .source)]
        case .bd_rokisweil:
            info.sounds = [SoundCue(name: K2L("effect\\\\로키.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n8, anchor: .source)]
        case .bd_intoabyss:
            info.sounds = [SoundCue(name: K2L("effect\\\\심연속으로.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n5, anchor: .source)]
        case .bd_siegfried:
            info.sounds = [SoundCue(name: K2L("effect\\\\불사신.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n5, anchor: .source)]
        case .ba_whistle:
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n7, anchor: .source)]
        case .dc_fortunekiss:
            info.sounds = [SoundCue(name: K2L("effect\\\\행운의.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n3, anchor: .source)]
        case .npc_agiup, .gs_increasing:
            info.effects = [EffectSpawn(effectID: .ef_agiup, anchor: .source)]
        case .hw_magicpower:
            info.sounds = [SoundCue(name: K2L("effect\\\\마법력 증폭.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_lightblade)]
        case .pf_hpconversion:
            info.effects = [EffectSpawn(effectID: .ef_energydrain3, anchor: .source)]
        case .pf_soulburn:
            info.effects = [
                EffectSpawn(effectID: .ef_soulburn),
                EffectSpawn(effectID: .ef_magiccrasher),
            ]
        case .asc_edp:
            info.effects = [EffectSpawn(effectID: .ef_edp, anchor: .source)]
        case .sn_sight:
            info.effects = [EffectSpawn(effectID: .ef_truesight, anchor: .source)]
        case .sn_windwalk:
            info.effects = [EffectSpawn(effectID: .ef_portal4, anchor: .source)]
        case .ws_meltdown:
            info.effects = [EffectSpawn(effectID: .ef_meltdown, anchor: .source)]
        case .ws_cartboost:
            info.sounds = [SoundCue(name: "effect\\\\EF_IncAgility.wav")]
            info.effects = [EffectSpawn(effectID: .ef_cartboost, anchor: .source)]
        case .st_chasewalk:
            break
        case .st_rejectsword:
            info.effects = [EffectSpawn(effectID: .ef_rejectsword, anchor: .source)]
        case .cg_moonlit:
            info.sounds = [SoundCue(name: K2L("effect\\\\달빛.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_spherewind2, anchor: .source)]
        case .pf_mindbreaker:
            info.effects = [EffectSpawn(effectID: .ef_magiccrasher2)]
        case .pf_memorize, .hlif_change:
            info.effects = [EffectSpawn(effectID: .ef_memorize, anchor: .source)]
        case .asc_meteorassault:
            info.effects = [EffectSpawn(effectID: .ef_soulbreaker2, anchor: .source)]
        case .tk_run:
            info.effects = [
                EffectSpawn(effectID: .ef_stopeffect, anchor: .source),
                EffectSpawn(effectID: .ef_run, anchor: .source),
            ]
        case .tk_stormkick:
            info.effects = [EffectSpawn(effectID: .ef_stormkick, anchor: .source)]
        case .tk_dodge:
            info.sounds = [SoundCue(name: K2L("effect\\\\T_낙법.wav"))]
        case .tk_highjump:
            info.effects = [EffectSpawn(effectID: .ef_landbody, anchor: .source)]
        case .sg_sun_warm, .sg_moon_warm, .sg_star_warm:
            info.effects = [
                EffectSpawn(effectID: .ef_doublegumgang, anchor: .source),
                EffectSpawn(effectID: .ef_redlightbody, anchor: .source),
                EffectSpawn(effectID: .ef_hated2, anchor: .source),
            ]
        case .sg_sun_comfort, .sg_moon_comfort, .sg_star_comfort:
            info.effects = [
                EffectSpawn(effectID: .ef_flowercast, anchor: .source),
                EffectSpawn(effectID: .ef_hated, anchor: .source),
            ]
        case .sg_hate:
            info.sounds = [SoundCue(name: K2L("effect\\\\T_등록.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_hated)]
        case .sg_fusion:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\\\T_변신.wav"))]
        case .sl_kaizel:
            info.sounds = [SoundCue(name: "effect\\\\priest_resurrection.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_hated),
                EffectSpawn(effectID: .ef_kaizel),
            ]
        case .sl_kaahi:
            info.sounds = [SoundCue(name: K2L("effect\\\\T_보조마법.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_hated)]
        case .sl_kaupe:
            info.sounds = [SoundCue(name: K2L("effect\\\\T_치잉.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_bluebody)]
        case .sl_kaite:
            info.sounds = [SoundCue(name: K2L("effect\\\\T_마법반사.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_reflectbody),
                EffectSpawn(effectID: .ef_bluebody),
            ]
        case .sl_swoo:
            info.sounds = [SoundCue(name: K2L("effect\\\\T_슈웃.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_babybody),
                EffectSpawn(effectID: .ef_m07),
            ]
        case .sl_ske:
            info.sounds = [SoundCue(name: K2L("effect\\\\T_공격력.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_asurabody_monster)]
        case .sl_ska:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\\\T_방어형.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_steelbody),
                EffectSpawn(effectID: .ef_su_stoop),
                EffectSpawn(effectID: .ef_gumgang2),
            ]
        case .cr_fullprotection:
            info.effects = [
                EffectSpawn(effectID: .ef_chemicalprotection),
                EffectSpawn(effectID: .ef_chemicalbody),
            ]
        case .pf_doublecasting:
            info.sounds = [SoundCue(name: K2L("effect\\\\마법력 증폭.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_doublecastbody)]
        case .cg_longingfreedom:
            info.sounds = [SoundCue(name: "effect\\\\ac_concentration.wav")]
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n6, anchor: .source)]
        case .tk_mission:
            info.sounds = [SoundCue(name: K2L("effect\\\\T_피링.wav"))]
        case .gs_glittering:
            info.sounds = [SoundCue(name: K2L("effect\\\\플립.wav"))]
        case .gs_madnesscancel:
            info.effects = [EffectSpawn(effectID: .ef_madness_blue, anchor: .source)]
        case .gs_adjustment, .gs_gatlingfever:
            info.effects = [EffectSpawn(effectID: .ef_madness_red, anchor: .source)]
        case .gs_cracker:
            info.sounds = [SoundCue(name: K2L("effect\\\\크래커.wav"))]
        case .gs_disarm:
            info.effects = [EffectSpawn(effectID: .ef_rg_coin3)]
        case .gs_desperado:
            info.effects = [EffectSpawn(effectID: .ef_desperado, anchor: .source)]
        case .nj_tatamigaeshi:
            info.sounds = [SoundCue(name: K2L("effect\\\\다다미뒤집기.wav"))]
        case .nj_bakuenryu:
            info.effects = [EffectSpawn(effectID: .ef_baku)]
        case .nj_hyousyouraku:
            info.effects = [EffectSpawn(effectID: .ef_hyousyouraku, anchor: .source)]
        case .nj_raigekisai:
            info.effects = [EffectSpawn(effectID: .ef_thunderstorm2, anchor: .source)]
        case .mb_m_teleport:
            info.effects = [EffectSpawn(effectID: .ef_entry2)]
        case .nv_firstaid, .rk_vitalityactivation:
            info.effects = [EffectSpawn(effectID: .ef_firstaid, anchor: .source)]
        case .sa_flamelauncher, .sa_elementfire:
            info.effects = [EffectSpawn(effectID: .ef_flamelauncher)]
        case .sa_frostweapon, .sa_elementwater:
            info.effects = [EffectSpawn(effectID: .ef_frostweapon)]
        case .sa_lightningloader, .sa_elementwind:
            info.effects = [EffectSpawn(effectID: .ef_lightningloader)]
        case .sa_seismicweapon, .sa_elementground:
            info.effects = [EffectSpawn(effectID: .ef_seismicweapon)]
        case .ba_dissonance, .dc_uglydance:
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n6, anchor: .source)]
        case .hp_assumptio, .cash_assumptio:
            info.effects = [
                EffectSpawn(effectID: .ef_assumptio),
                EffectSpawn(effectID: .ef_assumptio2),
            ]
        case .sl_alchemist, .sl_monk, .sl_star, .sl_sage, .sl_crusader, .sl_supernovice, .sl_knight, .sl_wizard, .sl_priest, .sl_barddancer, .sl_rogue, .sl_assasin, .sl_blacksmith, .sl_hunter, .sl_soullinker, .sl_high, .sl_deathknight, .sl_collector, .sl_ninja, .sl_gunner:
            info.effects = [
                EffectSpawn(effectID: .ef_soullink),
                EffectSpawn(effectID: .ef_asurabody),
            ]
        case .de_berserkaizer:
            info.effects = [EffectSpawn(effectID: .ef_potion_berserk, anchor: .source)]
        case .all_catcry:
            info.sounds = [SoundCue(name: "effect\\\\2008cat.wav")]
        case .all_partyflee:
            info.effects = [EffectSpawn(effectID: .ef_flowerleaf)]
        case .all_angel_protect:
            info.effects = [EffectSpawn(effectID: .ef_benedictio)]
        case .all_dream_summernight:
            info.sounds = [SoundCue(name: "dream_device_edq.wav")]
        case .all_wewish:
            info.sounds = [SoundCue(name: "effect\\\\wewish.wav")]
            info.effects = [EffectSpawn(effectID: .ef_wewish, anchor: .source)]
        case .npc_maxpain, .npc_maxpain_atk:
            info.effects = [EffectSpawn(effectID: .ef_maxpain, anchor: .source)]
        case .npc_deathsummon:
            info.effects = [EffectSpawn(effectID: .ef_deathsummon, anchor: .source)]
        case .npc_hellburning:
            info.effects = [EffectSpawn(effectID: .ef_firewall, anchor: .source)]
        case .npc_wideweb:
            info.effects = [EffectSpawn(effectID: .ef_npc_wideweb, anchor: .source)]
        case .npc_sr_cursedcircle:
            info.sounds = [SoundCue(name: "effect\\\\SR_CURSEDCIRCLE.wav")]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .npc_mandragora:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\\\G하울링오브만드라고라.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .npc_venomimpress, .gc_venomimpress:
            info.sounds = [SoundCue(name: K2L("effect\\\\수둔.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_purplebody)]
        case .npc_ignitionbreak:
            info.sounds = [SoundCue(name: "effect\\\\wl_jackfrost.wav")]
            info.effects = [EffectSpawn(effectID: .ef_ign_str, anchor: .source)]
        case .npc_hallucinationwalk, .gc_hallucinationwalk:
            info.sounds = [SoundCue(name: "effect\\\\HALLUCINATIONWALK.wav")]
        case .npc_leash, .npc_wideleash:
            info.effects = [
                EffectSpawn(effectID: .ef_heal_purple),
                EffectSpawn(effectID: .ef_heal_purple, anchor: .source),
            ]
        case .npc_relieve_on:
            info.effects = [
                EffectSpawn(effectID: .ef_guard5),
                EffectSpawn(effectID: .ef_20th_firework, anchor: .source),
            ]
        case .cr_shrink:
            info.effects = [EffectSpawn(effectID: .ef_shrink, anchor: .source)]
        case .rg_closeconfine:
            info.effects = [EffectSpawn(effectID: .ef_quakebody4)]
        case .bs_greed:
            info.sounds = [SoundCue(name: "effect\\\\ef_entry.wav")]
        case .rk_enchantblade:
            info.sounds = [SoundCue(name: K2L("effect\\\\닌자_던지기.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_potion_berserk2, anchor: .source)]
        case .gc_antidote:
            info.effects = [
                EffectSpawn(effectID: .ef_detoxication),
                EffectSpawn(effectID: .ef_purplebody),
            ]
        case .gc_poisoningweapon:
            info.effects = [EffectSpawn(effectID: .ef_poisonwav, anchor: .source)]
        case .gc_weaponblocking:
            info.sounds = [SoundCue(name: K2L("effect\\\\t_낙법.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_purplebody, anchor: .source)]
        case .wl_release:
            info.effects = [EffectSpawn(effectID: .ef_fireball2, anchor: .source)]
        case .al_incagi, .cash_incagi, .ab_canto, .mer_incagi:
            info.effects = [EffectSpawn(effectID: .ef_incagility)]
        case .al_blessing, .cash_blessing, .ab_clementia, .mer_blessing:
            info.effects = [EffectSpawn(effectID: .ef_blessing)]
        case .pr_lexdivina, .ab_silentium:
            info.effects = [EffectSpawn(effectID: .ef_lexdivina)]
        case .npc_millenniumshield, .rk_millenniumshield:
            info.sounds = [SoundCue(name: "effect\\\\ef_soulstrike.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_bluecasting, anchor: .source),
                EffectSpawn(effectID: .ef_milshield_str, anchor: .source),
            ]
        case .npc_jackfrost, .wl_jackfrost:
            info.sounds = [SoundCue(name: "jack_frost.wav")]
            info.effects = [EffectSpawn(effectID: .ef_frostdiver3, anchor: .source)]
        case .npc_phantomthrust, .rk_phantomthrust:
            info.effects = [
                EffectSpawn(effectID: .ef_greenbody, anchor: .source),
                EffectSpawn(effectID: .ef_bluecasting, anchor: .source),
                EffectSpawn(effectID: .ef_greenbody),
                EffectSpawn(effectID: .ef_bluecasting),
            ]
        case .rk_deathbound:
            info.effects = [EffectSpawn(effectID: .ef_bluecasting, anchor: .source)]
        case .rk_ignitionbreak:
            info.sounds = [SoundCue(name: "effect\\\\wl_jackfrost.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_new_ignitionbreak, anchor: .source),
                EffectSpawn(effectID: .ef_new_ignitionbreak_bottom, anchor: .source),
            ]
        case .rk_dragonhowling:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: "dragon_h.wav")]
            info.effects = [EffectSpawn(effectID: .ef_dhowl_str, anchor: .source)]
        case .rk_refresh:
            info.sounds = [SoundCue(name: "_heal_effect.wav")]
            info.effects = [EffectSpawn(effectID: .ef_greenbody, anchor: .source)]
        case .rk_giantgrowth:
            info.sounds = [SoundCue(name: K2L("effect\\\\닌자_던지기.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_potion_berserk2, anchor: .source)]
        case .rk_stonehardskin, .rk_fightingspirit:
            info.effects = [
                EffectSpawn(effectID: .ef_potion_berserk2, anchor: .source),
                EffectSpawn(effectID: .ef_bluecasting, anchor: .source),
            ]
        case .rk_stormblast:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\\\mon_맹룡과강.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_magnumbreak, anchor: .source),
                EffectSpawn(effectID: .ef_gumgang3),
                EffectSpawn(effectID: .ef_hitline),
            ]
        case .rk_abundance:
            info.sounds = [SoundCue(name: K2L("effect\\\\흡기.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_greenbody, anchor: .source)]
        case .ab_ancilla:
            info.sounds = [SoundCue(name: "effect\\\\AB_ancilla.wav")]
            info.effects = [EffectSpawn(effectID: .ef_bluecasting)]
        case .ab_praefatio:
            info.effects = [EffectSpawn(effectID: .ef_kyrie)]
        case .ab_oratio:
            info.effects = [EffectSpawn(effectID: .ef_detect2, anchor: .source)]
        case .ab_laudaagnus, .ab_laudaramus:
            info.sounds = [SoundCue(name: "lauagnus.wav")]
            info.effects = [EffectSpawn(effectID: .ef_cure)]
        case .ab_renovatio:
            info.sounds = [SoundCue(name: "effect\\\\AB_renovatio.wav")]
            info.effects = [EffectSpawn(effectID: .ef_forestlight5)]
        case .ab_clearance:
            info.effects = [
                EffectSpawn(effectID: .ef_new_clearance),
                EffectSpawn(effectID: .ef_new_clearance_bottom),
            ]
        case .ab_expiatio:
            info.sounds = [SoundCue(name: K2L("effect\\\\바실리카.wav"))]
        case .ab_duplelight:
            info.sounds = [SoundCue(name: "effect\\\\AB_duplelight.wav")]
            info.effects = [EffectSpawn(effectID: .ef_chookgi_n)]
        case .wl_marshofabyss:
            info.effects = [
                EffectSpawn(effectID: .ef_spr_mash),
                EffectSpawn(effectID: .ef_spinedbody2),
            ]
        case .wl_recognizedspell:
            info.sounds = [SoundCue(name: "effect\\\\wl_recognizedspell.wav")]
        case .wl_siennaexecrate:
            info.effects = [EffectSpawn(effectID: .ef_stonering)]
        case .wl_stasis:
            info.effects = [EffectSpawn(effectID: .ef_stasis, anchor: .source)]
        case .ra_fearbreeze:
            info.effects = [EffectSpawn(effectID: .ef_new_fearbreeze, anchor: .source)]
        case .ra_wugmastery:
            info.sounds = [SoundCue(name: "wolf_attack.wav")]
        case .ra_wugrider:
            info.sounds = [SoundCue(name: "wolf_stand.wav")]
        case .nc_acceleration:
            info.effects = [EffectSpawn(effectID: .ef_agiup2, anchor: .source)]
        case .lg_shieldspell:
            info.sounds = [SoundCue(name: "effect\\\\LG_SHIELDSPELL.wav")]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .lg_prestige:
            info.sounds = [SoundCue(name: "effect\\\\LG_PRESTIGE.wav")]
            info.effects = [EffectSpawn(effectID: .ef_primecharge2, anchor: .source)]
        case .lg_inspiration:
            info.effects = [EffectSpawn(effectID: .ef_primecharge4, anchor: .source)]
        case .sr_windmill:
            info.sounds = [SoundCue(name: "effect\\\\SR_WINDMILL.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_stormkick, anchor: .source),
                EffectSpawn(effectID: .ef_gumgang5, anchor: .source),
            ]
        case .so_spellfist:
            info.sounds = [
                SoundCue(name: K2L("effect\\\\S스펠피스트.wav")),
                SoundCue(name: K2L("effect\\\\S파이어워크.wav")),
                SoundCue(name: K2L("effect\\\\S일렉트릭워크.wav")),
            ]
        case .so_striking:
            info.sounds = [SoundCue(name: K2L("effect\\\\S스트라이킹.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_gumgang5, anchor: .source),
                EffectSpawn(effectID: .ef_bluecasting, anchor: .source),
            ]
        case .so_arrullo:
            info.sounds = [SoundCue(name: K2L("effect\\\\S포이즌버스터.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_gumgang5),
                EffectSpawn(effectID: .ef_bluecasting),
                EffectSpawn(effectID: .ef_linkparticle2),
            ]
        case .so_el_action:
            info.effects = [EffectSpawn(effectID: .ef_gumgang6, anchor: .source)]
        case .gn_cartcannon:
            info.sounds = [SoundCue(name: K2L("effect\\\\mon_침투경.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_new_cart_cannon, anchor: .source, delay: 0.2)]
        case .gn_blood_sucker:
            info.sounds = [SoundCue(name: K2L("effect\\\\S바큠익스트림.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_blooddrain)]
        case .gn_wallofthorn:
            info.sounds = [SoundCue(name: K2L("effect\\\\G가시나무덫.wav"))]
        case .gn_mandragora:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\\\G하울링오브만드라고라.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_new_mandragora, anchor: .source),
                EffectSpawn(effectID: .ef_new_mandragora_bottom, anchor: .source),
            ]
        case .gn_slingitem:
            info.sounds = [SoundCue(name: K2L("effect\\\\G스포어익스플로젼.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_gumgang5, anchor: .source),
                EffectSpawn(effectID: .ef_chemical3, anchor: .source),
            ]
        case .gn_changematerial, .gn_mix_cooking, .gn_makebomb, .gn_s_pharmacy:
            info.effects = [EffectSpawn(effectID: .ef_greencasting, anchor: .source)]
        case .lg_reflectdamage, .lg_forceofvanguard:
            info.sounds = [SoundCue(name: "effect\\\\LG_REFLECTDAMAGE.wav")]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .sr_gentletouch_cure:
            info.sounds = [SoundCue(name: "_heal_effect.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_gumgang5, anchor: .source),
                EffectSpawn(effectID: .ef_gumgang5),
            ]
        case .sr_gentletouch_energygain:
            info.sounds = [SoundCue(name: K2L("effect\\\\세크리파이스.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_gumgang5, anchor: .source),
                EffectSpawn(effectID: .ef_gumgang5),
            ]
        case .sr_gentletouch_change:
            info.sounds = [SoundCue(name: K2L("effect\\\\샤프슈팅.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .sr_gentletouch_revitalize:
            info.sounds = [SoundCue(name: K2L("effect\\\\mon_탄지신통.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .sr_raisingdragon:
            info.sounds = [SoundCue(name: "effect\\\\SR_RAISINGDRAGON.wav")]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .sr_powervelocity:
            info.sounds = [SoundCue(name: "effect\\\\SR_POWERVELOCITY.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_gumgang5, anchor: .source),
                EffectSpawn(effectID: .ef_gumgang5),
            ]
        case .sr_crescentelbow:
            info.sounds = [SoundCue(name: "effect\\\\SR_CRESCENTELBOW.wav")]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .sr_lightningwalk:
            info.sounds = [SoundCue(name: "effect\\\\SR_LIGHTNINGWALK.wav")]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .sr_cursedcircle:
            info.sounds = [SoundCue(name: "effect\\\\SR_CURSEDCIRCLE.wav")]
            info.effects = [EffectSpawn(effectID: .ef_gumgang5, anchor: .source)]
        case .sr_crescentelbow_autospell:
            info.sounds = [SoundCue(name: "effect\\\\SR_CRESCENTELBOW.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_gumgang5, anchor: .source),
                EffectSpawn(effectID: .ef_tripleattack4, anchor: .source),
            ]
        case .wm_randomizespell:
            info.sounds = [SoundCue(name: "effect\\\\AB_ancilla.wav")]
            info.effects = [EffectSpawn(effectID: .ef_secra2)]
        case .wa_swing_dance:
            info.sounds = [SoundCue(name: K2L("effect\\\\스윙댄스.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_dance1)]
        case .wa_symphony_of_lover:
            info.sounds = [SoundCue(name: K2L("effect\\\\연인들을위한심포니.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_dance1)]
        case .wa_moonlit_serenade:
            info.sounds = [SoundCue(name: "effect\\\\AB_judex.wav")]
            info.effects = [EffectSpawn(effectID: .ef_dance1)]
        case .mi_rush_windmill:
            info.sounds = [SoundCue(name: K2L("effect\\\\풍차를향해돌격.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_dance2)]
        case .mi_echosong:
            info.sounds = [SoundCue(name: K2L("effect\\\\메아리의노래.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_dance2)]
        case .wm_voiceofsiren:
            info.sounds = [SoundCue(name: K2L("effect\\\\세이렌의목소리.wav"))]
        case .mi_harmonize:
            info.sounds = [SoundCue(name: K2L("effect\\\\하모나이즈.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_linkparticle),
                EffectSpawn(effectID: .ef_linkparticle, anchor: .source),
            ]
        case .nc_repair:
            info.effects = [EffectSpawn(effectID: .ef_repairtime)]
        case .sc_reproduce:
            info.sounds = [SoundCue(name: "effect\\\\reproduce.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_new_reproduce, anchor: .source),
                EffectSpawn(effectID: .ef_new_reproduce_bottom, anchor: .source),
            ]
        case .sc_autoshadowspell:
            info.sounds = [SoundCue(name: "effect\\\\autoshadow.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_new_autoshadowspell, anchor: .source),
                EffectSpawn(effectID: .ef_new_autoshadowspell_bottom, anchor: .source),
            ]
        case .sc_bodypaint:
            info.sounds = [SoundCue(name: "effect\\\\bodypaint.wav")]
            info.effects = [EffectSpawn(effectID: .ef_stretch, anchor: .source)]
        case .sc_invisibility:
            info.sounds = [SoundCue(name: "effect\\\\invisibility.wav")]
        case .sc_deadlyinfect:
            info.sounds = [SoundCue(name: "effect\\\\deadlyinfect.wav")]
            info.effects = [EffectSpawn(effectID: .ef_blackbody, anchor: .source)]
        case .sc_enervation:
            info.sounds = [SoundCue(name: "effect\\\\enervation.wav")]
            info.effects = [EffectSpawn(effectID: .ef_enervation)]
        case .sc_groomy:
            info.sounds = [SoundCue(name: "effect\\\\groomy.wav")]
            info.effects = [EffectSpawn(effectID: .ef_enervation2)]
        case .sc_ignorance:
            info.sounds = [SoundCue(name: "effect\\\\ignorance.wav")]
            info.effects = [EffectSpawn(effectID: .ef_enervation3)]
        case .sc_laziness:
            info.sounds = [SoundCue(name: "effect\\\\laziness.wav")]
            info.effects = [EffectSpawn(effectID: .ef_enervation4)]
        case .sc_unlucky:
            info.sounds = [SoundCue(name: "effect\\\\unlucky.wav")]
            info.effects = [EffectSpawn(effectID: .ef_enervation5)]
        case .sc_weakness:
            info.sounds = [SoundCue(name: "effect\\\\weakness.wav")]
            info.effects = [EffectSpawn(effectID: .ef_enervation6)]
        case .sc_stripaccessary:
            info.effects = [EffectSpawn(effectID: .ef_rg_coin5)]
        case .sc_shadowform:
            info.sounds = [SoundCue(name: "effect\\\\shadowform.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_darkcasting2, anchor: .source),
                EffectSpawn(effectID: .ef_linelink4, anchor: .source),
            ]
        case .nc_emergencycool:
            info.sounds = [SoundCue(name: "effect\\\\ef_decagility.wav")]
            info.effects = [EffectSpawn(effectID: .ef_hated, anchor: .source)]
        case .nc_stealthfield:
            info.sounds = [SoundCue(name: K2L("effect\\\\t_등록.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_chemicalbody, anchor: .source)]
        case .nc_neutralbarrier:
            info.sounds = [SoundCue(name: K2L("effect\\\\mon_금강불괴.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_guard4, anchor: .source)]
        case .nc_shapeshift:
            info.effects = [EffectSpawn(effectID: .ef_agiup3, anchor: .source)]
        case .nc_hovering:
            info.sounds = [SoundCue(name: "effect\\\\HOVERING.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_hated, anchor: .source),
                EffectSpawn(effectID: .ef_detect3, anchor: .source),
            ]
        case .nc_b_sideslide:
            info.sounds = [SoundCue(name: "effect\\\\B_SIDESLIDE.wav")]
            info.effects = [EffectSpawn(effectID: .ef_detect3, anchor: .source)]
        case .nc_f_sideslide:
            info.sounds = [SoundCue(name: "effect\\\\F_SIDESLIDE.wav")]
            info.effects = [EffectSpawn(effectID: .ef_detect3, anchor: .source)]
        case .wm_sircleofnature:
            info.sounds = [SoundCue(name: K2L("effect\\\\순환하는자연의소리.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_circlepower2)]
        case .wm_gloomyday:
            info.sounds = [SoundCue(name: "effect\\\\AB_renovatio.wav")]
            info.effects = [EffectSpawn(effectID: .ef_enervation7)]
        case .wm_deadhillhere:
            info.sounds = [SoundCue(name: K2L("effect\\\\사망의골짜기에서.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_circlepower2),
                EffectSpawn(effectID: .ef_spr_plant),
            ]
        case .wm_song_of_mana:
            info.sounds = [SoundCue(name: K2L("effect\\\\마나의노래.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_spr_plant3)]
        case .wm_dance_with_wug:
            info.sounds = [SoundCue(name: K2L("effect\\\\워그와함께춤을.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_spr_plant2)]
        case .wm_saturday_night_fever:
            info.sounds = [SoundCue(name: K2L("effect\\\\새터데이나이트피버.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_spr_plant4)]
        case .wm_lerads_dew:
            info.sounds = [SoundCue(name: "effect\\\\SR_LIGHTNINGWALK.wav")]
            info.effects = [EffectSpawn(effectID: .ef_spr_plant5)]
        case .wm_melodyofsink:
            info.sounds = [SoundCue(name: K2L("effect\\\\멜로디오브싱크.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_spr_plant6)]
        case .wm_beyond_of_warcry:
            info.sounds = [SoundCue(name: K2L("effect\\\\비욘드오브워크라이.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_spr_plant7)]
        case .wm_unlimited_humming_voice:
            info.sounds = [SoundCue(name: K2L("effect\\\\언리미티드허밍보이스.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_spr_plant8)]
        case .wm_lullaby_deepsleep:
            info.sounds = [SoundCue(name: K2L("effect\\\\안식의자장가.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_chemical_allrange)]
        case .gn_cartboost:
            info.sounds = [SoundCue(name: K2L("effect\\\\G카트부스트.wav"))]
            info.effects = [
                EffectSpawn(effectID: .ef_new_cartboost, anchor: .source),
                EffectSpawn(effectID: .ef_new_cartboost_bottom, anchor: .source),
            ]
        case .wm_sound_of_destruction:
            info.effects = [EffectSpawn(effectID: .ef_beginspell_n5, anchor: .source)]
        case .sr_howlingoflion:
            info.sounds = [SoundCue(name: "effect\\\\SR_HOWLINGOFLION.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_new_howlingoflion, anchor: .source),
                EffectSpawn(effectID: .ef_new_howlingoflion_bottom, anchor: .source),
            ]
        case .rl_mass_spiral:
            info.effects = [EffectSpawn(effectID: .ef_mass_spiral)]
        case .rl_qd_shot:
            info.effects = [EffectSpawn(effectID: .ef_qd_shot)]
        case .rl_fallen_angel:
            info.effects = [EffectSpawn(effectID: .ef_landbody, anchor: .source)]
        case .rl_r_trip:
            info.effects = [
                EffectSpawn(effectID: .ef_desperado, anchor: .source),
                EffectSpawn(effectID: .ef_stormkick, anchor: .source),
            ]
        case .rl_b_flicker_atk:
            info.effects = [EffectSpawn(effectID: .ef_rl_explosion, anchor: .source)]
        case .rl_p_alter:
            info.effects = [EffectSpawn(effectID: .ef_p_alter, anchor: .source)]
        case .sj_staremperor:
            info.effects = [
                EffectSpawn(effectID: .ef_landbody, anchor: .source),
                EffectSpawn(effectID: .ef_star_emperor, anchor: .source),
            ]
        case .sp_kaute:
            info.sounds = [SoundCue(name: K2L("effect\\\\흡기.wav"), anchor: .target)]
            info.effects = [
                EffectSpawn(effectID: .ef_energydrain_black, anchor: .source),
                EffectSpawn(effectID: .ef_peong_black),
            ]
        case .sp_soulunity:
            info.effects = [
                EffectSpawn(effectID: .ef_linelink5),
                EffectSpawn(effectID: .ef_soulchange),
            ]
        case .sj_prominencekick:
            info.effects = [EffectSpawn(effectID: .ef_prominence_kick)]
        case .sp_soulcurse:
            info.effects = [EffectSpawn(effectID: .ef_soul_curse)]
        case .sp_soulrevolve:
            info.sounds = [SoundCue(name: K2L("effect\\\\t_방어형.wav"), anchor: .target)]
            info.effects = [EffectSpawn(effectID: .ef_soul_revolve)]
        case .ko_huumaranka:
            info.effects = [
                EffectSpawn(effectID: .ef_rotate_huumaranka),
                EffectSpawn(effectID: .ef_rotate_line_blue),
                EffectSpawn(effectID: .ef_ko_huumaranka),
            ]
        case .all_full_throttle, .evt_full_throttle:
            info.effects = [EffectSpawn(effectID: .ef_all_full_throttle, anchor: .source)]
        case .sr_flashcombo:
            info.effects = [EffectSpawn(effectID: .ef_sr_flashcombo)]
        case .rk_luxanima:
            info.effects = [EffectSpawn(effectID: .ef_rk_luxanima, anchor: .source)]
        case .ab_offertorium:
            info.effects = [EffectSpawn(effectID: .ef_ab_offertorium, anchor: .source)]
        case .sc_escape:
            info.effects = [EffectSpawn(effectID: .ef_escape, anchor: .source)]
        case .wm_frigg_song:
            info.effects = [EffectSpawn(effectID: .ef_wm_frigg_song, anchor: .source)]
        case .so_elemental_shield:
            info.effects = [EffectSpawn(effectID: .ef_so_elemental_shield, anchor: .source)]
        case .wl_telekinesis_intense:
            info.sounds = [SoundCue(name: "effect\\\\Wl_Telekinesis_Intense.wav", anchor: .source)]
        case .su_freshshrimp:
            info.effects = [EffectSpawn(effectID: .ef_freshshrimp)]
        case .su_tunabelly:
            info.effects = [EffectSpawn(effectID: .ef_su_tunabelly)]
        case .su_scratch:
            info.effects = [EffectSpawn(effectID: .ef_su_scratch)]
        case .su_bite:
            info.effects = [EffectSpawn(effectID: .ef_su_bite)]
        case .su_scaroftarou:
            info.effects = [EffectSpawn(effectID: .ef_su_scaroftarou)]
        case .su_arclousedash:
            info.effects = [EffectSpawn(effectID: .ef_su_arclousedash)]
        case .su_pickypeck:
            info.effects = [EffectSpawn(effectID: .ef_su_pickypeck)]
        case .su_lunaticcarrotbeat:
            info.effects = [EffectSpawn(effectID: .ef_su_lunatic_carrot_beat_meteor_shower)]
        case .su_lunaticcarrotbeat2:
            info.effects = [EffectSpawn(effectID: .ef_su_lunatic_carrot_beat_meteor_shower2)]
        case .su_lope:
            info.effects = [
                EffectSpawn(effectID: .ef_landbody, anchor: .source),
                EffectSpawn(effectID: .ef_peong, anchor: .source),
            ]
        case .su_bunchofshrimp:
            info.effects = [EffectSpawn(effectID: .ef_su_bunchofshrimp, anchor: .source)]
        case .su_grooming, .su_purring:
            info.effects = [EffectSpawn(effectID: .ef_su_grooming)]
        case .su_chattering:
            info.effects = [EffectSpawn(effectID: .ef_su_chattering)]
        case .su_hiss:
            info.effects = [EffectSpawn(effectID: .ef_su_hiss)]
        case .su_powerofflock:
            info.effects = [EffectSpawn(effectID: .ef_su_powerofflock)]
        case .we_oneforever:
            info.effects = [
                EffectSpawn(effectID: .ef_we_oneforever),
                EffectSpawn(effectID: .ef_we_oneforever, anchor: .source),
            ]
        case .we_cheerup:
            info.effects = [
                EffectSpawn(effectID: .ef_baby),
                EffectSpawn(effectID: .ef_we_cheerup, anchor: .source),
            ]
        case .bd_adaptation, .cg_specialsinger:
            info.effects = [EffectSpawn(effectID: .ef_dance2, anchor: .source)]
        case .nv_helpangel:
            info.sounds = [SoundCue(name: "effect\\\\priest_sanctuary.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_help_angel, anchor: .source),
                EffectSpawn(effectID: .ef_help_angel_bottom, anchor: .source),
            ]
        case .dk_dragonic_aura:
            info.effects = [
                EffectSpawn(effectID: .ef_dragonic_aura, anchor: .source),
                EffectSpawn(effectID: .ef_dragonic_aura_bottom, anchor: .source),
                EffectSpawn(effectID: .ef_dragonic_aura_hit, delay: 0.1),
                EffectSpawn(effectID: .ef_dragonic_aura_hit_bottom, delay: 0.1),
            ]
        case .ag_deadly_projection, .ag_soul_vc_strike:
            break
        case .ag_destructive_hurricane:
            info.effects = [
                EffectSpawn(effectID: .ef_destructive_hurricane, anchor: .source),
                EffectSpawn(effectID: .ef_destructive_hurricane_bottom, anchor: .source),
            ]
        case .ag_crystal_impact:
            info.effects = [
                EffectSpawn(effectID: .ef_crystal_impact),
                EffectSpawn(effectID: .ef_crystal_impact_bottom),
            ]
        case .bs_repairweapon, .mt_m_machine:
            info.effects = [EffectSpawn(effectID: .ef_repairweapon)]
        case .iq_powerful_faith:
            info.effects = [EffectSpawn(effectID: .ef_powerful_faith, anchor: .source)]
        case .iq_firm_faith:
            info.effects = [EffectSpawn(effectID: .ef_firm_faith, anchor: .source)]
        case .iq_sincere_faith:
            info.effects = [
                EffectSpawn(effectID: .ef_sincere_faith, anchor: .source),
                EffectSpawn(effectID: .ef_sincere_faith_bottom, anchor: .source),
            ]
        case .iq_first_faith_power:
            info.effects = [
                EffectSpawn(effectID: .ef_first_faith_power_start, anchor: .source),
                EffectSpawn(effectID: .ef_first_faith_power, anchor: .source, delay: 1.0),
            ]
        case .iq_judge:
            info.effects = [
                EffectSpawn(effectID: .ef_judge_start, anchor: .source),
                EffectSpawn(effectID: .ef_judge, anchor: .source, delay: 1.0),
                EffectSpawn(effectID: .ef_judge_aura, anchor: .source, delay: 1.0),
            ]
        case .iq_third_exor_flame:
            info.effects = [
                EffectSpawn(effectID: .ef_third_exor_flame_start, anchor: .source),
                EffectSpawn(effectID: .ef_third_exor_flame, anchor: .source, delay: 1.0),
                EffectSpawn(effectID: .ef_third_exor_flame_aura, anchor: .source, delay: 1.0),
            ]
        case .iq_oleum_sanctum:
            info.effects = [EffectSpawn(effectID: .ef_oleum_sanctum_bottom, anchor: .source)]
        case .iq_exposion_blaster:
            info.effects = [
                EffectSpawn(effectID: .ef_explosion_blaster, anchor: .source),
                EffectSpawn(effectID: .ef_explosion_blaster_bottom, anchor: .source),
            ]
        case .iq_massive_f_blaster:
            info.effects = [EffectSpawn(effectID: .ef_massive_flame_blaster, anchor: .source)]
        case .iq_third_flame_bomb:
            info.effects = [
                EffectSpawn(effectID: .ef_third_flame_bomb),
                EffectSpawn(effectID: .ef_third_flame_bomb_bottom),
            ]
        case .iq_third_consecration:
            info.effects = [
                EffectSpawn(effectID: .ef_third_consecration),
                EffectSpawn(effectID: .ef_third_consecration_bottom),
            ]
        case .iq_third_punish:
            info.effects = [
                EffectSpawn(effectID: .ef_third_punish),
                EffectSpawn(effectID: .ef_third_punish_bottom),
            ]
        case .cd_mediale_votum:
            info.effects = [EffectSpawn(effectID: .ef_mediale_votum)]
        case .cd_benedictum:
            info.effects = [EffectSpawn(effectID: .ef_benedictum)]
        case .cd_religio:
            info.effects = [EffectSpawn(effectID: .ef_religio)]
        case .cd_argutus_vita:
            info.effects = [EffectSpawn(effectID: .ef_argutus_vita)]
        case .cd_presens_acies:
            info.effects = [EffectSpawn(effectID: .ef_presens_acies)]
        case .cd_argutus_telum:
            info.effects = [EffectSpawn(effectID: .ef_argutus_telum)]
        case .cd_framen:
            info.effects = [
                EffectSpawn(effectID: .ef_new_pramen_bottom),
                EffectSpawn(effectID: .ef_new_pramen),
            ]
        case .ag_rock_down:
            info.effects = [
                EffectSpawn(effectID: .ef_rockdown),
                EffectSpawn(effectID: .ef_rockdown_bottom),
            ]
        case .ag_storm_cannon:
            info.effects = [EffectSpawn(effectID: .ef_storm_cannon)]
        case .ag_frozen_slash:
            info.effects = [EffectSpawn(effectID: .ef_frozen_slash, anchor: .source)]
        case .ag_destructive_hurricane_climax:
            info.effects = [EffectSpawn(effectID: .ef_destructive_hurricane_climax, anchor: .source)]
        case .ag_crimson_arrow:
            info.effects = [EffectSpawn(effectID: .ef_crimsonarrow, anchor: .source)]
        case .ag_climax:
            info.effects = [EffectSpawn(effectID: .ef_climax_light, anchor: .source)]
        case .mt_summon_abr_mother_net:
            info.effects = [
                EffectSpawn(effectID: .ef_abr_mother_01, anchor: .source),
                EffectSpawn(effectID: .ef_abr_mother_02, anchor: .source),
            ]
        case .mt_summon_abr_battle_warior:
            info.effects = [EffectSpawn(effectID: .ef_new_battle_w, anchor: .source)]
        case .mt_summon_abr_dual_cannon:
            info.effects = [EffectSpawn(effectID: .ef_new_d_cannon, anchor: .source)]
        case .mt_summon_abr_infinity:
            info.effects = [EffectSpawn(effectID: .ef_abr_infinity, anchor: .source)]
        case .mt_d_machine:
            info.effects = [
                EffectSpawn(effectID: .ef_new_d_machine_cast, anchor: .source),
                EffectSpawn(effectID: .ef_new_d_machine_cast_bottom, anchor: .source),
                EffectSpawn(effectID: .ef_new_d_machine_start, anchor: .source, delay: 0.5),
                EffectSpawn(effectID: .ef_new_d_machine, anchor: .source, delay: 1.43),
            ]
        case .mt_a_machine:
            info.effects = [EffectSpawn(effectID: .ef_a_machine_cast, anchor: .source)]
        case .mt_rush_quake:
            info.effects = [
                EffectSpawn(effectID: .ef_new_rush_quake, anchor: .source),
                EffectSpawn(effectID: .ef_new_rush_quake_bottom, anchor: .source),
            ]
        case .iq_second_flame:
            info.effects = [
                EffectSpawn(effectID: .ef_second_flame, delay: 0.5),
                EffectSpawn(effectID: .ef_second_flame_bottom, delay: 0.5),
            ]
        case .cd_dilectio_heal:
            info.sounds = [SoundCue(name: "effect\\\\CD_DILECTIO_HEAL.wav", anchor: .target)]
            info.effects = [
                EffectSpawn(effectID: .ef_new_dilectio_heal, anchor: .source, delay: 0.4),
                EffectSpawn(effectID: .ef_new_dilectio_heal_target),
                EffectSpawn(effectID: .ef_new_dilectio_heal_target_bottom),
            ]
        case .shc_savage_impact:
            info.effects = [EffectSpawn(effectID: .ef_savage_impact, anchor: .source)]
        case .cd_effligo:
            info.effects = [
                EffectSpawn(effectID: .ef_effligo),
                EffectSpawn(effectID: .ef_effligo_bottom),
            ]
        case .tr_musical_interlude:
            info.effects = [EffectSpawn(effectID: .ef_musical_interlude, anchor: .source)]
        case .tr_nipelheim_requiem:
            info.effects = [EffectSpawn(effectID: .ef_niflheim, anchor: .source)]
        case .ag_rain_of_crystal, .ag_astral_strike, .tr_retrospection:
            break
        case .wh_wind_sign:
            info.effects = [EffectSpawn(effectID: .ef_wind_sign)]
        case .wh_hawkrush:
            info.effects = [EffectSpawn(effectID: .ef_hawk_rush)]
        case .cd_petitio:
            info.effects = [EffectSpawn(effectID: .ef_petitio)]
        case .shc_eternal_slash:
            info.effects = [EffectSpawn(effectID: .ef_eternal_slash, anchor: .source)]
        case .shc_potent_venom:
            info.effects = [EffectSpawn(effectID: .ef_new_potent_venom, anchor: .source)]
        case .abc_abyss_dagger:
            info.effects = [EffectSpawn(effectID: .ef_abyss_dagger, anchor: .source)]
        case .wh_hawkboomerang:
            info.effects = [EffectSpawn(effectID: .ef_hawk_boomerang_start)]
        case .em_increasing_activity:
            info.effects = [EffectSpawn(effectID: .ef_increasing_activity)]
        case .em_activity_burn:
            info.effects = [EffectSpawn(effectID: .ef_activity_burn)]
        case .abc_chain_reaction_shot:
            info.sounds = [SoundCue(name: "effect\\\\ABC_CHAIN_REACTION_SHOT.wav", anchor: .target)]
            info.effects = [EffectSpawn(effectID: .ef_chain_reaction_shot, anchor: .source)]
        case .em_spell_enchanting:
            info.effects = [EffectSpawn(effectID: .ef_spell_enchanting)]
        case .abc_from_the_abyss:
            info.effects = [EffectSpawn(effectID: .ef_from_the_abyss, anchor: .source)]
        case .abc_deft_stab:
            info.effects = [EffectSpawn(effectID: .ef_deft_stab)]
        case .abc_frenzy_shot:
            info.effects = [EffectSpawn(effectID: .ef_frenzy_shot, anchor: .source)]
        case .em_elemental_buster_fire:
            info.effects = [
                EffectSpawn(effectID: .ef_elemental_buster_fire, anchor: .source),
                EffectSpawn(effectID: .ef_elemental_buster_fire_bottom, anchor: .source),
            ]
        case .em_elemental_buster_ground:
            info.effects = [
                EffectSpawn(effectID: .ef_elemental_buster_land, anchor: .source),
                EffectSpawn(effectID: .ef_elemental_buster_land_bottom, anchor: .source),
            ]
        case .em_elemental_buster_poison:
            info.effects = [
                EffectSpawn(effectID: .ef_elemental_buster_poison, anchor: .source),
                EffectSpawn(effectID: .ef_elemental_buster_poison_bottom, anchor: .source),
            ]
        case .em_elemental_buster_water:
            info.effects = [
                EffectSpawn(effectID: .ef_elemental_buster_water, anchor: .source),
                EffectSpawn(effectID: .ef_elemental_buster_water_bottom, anchor: .source),
            ]
        case .em_elemental_buster_wind:
            info.effects = [
                EffectSpawn(effectID: .ef_elemental_buster_wind, anchor: .source),
                EffectSpawn(effectID: .ef_elemental_buster_wind_bottom, anchor: .source),
            ]
        case .bo_advance_protection:
            info.effects = [
                EffectSpawn(effectID: .ef_advanced_protection),
                EffectSpawn(effectID: .ef_advanced_protection_bottom),
            ]
        case .bo_the_whole_protection:
            info.effects = [EffectSpawn(effectID: .ef_the_w_protection)]
        case .bo_acidified_zone_fire:
            info.effects = [EffectSpawn(effectID: .ef_acidified_zone_fire, anchor: .source)]
        case .bo_acidified_zone_water:
            info.effects = [EffectSpawn(effectID: .ef_acidified_zone_water, anchor: .source)]
        case .bo_acidified_zone_wind:
            info.effects = [EffectSpawn(effectID: .ef_acidified_zone_wind, anchor: .source)]
        case .bo_acidified_zone_ground:
            info.effects = [EffectSpawn(effectID: .ef_acidified_zone_ground, anchor: .source)]
        case .bo_researchreport:
            info.effects = [EffectSpawn(effectID: .ef_research_report, anchor: .source)]
        case .abc_strip_shadow:
            info.effects = [EffectSpawn(effectID: .ef_rg_coin2)]
        case .bo_bionic_pharmacy:
            info.effects = [EffectSpawn(effectID: .ef_beginspell6, anchor: .source)]
        case .iq_second_judgement:
            info.sounds = [SoundCue(name: "effect\\\\IQ_SECOND_JUDGEMENT.wav", anchor: .target)]
        case .abc_unlucky_rush:
            info.sounds = [SoundCue(name: "effect\\\\ABC_UNLUCKY_RUSH.wav", anchor: .target)]
        case .abc_abyss_slayer:
            info.sounds = [SoundCue(name: "effect\\\\ABC_ABYSS_SLAYER.wav", anchor: .source)]
        case .mh_silent_breeze:
            info.effects = [EffectSpawn(effectID: .ef_silent_breeze, anchor: .source)]
        case .mh_magma_flow:
            info.effects = [EffectSpawn(effectID: .ef_magma_flow, anchor: .source)]
        case .npc_selfdestruction, .npc_firestorm, .nc_selfdestruction, .hvan_explosion:
            info.effects = [EffectSpawn(effectID: .ef_sui_explosion, anchor: .source)]
        case .pr_magnificat, .mer_magnificat:
            info.effects = [EffectSpawn(effectID: .ef_magnificat, anchor: .source)]
        case .pr_kyrie, .mer_kyrie:
            info.effects = [EffectSpawn(effectID: .ef_kyrie, anchor: .source)]
        case .sm_magnum, .ms_magnum:
            info.effects = [EffectSpawn(effectID: .ef_magnumbreak, anchor: .source)]
        case .cr_autoguard, .lk_parrying, .ms_parrying, .ml_autoguard:
            break
        case .cr_defender, .ml_defender:
            info.effects = [EffectSpawn(effectID: .ef_defender, anchor: .source)]
        case .lk_berserk, .lk_fury, .ms_berserk:
            info.shakesCamera = true
            info.sounds = [SoundCue(name: K2L("effect\\\\버서크.wav"))]
            info.effects = [EffectSpawn(effectID: .ef_redbody, anchor: .source)]
        case .hlif_avoid:
            info.effects = [
                EffectSpawn(effectID: .ef_agiup, anchor: .source),
                EffectSpawn(effectID: .ef_agiup),
            ]
        case .hfli_fleet, .hfli_speed:
            info.effects = [EffectSpawn(effectID: .ef_homuncasting, anchor: .source)]
        case .hami_defence:
            info.sounds = [SoundCue(name: "effect\\\\h_defence.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_hamidefence, anchor: .source),
                EffectSpawn(effectID: .ef_hamidefence),
            ]
        case .hami_castle:
            info.sounds = [SoundCue(name: "effect\\\\h_castling.wav")]
            info.effects = [
                EffectSpawn(effectID: .ef_hamicastle, anchor: .source),
                EffectSpawn(effectID: .ef_hamicastle),
            ]
        case .hami_bloodlust:
            info.effects = [EffectSpawn(effectID: .ef_hamiblood, anchor: .source)]
        case .mh_toxin_of_mandara:
            info.effects = [
                EffectSpawn(effectID: .ef_toxin_of_mandara_bomb),
                EffectSpawn(effectID: .ef_toxin_of_mandara_bomb_bottom),
            ]
        case .mh_heilige_pferd:
            info.effects = [
                EffectSpawn(effectID: .ef_heilige_pferd),
                EffectSpawn(effectID: .ef_heilige_pferd_bottom),
            ]
        case .mh_goldene_tone:
            info.effects = [EffectSpawn(effectID: .ef_goldene_tone, anchor: .source)]
        case .mh_the_one_fighter_rises:
            info.effects = [
                EffectSpawn(effectID: .ef_the_one_fighter_rises, anchor: .source),
                EffectSpawn(effectID: .ef_the_one_fighter_rises_bottom, anchor: .source),
            ]
        case .mh_tempering:
            info.effects = [EffectSpawn(effectID: .ef_tempering, anchor: .source)]
        case .em_el_flametechnic:
            info.effects = [
                EffectSpawn(effectID: .ef_ardor_flametechnic),
                EffectSpawn(effectID: .ef_ardor_flametechnic_bottom),
            ]
        case .abr_net_repair:
            info.effects = [
                EffectSpawn(effectID: .ef_heal2),
                EffectSpawn(effectID: .ef_abr_mother_01, anchor: .source),
            ]
        case .abr_net_support:
            info.effects = [
                EffectSpawn(effectID: .ef_absorbspirits),
                EffectSpawn(effectID: .ef_abr_mother_02, anchor: .source),
            ]
        case .em_el_poison_shield:
            info.sounds = [SoundCue(name: "effect\\\\EM_SUMMON_ELEMENTAL_SERPENS_1.wav", anchor: .source)]
            info.effects = [
                EffectSpawn(effectID: .ef_serpens_shield),
                EffectSpawn(effectID: .ef_serpens_shield, anchor: .source),
            ]
        case .em_el_deep_poisoning:
            info.effects = [
                EffectSpawn(effectID: .ef_serpens_deep_poisoning),
                EffectSpawn(effectID: .ef_serpens_deep_poisoning_bottom),
            ]
        case .em_el_crystal_armor:
            info.sounds = [SoundCue(name: "effect\\\\EM_SUMMON_ELEMENTAL_DILUVIO_1.wav", anchor: .source)]
            info.effects = [
                EffectSpawn(effectID: .ef_diluvio_armor),
                EffectSpawn(effectID: .ef_diluvio_armor, anchor: .source),
            ]
        case .em_el_cold_force:
            info.effects = [
                EffectSpawn(effectID: .ef_diluvio_cold_force),
                EffectSpawn(effectID: .ef_diluvio_cold_force_bottom),
            ]
        case .em_el_flamearmor:
            info.sounds = [SoundCue(name: "effect\\\\EM_SUMMON_ELEMENTAL_ARDOR_1.wav", anchor: .source)]
            info.effects = [
                EffectSpawn(effectID: .ef_ardor_flamearmor),
                EffectSpawn(effectID: .ef_ardor_flamearmor, anchor: .source),
            ]
        case .em_el_eyes_of_storm:
            info.sounds = [SoundCue(name: "effect\\\\EM_SUMMON_ELEMENTAL_PROCELLA_1.wav", anchor: .source)]
            info.effects = [
                EffectSpawn(effectID: .ef_procella_storm),
                EffectSpawn(effectID: .ef_procella_storm, anchor: .source),
            ]
        case .em_el_grace_breeze:
            info.effects = [
                EffectSpawn(effectID: .ef_procella_grace_breeze),
                EffectSpawn(effectID: .ef_procella_grace_breeze_bottom),
            ]
        case .em_el_strong_protection:
            info.sounds = [SoundCue(name: "effect\\\\EM_SUMMON_ELEMENTAL_TERREMOTUS_1.wav", anchor: .source)]
            info.effects = [
                EffectSpawn(effectID: .ef_terremotus_protect),
                EffectSpawn(effectID: .ef_terremotus_protect, anchor: .source),
            ]
        case .em_el_earth_care:
            info.effects = [
                EffectSpawn(effectID: .ef_terremotus_earth_care),
                EffectSpawn(effectID: .ef_terremotus_earth_care_bottom),
            ]
        default:
            info.usesLuaFallback = true
        }

        return info
    }
}
