//
//  StatusEffectInfo.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/1.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokEffects
import simd

struct StatusEffectInfo: Sendable, Equatable {
    struct EffectSpawn: Sendable, Equatable {
        var effectID: EffectID
        var attachesToStatusSlot: Bool = true
        var level: Int = 0
        var delay: TimeInterval = 0
        var duration: TimeInterval? = nil
        var extraParams: SIMD3<Float>? = nil
    }

    struct SoundCue: Sendable, Equatable {
        var name: String
    }

    enum TargetTint: Sendable, Equatable {
        case set(SIMD3<Float>)
        case clear
    }

    var removesExistingStatusEffects: Bool = true
    var additionalStatusIDsToClear: [OfficialStatusChangeID] = []
    var effects: [EffectSpawn] = []
    var statusSprites: [StatusSpriteEffectKind] = []
    var sounds: [SoundCue] = []
    var targetTint: TargetTint? = nil
    var freezesMotion: Bool? = nil
    var delegatesToSkillActionHook: Bool = false
}

extension StatusEffectInfo {
    static func info(
        for statusID: OfficialStatusChangeID,
        isActive: Bool,
        values: (Int, Int, Int) = (0, 0, 0),
        isPlayer: Bool,
        isPlayerJob: Bool,
        isMonster: Bool,
        usesMinimalEffects: Bool = false
    ) -> StatusEffectInfo {
        var info = StatusEffectInfo()

        if let persistentEffectID = persistentEffectID(for: statusID) {
            if isActive {
                info.effects.append(EffectSpawn(effectID: persistentEffectID))
            }
            return info
        }

        switch statusID {

        // MARK: - Blur / Afterimage Statuses

        case .efst_twohandquicken, .efst_onehandquicken, .efst_spearquicken:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_makeblur, extraParams: [200, 200, 0]))
            }
        case .efst_overthrust, .efst_overthrustmax:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_makeblur, extraParams: [250, 150, 150]))
            }
        case .efst_energycoat:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_makeblur, extraParams: [180, 180, 250]))
            }
        case .efst_explosionspirits:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_gumgang))
                info.effects.append(EffectSpawn(effectID: .ef_makeblur, extraParams: [250, 250, 250]))
            }
        case .efst_striking:
            if isPlayerJob, isActive {
                info.effects.append(EffectSpawn(effectID: .ef_makehallu2, extraParams: [250, 250, 250]))
            }
        case .efst_hallucinationwalk, .efst_npc_hallucinationwalk:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_makehallu, extraParams: [250, 250, 250]))
            }

        // MARK: - Multi-Effect Persistent Statuses

        case .efst_sg_sun_warm, .efst_sg_moon_warm, .efst_sg_star_warm, .efst_daura:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_doublegumgang))
                info.effects.append(EffectSpawn(effectID: .ef_redlightbody))
            }
        case .efst_aurablade:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_aurablade))
                info.effects.append(EffectSpawn(effectID: .ef_aurablade2))
            }
        case .efst_steelbody, .efst_dbarrier:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_steelbody))
                info.effects.append(EffectSpawn(effectID: .ef_su_stoop))
            }
        case .efst_darkcrow:
            if isActive {
                for _ in 0..<3 {
                    info.effects.append(EffectSpawn(effectID: .ef_gc_darkcrow))
                }
            }
        case .efst_dragonic_aura:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_dragonic_aura_buff))
                info.effects.append(EffectSpawn(effectID: .ef_dragonic_aura_buff_bottom))
            }
        case .efst_first_brand:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_first_brand_start, attachesToStatusSlot: false))
                info.effects.append(EffectSpawn(effectID: .ef_first_brand, delay: 1.0))
                info.effects.append(EffectSpawn(effectID: .ef_first_brand_aura, delay: 1.0))
            }
        case .efst_second_brand:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_second_faith_start, attachesToStatusSlot: false))
                info.effects.append(EffectSpawn(effectID: .ef_second_faith))
                info.effects.append(EffectSpawn(effectID: .ef_second_faith_aura))
            }
        case .efst_second_judge:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_judge))
                info.effects.append(EffectSpawn(effectID: .ef_judge_aura))
            }
        case .efst_third_exor_flame:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_third_exor_flame))
                info.effects.append(EffectSpawn(effectID: .ef_third_exor_flame_aura))
            }
        case .efst_mediale:
            if isActive, !usesMinimalEffects {
                info.effects.append(EffectSpawn(effectID: .ef_mediale_votum_loop))
            }
        case .efst_competentia:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_competentia_loop_bottom))
                if !usesMinimalEffects {
                    info.effects.append(EffectSpawn(effectID: .ef_competentia_loop))
                }
                info.effects.append(EffectSpawn(effectID: .ef_status_patk_smatk_up, attachesToStatusSlot: false))
            }
        case .efst_d_machine:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_new_d_machine))
                info.effects.append(EffectSpawn(effectID: .ef_status_res_up, attachesToStatusSlot: false))
            }
        case .efst_gensou:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_ob_gensou, level: 10))
                info.effects.append(EffectSpawn(effectID: .ef_graybody))
            }
        case .efst_c_marker:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_c_maker))
                info.effects.append(EffectSpawn(effectID: .ef_c_maker_1))
            }

        // MARK: - Parameterized & Special Lifecycle Statuses

        case .efst_spellfist:
            if isActive {
                switch values.2 & 0xFF {
                case SkillID.mg_firebolt.rawValue:
                    info.effects.append(EffectSpawn(effectID: .ef_new_spellfist_fire))
                    info.effects.append(EffectSpawn(effectID: .ef_new_spellfist_fire_bottom))
                case SkillID.mg_lightningbolt.rawValue:
                    info.effects.append(EffectSpawn(effectID: .ef_new_spellfist_wind))
                case SkillID.mg_coldbolt.rawValue:
                    info.effects.append(EffectSpawn(effectID: .ef_new_spellfist_water))
                    info.effects.append(EffectSpawn(effectID: .ef_new_spellfist_water_bottom))
                default:
                    break
                }
            }
        case .efst_rollingcutter:
            if isActive, (1...10).contains(values.0) {
                let baseRawValue = usesMinimalEffects ? 0x5BA : 0x513
                info.effects.append(EffectSpawn(effectID: EffectID(rawValue: baseRawValue + values.0)))
            }
        case .efst_propertyundead:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_undeadbody))
            } else {
                info.effects.append(EffectSpawn(effectID: .ef_undeadbody_del, attachesToStatusSlot: false))
            }
        case .efst_killing_aura:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_npc_killing_aura))
            } else {
                info.effects.append(EffectSpawn(effectID: .ef_npc_killing_aura_end, attachesToStatusSlot: false))
            }
        case .efst_climax:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_climax, level: values.0))
            }
        case .efst_e_slash_count:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_eternal_slash_count, level: values.0))
            }
        case .efst_summon1, .efst_summon2, .efst_summon3, .efst_summon4, .efst_summon5:
            if isActive, values.0 != 0 {
                let ballEffectID: EffectID = switch values.0 & 3 {
                case 0: .ef_tetra_vortex_ball_1
                case 1: .ef_tetra_vortex_ball_3
                case 2: .ef_tetra_vortex_ball_2
                default: .ef_tetra_vortex_ball_4
                }
                info.effects.append(EffectSpawn(effectID: ballEffectID))
            }
        case .efst_immune_property_nothing,
             .efst_immune_property_water,
             .efst_immune_property_ground,
             .efst_immune_property_fire,
             .efst_immune_property_wind,
             .efst_immune_property_poison,
             .efst_immune_property_saint,
             .efst_immune_property_darkness,
             .efst_immune_property_telekinesis,
             .efst_immune_property_undead:
            if isActive {
                info.effects.append(EffectSpawn(effectID: EffectID(rawValue: statusID.rawValue + 0x87)))
            }
        case .efst_devil1:
            if isPlayer, isActive, (2...11).contains(values.0) {
                info.effects.append(EffectSpawn(effectID: .ef_blackdevil, attachesToStatusSlot: false))
                info.sounds.append(SoundCue(name: "effect\\_blind.wav"))
                info.effects.append(EffectSpawn(effectID: EffectID(rawValue: values.0 + 0x1D9)))
            }
        case .efst_soulcurse:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_qscaraba_visual))
                info.sounds.append(SoundCue(name: K2L("effect\\s포이즌버스터.wav")))
            }
        case .efst_manhole:
            if isActive {
                info.sounds.append(SoundCue(name: "effect\\manhole.wav"))
                if !isMonster {
                    info.effects.append(EffectSpawn(effectID: .ef_manhole))
                }
            }
        case .efst_marshofabyss:
            info.removesExistingStatusEffects = false
            if isPlayer, isActive {
                info.effects.append(EffectSpawn(effectID: .ef_spr_mash, attachesToStatusSlot: false))
            }
        case .efst_run:
            if !isActive {
                info.effects.append(EffectSpawn(effectID: .ef_stoprun, attachesToStatusSlot: false))
            }
        case .efst_ting:
            info.removesExistingStatusEffects = false
            info.additionalStatusIDsToClear.append(.efst_run)
            info.sounds.append(SoundCue(name: K2L("effect\\T_벽튕김.wav")))
            info.effects.append(EffectSpawn(effectID: .ef_quakebody, attachesToStatusSlot: false))
        case .efst_h_mine_splash:
            info.removesExistingStatusEffects = false
            if isActive {
                info.additionalStatusIDsToClear.append(.efst_c_marker)
                info.effects.append(EffectSpawn(effectID: .ef_rl_explosion, attachesToStatusSlot: false))
            }
        case .efst_e_qd_shot_ready:
            info.removesExistingStatusEffects = false
            info.effects.append(EffectSpawn(effectID: .ef_qd_shot, attachesToStatusSlot: false))

        // MARK: - One-Shot Trigger Statuses

        case .efst_sma_ready:
            info.removesExistingStatusEffects = false
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_sma_ready, attachesToStatusSlot: false))
            }
        case .efst_banding:
            info.removesExistingStatusEffects = false
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_primecharge3))
            }
        case .efst_bo_hell_dusty:
            info.removesExistingStatusEffects = false
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_helltree_dusty, attachesToStatusSlot: false))
            }
        case .efst_firm_faith, .efst_musical_interlude:
            info.removesExistingStatusEffects = false
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_status_res_up, attachesToStatusSlot: false))
            }
        case .efst_powerful_faith:
            info.removesExistingStatusEffects = false
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_status_patk_up, attachesToStatusSlot: false))
            }
        case .efst_spell_enchanting:
            info.removesExistingStatusEffects = false
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_status_smatk_up, attachesToStatusSlot: false))
            }
        case .efst_pre_acies:
            info.removesExistingStatusEffects = false
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_status_crate_up, attachesToStatusSlot: false))
            }
        case .efst_mer_flee, .efst_mer_atk, .efst_mer_hit, .efst_mer_hp, .efst_mer_sp:
            info.removesExistingStatusEffects = false
            info.effects.append(EffectSpawn(effectID: .ef_agiup, attachesToStatusSlot: false))

        // MARK: - Sprite Overlay, Tint & Freeze Statuses

        case .efst_deep_sleep:
            if isActive {
                info.statusSprites.append(.sleep)
            }
        case .efst_handicapstate_deepsilence:
            if isActive {
                info.statusSprites.append(.silence)
            }
        case .efst_handicapstate_lassitude:
            if isActive {
                info.statusSprites.append(.lassitude)
                info.effects.append(EffectSpawn(effectID: .ef_state_lassitude))
            }
        case .efst_handicapstate_misfortune:
            if isActive {
                info.statusSprites.append(.misfortune)
            }
        case .efst_handicapstate_deepblind:
            if isPlayer, isActive {
                info.effects.append(EffectSpawn(effectID: .ef_blind))
            }
        case .efst_handicapstate_holyflame:
            if isActive {
                info.effects.append(EffectSpawn(effectID: .ef_state_holyflame))
                info.targetTint = .set([1.0, 0.0, 0.0])
            } else {
                info.targetTint = .clear
            }
        case .efst_handicapstate_depression:
            info.removesExistingStatusEffects = false
            info.targetTint = isActive ? .set([0.0, 0.0, 1.0]) : .clear
        case .efst_handicapstate_iceexplo:
            info.removesExistingStatusEffects = false
            if isActive {
                info.targetTint = .set([50.0 / 255.0, 150.0 / 255.0, 1.0])
            }
        case .efst_cursedcircle_atker, .efst_cursedcircle_target:
            info.removesExistingStatusEffects = false
            info.freezesMotion = isActive
            info.targetTint = isActive
                ? .set([64.0 / 255.0, 64.0 / 255.0, 64.0 / 255.0])
                : .clear

        // MARK: - Explicit No-Op Statuses (Handled Elsewhere or Visual-Free)

        case .efst_provoke, .efst_endure, .efst_concentration, .efst_hiding, .efst_cloaking,
             .efst_enchantpoison, .efst_poisonreact, .efst_quagmire, .efst_angelus, .efst_blessing,
             .efst_crucis, .efst_inc_agi, .efst_dec_agi, .efst_slowpoison, .efst_impositio,
             .efst_suffragium, .efst_aspersio, .efst_benedictio, .efst_kyrie, .efst_magnificat,
             .efst_gloria, .efst_lexaeterna, .efst_adrenaline, .efst_weaponperfect, .efst_maximize,
             .efst_riding, .efst_falcon, .efst_shout, .efst_brokenarmor, .efst_brokenweapon,
             .efst_weaponproperty, .efst_adrenaline2, .efst_plusattackpower, .efst_plusmagicpower,
             .efst_crystal, .efst_atker_aspd, .efst_atker_movespeed, .efst_angel_protect,
             .efst_electricshocker, .efst_wugrider, .efst_adoramus, .efst_acaraje, .efst_water_screen,
             .efst_head_equipment_effect, .efst_stop, .efst_ske, .efst_illusion,
             .efst_da_black, .efst_trickdead, .efst_all_riding, .efst_monster_transform,
             .efst_kyougaku, .efst_active_monster_transform, .efst_on_push_cart, .efst_clan_info,
             .efst_dress_up, .efst_suhide, .efst_su_stoop, .efst_soulattack, .efst_madogear_type,
             .efst_soullink, .efst_soulshadow, .efst_soulfairy, .efst_soulfalcon, .efst_soulgolem,
             .efst_block:
            info.removesExistingStatusEffects = false

        default:
            info.delegatesToSkillActionHook = true
        }

        return info
    }

    private static func persistentEffectID(for statusID: OfficialStatusChangeID) -> EffectID? {
        switch statusID {
        case .efst_abyss_slayer: .ef_abyss_slayer
        case .efst_akaitsuki: .ef_redlightbody
        case .efst_anti_m_blast: .ef_rl_anti_material_blast
        case .efst_appleidun: .ef_circlepower2
        case .efst_assassincross: .ef_circlepower6
        case .efst_assumptio: .ef_assumptio
        case .efst_assumptio2: .ef_assumptio
        case .efst_assumptio_buff: .ef_assumptio
        case .efst_a_machine: .ef_a_machine
        case .efst_berserk: .ef_redbody
        case .efst_beyond_of_warcry: .ef_stasis
        case .efst_bitescar: .ef_bite_scar
        case .efst_blood_sucker: .ef_redbody
        case .efst_burnt: .ef_npc_burnt
        case .efst_camouflage: .ef_cloaking2
        case .efst_chill: .ef_npc_chill
        case .efst_climax_cryimp: .ef_crystal_impact_buff
        case .efst_cloud_poison: .ef_cloud_poison_body
        case .efst_cold: .ef_coldstatus
        case .efst_curse_b_cube: .ef_npc_curse_of_blue_cube
        case .efst_curse_r_cube: .ef_npc_curse_of_red_cube
        case .efst_dance_with_wug: .ef_circlepower4
        case .efst_da_contract: .ef_m04
        case .efst_deadly_defeasance: .ef_deadly_projection
        case .efst_decoration_of_music: .ef_music_hat
        case .efst_dontforgetme: .ef_decagility
        case .efst_drumbattlefield: .ef_circlepower5
        case .efst_duplelight: .ef_chookgi_n
        case .efst_earthshaker: .ef_earthshaker_body
        case .efst_elemental_veil: .ef_cloaking2
        case .efst_eternalchaos: .ef_enervation7
        case .efst_first_faith_power: .ef_first_faith_power
        case .efst_flashkick: .ef_flash_kick
        case .efst_flowersmoke: .ef_flowersmoke
        case .efst_flower_leaf: .ef_cherryblossom
        case .efst_fortunekiss: .ef_circlepower5
        case .efst_frostmisty: .ef_frostmisty
        case .efst_fstone: .ef_fstone
        case .efst_granitic_armor: .ef_graybody
        case .efst_gravitycontrol: .ef_gravity_control
        case .efst_handicapstate_conflagration: .ef_state_conflagration
        case .efst_handicapstate_crystallization: .ef_state_crystallization
        case .efst_handicapstate_deadlypoison: .ef_state_deadlypoison
        case .efst_handicapstate_frostbite: .ef_state_frostbite
        case .efst_handicapstate_lightningstrike: .ef_state_lightningstrike
        case .efst_handicapstate_swooning: .ef_state_swooning
        case .efst_happiness_star: .ef_happinessstar
        case .efst_hat_effect: .ef_hat_effect
        case .efst_hells_plant_armor: .ef_pok_magic
        case .efst_holy_oil: .ef_oleum_sanctum_loop
        case .efst_humming: .ef_circlepower3
        case .efst_h_mine: .ef_h_mine
        case .efst_illusiondoping: .ef_gn_illusiondoping
        case .efst_intoabyss: .ef_circlepower3
        case .efst_kagemusya: .ef_kagemusya
        case .efst_kaite: .ef_reflectbody
        case .efst_ko_jyumonjikiri: .ef_red_cross
        case .efst_kyomu: .ef_graybody
        case .efst_lerads_dew: .ef_circlepower5
        case .efst_ljosalfar: .ef_ljosalfar
        case .efst_lkconcentration: .ef_lkconcentration
        case .efst_lockon_laser: .ef_magic_circle_1
        case .efst_lunarstance: .ef_lunar_stance
        case .efst_magical_feather: .ef_magical_feather
        case .efst_magicpower: .ef_lightblade
        case .efst_magic_poison: .ef_pinkbody
        case .efst_maple_falls: .ef_maple_falls
        case .efst_marionette: .ef_pinkbody
        case .efst_marionette_master: .ef_pinkbody
        case .efst_marking_use_changemonster: .ef_marking_use_changemonster
        case .efst_maxpain: .ef_yellobody
        case .efst_meikyousisui: .ef_spherewind2
        case .efst_melodyofsink: .ef_lexdivina
        case .efst_mermaid_longing: .ef_mermaid_longing
        case .efst_misty_frost: .ef_new_grandcross
        case .efst_moon: .ef_spherewind2
        case .efst_moonstar: .ef_moonstar
        case .efst_netherworld: .ef_npc_stop
        case .efst_nj_bunsinjyutsu: .ef_bunsinjyutsu
        case .efst_offertorium: .ef_ab_offertorium_ring
        case .efst_oratio: .ef_oratio
        case .efst_poembragi: .ef_circlepower8
        case .efst_powerup: .ef_gumgangnpc
        case .efst_prison: .ef_whiteimprison_state
        case .efst_qscaraba: .ef_qscaraba
        case .efst_ray_of_protection: .ef_all_ray_of_protection
        case .efst_relieve_damage: .ef_tetra_vortex_core_reuse
        case .efst_rg_cconfine_m: .ef_npc_stop2
        case .efst_rg_cconfine_s: .ef_npc_stop2
        case .efst_richmankim: .ef_circlepower4
        case .efst_ringnibelungen: .ef_circlepower7
        case .efst_rokisweil: .ef_enervation7
        case .efst_saturday_night_fever: .ef_enervation7
        case .efst_serviceforyou: .ef_circlepower6
        case .efst_shadowform: .ef_cloaking3
        case .efst_siegfried: .ef_circlepower7
        case .efst_siren: .ef_heartasura
        case .efst_song_of_mana: .ef_circlepower3
        case .efst_soulunity: .ef_soul_unity
        case .efst_soundblend: .ef_sound_blend
        case .efst_sound_of_destruction: .ef_new_soundofdestruction_target
        case .efst_spore_explosion_debuff: .ef_spore_explosion_debuff_body
        case .efst_spritemable: .ef_spritemable
        case .efst_starstance: .ef_star_stance
        case .efst_stealthfield: .ef_cloaking2
        case .efst_strangelights: .ef_strangelights
        case .efst_sunstance: .ef_sun_stance
        case .efst_super_star: .ef_super_star
        case .efst_sv_roottwist: .ef_su_sv_roottwist
        case .efst_telekinesis_intense: .ef_wl_telekinesis_intense
        case .efst_time_accessory: .ef_time_accessory
        case .efst_tunaparty: .ef_tunaparty
        case .efst_universestance: .ef_universe_stance
        case .efst_unlimited_humming_voice: .ef_circlepower3
        case .efst_venomimpress: .ef_venomimpress
        case .efst_whistle: .ef_circlepower3
        case .efst_wideweb: .ef_bottom_spider
        case .efst_windsign: .ef_wind_sign_loop
        case .efst_wugdash: .ef_bunsinjyutsu2
        case .efst_wz_sightblaster: .ef_sight2
        case .efst_zangetsu: .ef_bluelightbody
        default: nil
        }
    }
}
