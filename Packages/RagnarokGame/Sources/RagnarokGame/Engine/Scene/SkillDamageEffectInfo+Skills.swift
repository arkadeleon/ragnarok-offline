//
//  SkillDamageEffectInfo+Skills.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokEffects

extension SkillDamageEffectInfo {
    mutating func appendSkillEffects(for skillID: SkillID, hitCount: Int, usesMinimalEffects: Bool) {
        switch skillID {
        case .ac_shower:
            spawnsArrowShower = true
        case .kn_pierce:
            effects.append(EffectSpawn(effectID: .ef_pierceself, anchor: .source, count: hitCount))
        case .wz_jupitel:
            effects.append(EffectSpawn(effectID: .ef_yufitel, anchor: .sourceToTarget))
        case .wz_earthspike:
            effects.append(EffectSpawn(effectID: .ef_earthspike, anchor: .target))
        case .wz_waterball:
            effects.append(EffectSpawn(effectID: .ef_waterball2, anchor: .sourceToTarget))
        case .kn_spearboomerang:
            effects.append(EffectSpawn(effectID: .ef_spearbmr, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_spearbmrself, anchor: .source))
        case .kn_bowlingbash:
            effects.append(EffectSpawn(effectID: .ef_bowlingself, anchor: .source))
        case .kn_brandishspear:
            effects.append(EffectSpawn(effectID: .ef_brandishspear, anchor: .target))
        case .kn_spearstab:
            effects.append(EffectSpawn(effectID: .ef_spearstabself, anchor: .sourceToTarget))
        case .as_grimtooth:
            effects.append(EffectSpawn(effectID: .ef_grimtooth, anchor: .sourceToTarget))
        case .as_sonicblow:
            effects.append(EffectSpawn(effectID: .ef_sonicblow, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_sonicblow2, anchor: .source))
        case .pr_turnundead:
            effects.append(EffectSpawn(effectID: .ef_turnundead, anchor: .sourceToTarget))
        case .mg_fireball:
            effects.append(EffectSpawn(effectID: .ef_fireball, anchor: .sourceToTarget))
        case .mg_frostdiver:
            effects.append(EffectSpawn(effectID: .ef_frostdiver, anchor: .sourceToTarget))
        case .mg_coldbolt:
            effects.append(EffectSpawn(effectID: .ef_icearrow, anchor: .target, count: hitCount))
        case .mg_firebolt:
            effects.append(EffectSpawn(effectID: .ef_firearrow, anchor: .target, count: hitCount))
        case .mg_lightningbolt:
            effects.append(EffectSpawn(effectID: .ef_lightbolt, anchor: .target, count: hitCount))
        case .mg_thunderstorm:
            effects.append(EffectSpawn(effectID: .ef_thunderstorm, anchor: .target))
        case .mc_cartrevolution:
            effects.append(EffectSpawn(effectID: .ef_cartrevolution, anchor: .source))
        case .npc_rangeattack:
            effects.append(EffectSpawn(effectID: .ef_spearbmr, anchor: .sourceToTarget))
        case .cr_grandcross:
            effects.append(EffectSpawn(effectID: .ef_grandcross, anchor: .source))
        case .cr_shieldcharge:
            effects.append(EffectSpawn(effectID: .ef_shieldcharge, anchor: .target))
        case .cr_shieldboomerang:
            effects.append(EffectSpawn(effectID: .ef_shieldboomerang, anchor: .sourceToTarget))
        case .rg_backstap:
            effects.append(EffectSpawn(effectID: .ef_backstap, anchor: .sourceToTarget))
        case .am_acidterror:
            effects.append(EffectSpawn(effectID: .ef_throwitem, anchor: .sourceToTarget))
        case .tf_sprinklesand:
            effects.append(EffectSpawn(effectID: .ef_sprinklesand, anchor: .target))
        case .tf_throwstone:
            effects.append(EffectSpawn(effectID: .ef_throwitem3, anchor: .sourceToTarget))
        case .mo_tripleattack:
            effects.append(EffectSpawn(effectID: .ef_tripleattack, anchor: .sourceToTarget))
        case .mo_fingeroffensive:
            effects.append(EffectSpawn(effectID: .ef_tanji, anchor: .sourceToTarget, count: hitCount))
        case .mo_investigate:
            effects.append(EffectSpawn(effectID: .ef_teihit2, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_chimto, anchor: .sourceToTarget))
        case .al_heal:
            effects.append(EffectSpawn(effectID: .ef_heal3, anchor: .target))
        case .mo_extremityfist:
            shakesCamera = true
            sounds.append(SoundCue(name: K2L("effect\\mon_아수라 패황권.wav")))
            effects.append(EffectSpawn(effectID: .ef_teihit1x, anchor: .target))
        case .npc_darkthunder:
            effects.append(EffectSpawn(effectID: .ef_yufitel, anchor: .sourceToTarget))
        case .ws_carttermination:
            effects.append(EffectSpawn(effectID: .ef_cartter, anchor: .target))
        case .lk_spiralpierce:
            effects.append(EffectSpawn(effectID: .ef_magnum2, anchor: .target))
        case .npc_granddarkness:
            effects.append(EffectSpawn(effectID: .ef_grandcross2, anchor: .source))
        case .cr_holycross, .npc_darkcross:
            effects.append(EffectSpawn(effectID: .ef_holycross, anchor: .target))
        case .pa_shieldchain:
            effects.append(EffectSpawn(effectID: .ef_shieldboomerang3, anchor: .target))
        case .itm_tomahawk:
            effects.append(EffectSpawn(effectID: .ef_shieldboomerang2, anchor: .sourceToTarget))
        case .nj_syuriken:
            effects.append(EffectSpawn(effectID: .ef_throwitem7, anchor: .sourceToTarget))
        case .nj_kunai:
            effects.append(EffectSpawn(effectID: .ef_throwitem8, anchor: .sourceToTarget))
        case .nj_huuma:
            effects.append(EffectSpawn(effectID: .ef_throwitem9, anchor: .sourceToTarget))
        case .nj_zenynage:
            effects.append(EffectSpawn(effectID: .ef_throwitem10, anchor: .sourceToTarget))
        case .nj_kouenka:
            effects.append(EffectSpawn(effectID: .ef_kouenka, anchor: .target))
        case .nj_hyousensou:
            effects.append(EffectSpawn(effectID: .ef_hyousensou, anchor: .target))
        case .nj_huujin:
            effects.append(EffectSpawn(effectID: .ef_stin4, anchor: .sourceToTarget, count: hitCount))
        case .nj_kamaitachi:
            effects.append(EffectSpawn(effectID: .ef_stin5, anchor: .sourceToTarget))
        case .gs_fling:
            effects.append(EffectSpawn(effectID: .ef_red_hit, anchor: .target))
        case .nj_kirikage:
            effects.append(EffectSpawn(effectID: .ef_kirikage, anchor: .target))
        case .nj_kasumikiri:
            effects.append(EffectSpawn(effectID: .ef_kasumikiri, anchor: .target))
        case .nj_issen:
            effects.append(EffectSpawn(effectID: .ef_issen, anchor: .target))
        case .gs_piercingshot:
            effects.append(EffectSpawn(effectID: .ef_chemical4, anchor: .sourceToTarget))
        case .gs_dust:
            effects.append(EffectSpawn(effectID: .ef_bash3d5, anchor: .target))
        case .gs_fullbuster:
            effects.append(EffectSpawn(effectID: .ef_m02, anchor: .sourceToTarget))
        case .gs_rapidshower:
            effects.append(EffectSpawn(effectID: .ef_rapidshower, anchor: .target))
        case .gs_magicalbullet:
            effects.append(EffectSpawn(effectID: .ef_magicalbullet, anchor: .target))
        case .gs_tracking:
            effects.append(EffectSpawn(effectID: .ef_tracking, anchor: .target))
        case .gs_tripleaction:
            effects.append(EffectSpawn(effectID: .ef_tripleaction, anchor: .target))
        case .gs_bullseye:
            effects.append(EffectSpawn(effectID: .ef_bullseye, anchor: .target))
        case .gs_spreadattack:
            effects.append(EffectSpawn(effectID: .ef_spreadattack, anchor: .sourceToTarget))
        case .pa_pressure:
            effects.append(EffectSpawn(effectID: .ef_pressure, anchor: .target))
        case .lk_headcrush:
            effects.append(EffectSpawn(effectID: .ef_bash3d3, anchor: .source))
        case .lk_jointbeat:
            effects.append(EffectSpawn(effectID: .ef_bash3d4, anchor: .source))
        case .pa_sacrifice:
            effects.append(EffectSpawn(effectID: .ef_bash3d, anchor: .source))
        case .asc_breaker:
            effects.append(EffectSpawn(effectID: .ef_soulbreaker, anchor: .sourceToTarget))
        case .hw_magiccrasher:
            effects.append(EffectSpawn(effectID: .ef_magiccrasher, anchor: .target))
        case .hw_napalmvulcan:
            effects.append(EffectSpawn(effectID: .ef_napalmvalcan, anchor: .target))
        case .sn_falconassault:
            effects.append(EffectSpawn(effectID: .ef_falconassault, anchor: .target))
        case .sn_sharpshooting:
            effects.append(EffectSpawn(effectID: .ef_tripleattack2, anchor: .sourceToTarget))
        case .cg_arrowvulcan:
            effects.append(EffectSpawn(effectID: .ef_tripleattack3, anchor: .sourceToTarget))
        case .npc_shieldbrake:
            effects.append(EffectSpawn(effectID: .ef_stripshield, anchor: .target))
        case .npc_armorbrake:
            effects.append(EffectSpawn(effectID: .ef_striparmor, anchor: .target))
        case .npc_helmbrake:
            effects.append(EffectSpawn(effectID: .ef_striphelm, anchor: .target))
        case .tk_downkick:
            effects.append(EffectSpawn(effectID: .ef_pressedbody, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_hitline6, anchor: .target))
        case .tk_turnkick:
            effects.append(EffectSpawn(effectID: .ef_spinedbody2, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_hitline4, anchor: .target))
        case .tk_jumpkick:
            effects.append(EffectSpawn(effectID: .ef_jumpkick, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_chemical3, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_quakebody2, anchor: .target))
        case .sl_stin:
            effects.append(EffectSpawn(effectID: .ef_stin, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_quakebody3, anchor: .target))
        case .sl_stun:
            effects.append(EffectSpawn(effectID: .ef_stin3, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_hitline4, anchor: .target))
        case .sl_sma:
            effects.append(EffectSpawn(effectID: .ef_4waybody, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_stin2, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_hitline6, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_hittexture, anchor: .target))
        case .npc_criticalwound:
            effects.append(EffectSpawn(effectID: .ef_criticalwound, anchor: .target))
        case .npc_slowcast:
            effects.append(EffectSpawn(effectID: .ef_npc_slowcast, anchor: .target))
        case .npc_stoneskin:
            effects.append(EffectSpawn(effectID: .ef_keeping, anchor: .source))
        case .npc_antimagic:
            effects.append(EffectSpawn(effectID: .ef_guard3, anchor: .source))
        case .npc_firebreath:
            sounds.append(SoundCue(name: "effect\\EF_FireWall.wav"))
        case .npc_widestone, .npc_widestone2:
            sounds.append(SoundCue(name: "_stonecurse.wav"))
        case .npc_widesleep, .npc_widesleep2:
            sounds.append(SoundCue(name: "effect\\widesleep.wav"))
        case .npc_wideconfuse, .npc_wideconfuse2:
            sounds.append(SoundCue(name: "amon_ra_die01.wav"))
            effects.append(EffectSpawn(effectID: .ef_wideconfuse, anchor: .source))
        case .npc_widesight:
            effects.append(EffectSpawn(effectID: .ef_sight, anchor: .source))
        case .npc_dragonfear:
            effects.append(EffectSpawn(effectID: .ef_dragonfear, anchor: .source))
        case .npc_widebleeding, .npc_widebleeding2:
            effects.append(EffectSpawn(effectID: .ef_bleeding, anchor: .source))
        case .npc_pulsestrike, .npc_pulsestrike2:
            effects.append(EffectSpawn(effectID: .ef_soulbreaker2, anchor: .source))
        case .npc_earthquake, .npc_earthquake_k:
            effects.append(EffectSpawn(effectID: .ef_npc_earthquake, anchor: .source))
        case .npc_dancingblade_atk:
            effects.append(EffectSpawn(effectID: .ef_dance_blade_atk, anchor: .target))
        case .npc_darkpiercing:
            sounds.append(SoundCue(name: "effect\\LG_CANNONSPEAR.wav"))
            effects.append(EffectSpawn(effectID: .ef_darkpiercing, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_darkpiercing, anchor: .targetToSource))
        case .npc_maxpain:
            effects.append(EffectSpawn(effectID: .ef_maxpain, anchor: .source))
        case .as_venomknife:
            effects.append(EffectSpawn(effectID: .ef_throwitem6, anchor: .sourceToTarget))
        case .rk_hundredspear:
            effects.append(EffectSpawn(effectID: .ef_chimto2, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_chemical2dash2, anchor: .sourceToTarget))
        case .gc_phantommenace:
            sounds.append(SoundCue(name: K2L("effect\\mon_맹룡과강.wav")))
            effects.append(EffectSpawn(effectID: .ef_purplebody, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_gumgang4, anchor: .source))
        case .gc_venompressure:
            sounds.append(SoundCue(name: "effect\\EF_PoisonAttack.wav"))
            effects.append(EffectSpawn(effectID: .ef_purplebody, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_m07, anchor: .target))
        case .gc_weaponcrush:
            effects.append(EffectSpawn(effectID: .ef_rg_coin4, anchor: .target))
        case .gc_crossripperslasher:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_mineffect_crossripperslasher, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_crossripperslasher, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_stin6, anchor: .sourceToTarget))
                effects.append(EffectSpawn(effectID: .ef_quakebody3, anchor: .target))
            } else {
                effects.append(EffectSpawn(effectID: .ef_mineffect_crossripperslasher, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_crossripperslasher, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_stin6, anchor: .sourceToTarget))
                effects.append(EffectSpawn(effectID: .ef_quakebody3, anchor: .target))
            }
        case .gc_darkillusion:
            effects.append(EffectSpawn(effectID: .ef_jumpkick, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_chemical3, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_quakebody2, anchor: .target))
        case .gc_crossimpact:
            effects.append(EffectSpawn(effectID: .ef_new_crossimpact, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_crossimpact_hit, anchor: .sourceToTarget))
        case .ra_sensitivekeen:
            sounds.append(SoundCue(name: "were_wolf_attack.wav"))
        case .wl_summon_atk_fire:
            effects.append(EffectSpawn(effectID: .ef_firehit, anchor: .target))
        case .wl_summon_atk_wind:
            effects.append(EffectSpawn(effectID: .ef_windhit, anchor: .target))
        case .wl_summon_atk_water:
            effects.append(EffectSpawn(effectID: .ef_coldhit, anchor: .target))
        case .wl_summon_atk_ground:
            effects.append(EffectSpawn(effectID: .ef_earthhit, anchor: .target))
        case .wl_tetravortex_fire:
            effects.append(EffectSpawn(effectID: .ef_tetra, anchor: .sourceToTarget))
        case .ra_wugbite:
            sounds.append(SoundCue(name: "wug_bite.wav"))
        case .ra_wugstrike:
            sounds.append(SoundCue(name: "wug_strike.wav"))
        case .ra_aimedbolt:
            effects.append(EffectSpawn(effectID: .ef_new_aimedbolt_end, anchor: .target))
        case .npc_arrowstorm, .ra_arrowstorm:
            sounds.append(SoundCue(name: "arrowstorm.wav"))
        case .ra_detonator:
            effects.append(EffectSpawn(effectID: .ef_concentration2, anchor: .source))
        case .rk_crushstrike:
            shakesCamera = true
            sounds.append(SoundCue(name: "_enemy_hit_wind2.wav"))
            effects.append(EffectSpawn(effectID: .ef_m07, anchor: .target))
        case .wl_chainlightning, .wl_chainlightning_atk:
            effects.append(EffectSpawn(effectID: .ef_new_chainlightning_target, anchor: .target))
        case .rk_sonicwave:
            sounds.append(SoundCue(name: K2L("effect\\기공포.wav")))
            effects.append(EffectSpawn(effectID: .ef_heal_n, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_new_sonicwave, anchor: .sourceToTarget))
        case .ab_duplelight_melee, .ab_duplelight_magic:
            effects.append(EffectSpawn(effectID: .ef_tanji, anchor: .sourceToTarget, count: hitCount))
        case .ab_judex:
            sounds.append(SoundCue(name: "effect\\AB_judex.wav"))
            effects.append(EffectSpawn(effectID: .ef_new_judex_cast, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_judex_cast_bottom, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_judex_target, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_judex_target_bottom, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_judex_light, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_judex_light_bottom, anchor: .source))
        case .ab_adoramus:
            if usesMinimalEffects {
                sounds.append(SoundCue(name: "effect\\AB_adoramus.wav"))
                effects.append(EffectSpawn(effectID: .ef_mineffect_adoramus, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_adoramus_bottom, anchor: .target))
            } else {
                sounds.append(SoundCue(name: "effect\\AB_adoramus.wav"))
                effects.append(EffectSpawn(effectID: .ef_new_adoramus, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_adoramus_bottom, anchor: .target))
            }
        case .wl_crimsonrock:
            if usesMinimalEffects {
                sounds.append(SoundCue(name: "crimson_r.wav", anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_mineffect_crimsonrock, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_crimsonrock_bottom, anchor: .target))
            } else {
                sounds.append(SoundCue(name: "crimson_r.wav", anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_crimsonrock, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_crimsonrock_bottom, anchor: .target))
            }
        case .wl_hellinferno:
            effects.append(EffectSpawn(effectID: .ef_new_hellinferno, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_hellinferno_bottom, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_hellinferno_sub, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_hellinferno_sub_bottom, anchor: .source))
        case .nc_boostknuckle:
            sounds.append(SoundCue(name: K2L("effect\\맹호경파산.wav")))
            effects.append(EffectSpawn(effectID: .ef_fireball3, anchor: .sourceToTarget))
        case .wm_metalicsound:
            sounds.append(SoundCue(name: "effect\\metalic.wav"))
            effects.append(EffectSpawn(effectID: .ef_new_metallicsound_line, anchor: .sourceToTarget))
        case .npc_poison_buster, .so_poison_buster:
            sounds.append(SoundCue(name: K2L("effect\\S포이즌버스터.wav")))
            effects.append(EffectSpawn(effectID: .ef_spr_lightprint2, anchor: .target))
        case .lg_hesperuslit:
            sounds.append(SoundCue(name: "effect\\LG_HESPERUSLIT.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_blueline, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_groundshake, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_pressure2, anchor: .target))
        case .lg_piety:
            effects.append(EffectSpawn(effectID: .ef_benedictio, anchor: .target))
        case .lg_moonslasher:
            sounds.append(SoundCue(name: "effect\\LG_MOONSLASHER.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_spinmove, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_beginspell6, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_bash3d6, anchor: .source))
        case .lg_rageburst:
            sounds.append(SoundCue(name: "effect\\LG_RAGEBURST.wav"))
            effects.append(EffectSpawn(effectID: .ef_beginspell6, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_bash3d2, anchor: .source))
        case .lg_pinpointattack:
            effects.append(EffectSpawn(effectID: .ef_rg_coin7, anchor: .sourceToTarget))
        case .lg_shieldpress:
            effects.append(EffectSpawn(effectID: .ef_pressure2, anchor: .source))
        case .lg_trample:
            shakesCamera = true
            sounds.append(SoundCue(name: "effect\\LG_TRAMPLE.wav"))
            effects.append(EffectSpawn(effectID: .ef_groundshake2, anchor: .source))
        case .lg_banishingpoint:
            if usesMinimalEffects {
                sounds.append(SoundCue(name: "effect\\LG_BANISHINGPOINT.wav"))
                effects.append(EffectSpawn(effectID: .ef_mineffect_banishingpoint_target, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_banishingpoint_target_bottom, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_banishingpoint_cast, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_mineffect_banishingpoint_cast_bottom, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_banishingpoint_cast, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_banishingpoint_cast_bottom, anchor: .source))
            } else {
                sounds.append(SoundCue(name: "effect\\LG_BANISHINGPOINT.wav"))
                effects.append(EffectSpawn(effectID: .ef_new_banishingpoint_target, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_banishingpoint_target_bottom, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_banishingpoint_cast, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_mineffect_banishingpoint_cast_bottom, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_banishingpoint_cast, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_banishingpoint_cast_bottom, anchor: .source))
            }
        case .lg_cannonspear:
            if usesMinimalEffects {
                sounds.append(SoundCue(name: "effect\\LG_CANNONSPEAR.wav"))
                effects.append(EffectSpawn(effectID: .ef_mineffect_cannon_spear_bottom, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_tripleattack, anchor: .sourceToTarget))
            } else {
                sounds.append(SoundCue(name: "effect\\LG_CANNONSPEAR.wav"))
                effects.append(EffectSpawn(effectID: .ef_new_cannon_spear_bottom, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_tripleattack, anchor: .sourceToTarget))
            }
        case .sr_gateofhell:
            sounds.append(SoundCue(name: "effect\\SR_GATEOFHELL.wav"))
            effects.append(EffectSpawn(effectID: .ef_new_gateofhell_target, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_gateofhell, anchor: .sourceToTarget))
        case .sr_assimilatepower:
            sounds.append(SoundCue(name: K2L("effect\\흡기.wav")))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
        case .sr_knucklearrow:
            sounds.append(SoundCue(name: "effect\\SR_KNUCKLEARROW.wav"))
            effects.append(EffectSpawn(effectID: .ef_jumpkick, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_chemical3s, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_quakebody2, anchor: .target))
        case .wm_great_echo:
            shakesCamera = true
            sounds.append(SoundCue(name: "effect\\LG_EARTHDRIVE.wav"))
            effects.append(EffectSpawn(effectID: .ef_chemical_v3, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_spinedbody2, anchor: .target))
        case .lg_earthdrive:
            sounds.append(SoundCue(name: "effect\\LG_EARTHDRIVE.wav"))
        case .wm_sound_of_destruction:
            sounds.append(SoundCue(name: "effect\\metalic.wav"))
            effects.append(EffectSpawn(effectID: .ef_rg_coin6, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_4waybody, anchor: .target))
        case .wm_reverberation:
            sounds.append(SoundCue(name: "effect\\REVERBERATION.wav"))
            effects.append(EffectSpawn(effectID: .ef_new_reverberation, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_reverberation_note, anchor: .target))
        case .npc_fatalmenace:
            effects.append(EffectSpawn(effectID: .ef_new_fatal_menace_cast, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_fatal_menace_cast_bottom, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_fatal_menace, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_fatal_menace_bottom, anchor: .target))
        case .sc_triangleshot:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_mineffect_triangleshot, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_triangleshot_bottom, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_triangleshot_arrow, anchor: .target))
            } else {
                effects.append(EffectSpawn(effectID: .ef_new_triangleshot, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_triangleshot_bottom, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_triangleshot_arrow, anchor: .target))
            }
        case .nc_analyze:
            effects.append(EffectSpawn(effectID: .ef_nc_anal, anchor: .target))
        case .nc_magneticfield:
            effects.append(EffectSpawn(effectID: .ef_electric3, anchor: .source))
        case .nc_infraredscan:
            effects.append(EffectSpawn(effectID: .ef_detect4, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_infraredscan, anchor: .source))
        case .nc_vulcanarm:
            effects.append(EffectSpawn(effectID: .ef_new_vulcanarm, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_vulcanarm_bottom, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_vulcanarm_shothole, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_vulcanwav, anchor: .source))
        case .nc_pilebunker:
            shakesCamera = true
            sounds.append(SoundCue(name: K2L("effect\\맹호경파산.wav")))
        case .nc_axetornado:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_mineffect_axetornado, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_mineffect_axetornado_bottom, anchor: .source))
            } else {
                effects.append(EffectSpawn(effectID: .ef_new_axetornado, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_axetornado_bottom, anchor: .source))
            }
        case .nc_powerswing:
            effects.append(EffectSpawn(effectID: .ef_new_powerswing_bottom, anchor: .target))
        case .nc_axeboomerang:
            effects.append(EffectSpawn(effectID: .ef_new_axeboomerang, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_new_axeboomerang_hit, anchor: .target))
        case .sr_gentletouch_quiet:
            sounds.append(SoundCue(name: K2L("effect\\mon_탄지신통.wav")))
            effects.append(EffectSpawn(effectID: .ef_bash3d6, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
        case .sr_dragoncombo:
            sounds.append(SoundCue(name: "effect\\SR_DRAGONCOMBO.wav"))
            effects.append(EffectSpawn(effectID: .ef_bash3d6, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
        case .sr_tigercannon:
            sounds.append(SoundCue(name: "effect\\SR_TIGERCANNON.wav"))
            effects.append(EffectSpawn(effectID: .ef_teihit1t, anchor: .target))
        case .sr_skynetblow:
            sounds.append(SoundCue(name: "effect\\SR_SKYNETBLOW.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_spinmove, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_red_hit, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_quakebody3, anchor: .target))
        case .sr_rampageblaster:
            if usesMinimalEffects {
                sounds.append(SoundCue(name: "effect\\SR_RAMPAGEBLASTER.wav"))
                effects.append(EffectSpawn(effectID: .ef_mineffect_rampageblaster, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_mineffect_rampageblaster_bottom, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_magnum_break, anchor: .source))
            } else {
                sounds.append(SoundCue(name: "effect\\SR_RAMPAGEBLASTER.wav"))
                effects.append(EffectSpawn(effectID: .ef_new_rampageblaster, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_rampageblaster_bottom, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            }
        case .tk_counter, .sj_flashkick:
            effects.append(EffectSpawn(effectID: .ef_kickedbody, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_hitline5, anchor: .targetToSource))
        case .npc_dragonbreath, .rk_dragonbreath, .rk_dragonbreath_water:
            sounds.append(SoundCue(name: "dragon_breath.wav"))
        case .sp_swhoo:
            effects.append(EffectSpawn(effectID: .ef_4waybody, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_stin_black, anchor: .sourceToTarget))
            effects.append(EffectSpawn(effectID: .ef_hitline6, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_hitbody, anchor: .target))
        case .sj_prominencekick:
            effects.append(EffectSpawn(effectID: .ef_solar_explosion, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_hitline4, anchor: .target))
        case .su_sv_stemspear:
            effects.append(EffectSpawn(effectID: .ef_su_sv_stemspear, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_su_sv_stemspear_effect, anchor: .source))
        case .mt_a_machine:
            sounds.append(SoundCue(name: "effect\\MT_A_MACHINE.wav"))
        case .su_svg_spirit:
            effects.append(EffectSpawn(effectID: .ef_su_svg_spirit_effect, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_su_svg_spirit, anchor: .target))
        case .hfli_moon:
            effects.append(EffectSpawn(effectID: .ef_hflimoon1, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_hflimoon2, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_hflimoon3, anchor: .target))
        case .mh_sonic_craw:
            effects.append(EffectSpawn(effectID: .ef_sonic_claw, anchor: .target))
        case .mh_tinder_breaker, .mh_cbc, .mh_eqc:
            effects.append(EffectSpawn(effectID: .ef_tinder_breaker, anchor: .target))
        case .mh_midnight_frenzy:
            effects.append(EffectSpawn(effectID: .ef_midnight_frenzy, anchor: .target))
        case .mh_eraser_cutter:
            effects.append(EffectSpawn(effectID: .ef_eraser_cutter, anchor: .target))
        case .hfli_sbr44:
            effects.append(EffectSpawn(effectID: .ef_hflimoon3, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_4waybody, anchor: .target))
        case .mer_invincibleoff2:
            effects.append(EffectSpawn(effectID: .ef_invincibleoff2, anchor: .target))
        case .mh_xeno_slasher:
            effects.append(EffectSpawn(effectID: .ef_xeno_slasher, anchor: .sourceToTarget))
        case .el_circle_of_fire:
            effects.append(EffectSpawn(effectID: .ef_reflectshield, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_guard, anchor: .target))
        case .el_stone_rain:
            effects.append(EffectSpawn(effectID: .ef_rain_particle2, anchor: .target))
        case .el_hurricane:
            effects.append(EffectSpawn(effectID: .ef_spinedbody2, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_stormkick2, anchor: .target))
        case .el_wind_slash:
            sounds.append(SoundCue(name: K2L("effect\\기공포.wav")))
            effects.append(EffectSpawn(effectID: .ef_heal_n2, anchor: .sourceToTarget))
        case .el_tidal_weapon:
            effects.append(EffectSpawn(effectID: .ef_waterball3, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_chemical3, anchor: .sourceToTarget))
        case .el_water_screw:
            effects.append(EffectSpawn(effectID: .ef_spr_lightprint3, anchor: .target))
        case .el_ice_needle:
            effects.append(EffectSpawn(effectID: .ef_icearrow, anchor: .target, count: hitCount))
        case .el_fire_arrow:
            effects.append(EffectSpawn(effectID: .ef_firearrow, anchor: .target, count: hitCount))
        case .el_fire_bomb:
            sounds.append(SoundCue(name: K2L("effect\\화염진.wav")))
            effects.append(EffectSpawn(effectID: .ef_fireball, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_magnumbreak, anchor: .target))
        case .el_fire_wave:
            sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
            effects.append(EffectSpawn(effectID: .ef_spr_lightprint, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_magnumbreak, anchor: .target))
        case .el_solid_skin:
            effects.append(EffectSpawn(effectID: .ef_keeping, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_keeping, anchor: .target))
        case .el_wind_step:
            effects.append(EffectSpawn(effectID: .ef_portal4, anchor: .target))
        case .el_water_screen:
            effects.append(EffectSpawn(effectID: .ef_bluecasting, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_bluecasting, anchor: .target))
        case .el_typoon_mis:
            sounds.append(SoundCue(name: K2L("effect\\맹호경파산.wav")))
            effects.append(EffectSpawn(effectID: .ef_fireball6, anchor: .sourceToTarget))
        case .el_aquaplay:
            sounds.append(SoundCue(name: "effect\\EF_FrostDiver2.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_aquaplay, anchor: .target))
        case .el_cooler:
            sounds.append(SoundCue(name: "effect\\EF_FrostDiver.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_cooler, anchor: .target))
        case .el_chilly_air:
            sounds.append(SoundCue(name: "effect\\EF_IceArrow1.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang5, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_groundshake, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_chilly_air, anchor: .target))
        case .el_petrology:
            sounds.append(SoundCue(name: "_stonecurse.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang9, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_petrology, anchor: .target))
        case .el_cursed_soil:
            sounds.append(SoundCue(name: "evil_cloud_hermit_attack.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang9, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_cursed_soil, anchor: .target))
        case .el_upheaval:
            shakesCamera = true
            sounds.append(SoundCue(name: "effect\\wizard_earthspike.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang9, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_upheaval, anchor: .target))
        case .el_gust:
            sounds.append(SoundCue(name: "effect\\EF_ThunderStorm.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang8, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_gust, anchor: .target))
        case .el_blast:
            sounds.append(SoundCue(name: "effect\\EF_LightBolt1.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang8, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_blast, anchor: .target))
        case .el_wild_storm:
            shakesCamera = true
            sounds.append(SoundCue(name: "effect\\EF_LightBolt3.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang8, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_wild_storm, anchor: .target))
        case .el_pyrotechnic:
            sounds.append(SoundCue(name: "effect\\EF_FireWall.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang7, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_pyrotechnic, anchor: .target))
        case .el_heater:
            sounds.append(SoundCue(name: "effect\\ef_firehit.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang7, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_heater, anchor: .target))
        case .el_tropic:
            shakesCamera = true
            sounds.append(SoundCue(name: "effect\\EF_FireArrow1.wav"))
            effects.append(EffectSpawn(effectID: .ef_gumgang7, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_el_tropic, anchor: .target))
        default:
            break
        }
    }

    mutating func appendNotifySkillEffects(for skillID: SkillID, usesMinimalEffects: Bool) {
        switch skillID {
        case .npc_rayofgenesis, .lg_rayofgenesis:
            effects.append(EffectSpawn(effectID: .ef_new_rayofgenesis_hit, anchor: .target))
        case .wm_metalicsound:
            effects.append(EffectSpawn(effectID: .ef_new_metallicsound_hit, anchor: .target))
        case .npc_comet:
            effects.append(EffectSpawn(effectID: .ef_meteorstorm, anchor: .target))
        case .npc_widecriticalwound:
            effects.append(EffectSpawn(effectID: .ef_wide_critical_wound, anchor: .source))
            effects.append(EffectSpawn(effectID: .ef_wide_critical_wound, anchor: .target))
        case .npc_helljudgement, .npc_helljudgement2:
            effects.append(EffectSpawn(effectID: .ef_devil, anchor: .target))
        case .rk_deathbound:
            effects.append(EffectSpawn(effectID: .ef_sui_explosion, anchor: .target))
        case .wl_comet:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_mineffect_comet, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_comet_bottom, anchor: .target))
            } else {
                effects.append(EffectSpawn(effectID: .ef_new_comet, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_comet_bottom, anchor: .target))
            }
        case .so_varetyr_spear:
            effects.append(EffectSpawn(effectID: .ef_new_varetyrspear, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_varetyrspear_bottom, anchor: .target))
        case .gn_cartcannon:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_mineffect_cart_cannon_fire_bottom, anchor: .source, delay: 0.2))
                effects.append(EffectSpawn(effectID: .ef_mineffect_cart_cannon_explosion, anchor: .target, delay: 0.4))
                effects.append(EffectSpawn(effectID: .ef_mineffect_cart_cannon_explosion_bottom, anchor: .target, delay: 0.4))
            } else {
                effects.append(EffectSpawn(effectID: .ef_new_cart_cannon_fire, anchor: .source, delay: 0.2))
                effects.append(EffectSpawn(effectID: .ef_new_cart_cannon_fire_bottom, anchor: .source, delay: 0.2))
                effects.append(EffectSpawn(effectID: .ef_new_cart_cannon_explosion, anchor: .target, delay: 0.4))
                effects.append(EffectSpawn(effectID: .ef_new_cart_cannon_explosion_bottom, anchor: .target, delay: 0.4))
            }
        case .abc_unlucky_rush:
            effects.append(EffectSpawn(effectID: .ef_unlucky_rush, anchor: .source))
        case .mh_glanzen_spies:
            effects.append(EffectSpawn(effectID: .ef_glanzen_spies, anchor: .source))
        case .as_splasher:
            effects.append(EffectSpawn(effectID: .ef_splasher, anchor: .target))
        case .npc_dragonbreath, .rk_dragonbreath:
            if usesMinimalEffects {
                sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
                effects.append(EffectSpawn(effectID: .ef_mineffect_dragonbreath_bomb, anchor: .target, delay: 0.35))
            } else {
                sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
                effects.append(EffectSpawn(effectID: .ef_new_dragonbreath_bomb, anchor: .target, delay: 0.35))
                effects.append(EffectSpawn(effectID: .ef_new_dragonbreath_bomb_bottom, anchor: .target, delay: 0.35))
            }
        case .rk_dragonbreath_water:
            if usesMinimalEffects {
                sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
                effects.append(EffectSpawn(effectID: .ef_mineffect_dragonbreath_water_bomb, anchor: .target, delay: 0.35))
            } else {
                sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
                effects.append(EffectSpawn(effectID: .ef_new_dragonbreath_water_bomb, anchor: .target, delay: 0.35))
                effects.append(EffectSpawn(effectID: .ef_new_dragonbreath_water_bomb_bottom, anchor: .target, delay: 0.35))
            }
        case .rk_windcutter:
            effects.append(EffectSpawn(effectID: .ef_new_windcutter_target, anchor: .target))
        case .ra_electricshocker:
            sounds.append(SoundCue(name: "effect\\hunter_shockwavetrap.wav"))
            effects.append(EffectSpawn(effectID: .ef_shockwavehit, anchor: .target))
        case .nc_flamelauncher:
            sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
            effects.append(EffectSpawn(effectID: .ef_m01, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_firehit, anchor: .target))
        case .nc_armscannon:
            if usesMinimalEffects {
                sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
                effects.append(EffectSpawn(effectID: .ef_mineffect_armscannon_explosion, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_mineffect_armscannon_explosion_bottom, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_mineffect_armscannon_explosion, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_armscannon_explosion_bottom, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_armscannon_explosion, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_armscannon_explosion_bottom, anchor: .target))
            } else {
                sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
                effects.append(EffectSpawn(effectID: .ef_new_armscannon_explosion, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_new_armscannon_explosion_bottom, anchor: .source))
                effects.append(EffectSpawn(effectID: .ef_mineffect_armscannon_explosion, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_armscannon_explosion_bottom, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_armscannon_explosion, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_armscannon_explosion_bottom, anchor: .target))
            }
        case .ra_clusterbomb:
            sounds.append(SoundCue(name: "effect\\hunter_landmine.wav"))
            effects.append(EffectSpawn(effectID: .ef_m03, anchor: .target))
        case .ra_firingtrap:
            sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
            effects.append(EffectSpawn(effectID: .ef_m01, anchor: .target))
        case .ra_iceboundtrap:
            sounds.append(SoundCue(name: "effect\\ef_frostdiver.wav"))
            effects.append(EffectSpawn(effectID: .ef_icecrash, anchor: .target))
        case .sc_feintbomb:
            if usesMinimalEffects {
                effects.append(EffectSpawn(effectID: .ef_mineffect_feintbomb, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_mineffect_feintbomb_bottom, anchor: .target))
            } else {
                effects.append(EffectSpawn(effectID: .ef_new_feintbomb, anchor: .target))
                effects.append(EffectSpawn(effectID: .ef_new_feintbomb_bottom, anchor: .target))
            }
        case .gn_spore_explosion:
            sounds.append(SoundCue(name: K2L("effect\\폭염룡.wav")))
            effects.append(EffectSpawn(effectID: .ef_spr_lightprint, anchor: .target))
        case .sr_fallenempire:
            effects.append(EffectSpawn(effectID: .ef_new_fallenempire_hit, anchor: .target, delay: 0.1))
        case .sr_howlingoflion:
            effects.append(EffectSpawn(effectID: .ef_new_howlingoflion_hit, anchor: .target))
        case .gn_hells_plant:
            sounds.append(SoundCue(name: "spore_attack.wav"))
            effects.append(EffectSpawn(effectID: .ef_new_cart_cannon_fire_bottom, anchor: .target))
        case .cd_arbitrium:
            effects.append(EffectSpawn(effectID: .ef_arbitrium, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_arbitrium_bottom, anchor: .target))
        case .shc_fatal_shadow_crow:
            effects.append(EffectSpawn(effectID: .ef_fatal_shadow_crow, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_fatal_shadow_crow_bottom, anchor: .target))
        case .mh_twister_cutter:
            effects.append(EffectSpawn(effectID: .ef_twister_cutter, anchor: .target))
        case .mh_toxin_of_mandara:
            effects.append(EffectSpawn(effectID: .ef_toxin_of_mandara_shock, anchor: .target))
        case .mh_needle_stinger:
            effects.append(EffectSpawn(effectID: .ef_needle_stinger, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_needle_stinger_bottom, anchor: .target))
        case .mh_absolute_zephyr:
            effects.append(EffectSpawn(effectID: .ef_absolute_zephyr, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_absolute_zephyr_bottom, anchor: .target))
        case .mh_blazing_and_furious:
            effects.append(EffectSpawn(effectID: .ef_blazing_and_furious, anchor: .target))
        case .em_el_flamerock:
            effects.append(EffectSpawn(effectID: .ef_ardor, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_ardor_bottom, anchor: .target))
        case .abr_infinity_buster:
            effects.append(EffectSpawn(effectID: .ef_abr_infinity, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_abr_infinity_bottom, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_abr_infinity_hit, anchor: .target))
        case .abr_battle_buster:
            effects.append(EffectSpawn(effectID: .ef_new_battle_w, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_battle_w_hit, anchor: .target))
        case .abr_dual_cannon_fire:
            effects.append(EffectSpawn(effectID: .ef_new_d_cannon, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_new_d_cannon_hit, anchor: .target))
        case .em_el_deadly_poison:
            effects.append(EffectSpawn(effectID: .ef_serpens_bottom, anchor: .target))
        case .em_el_age_of_ice:
            effects.append(EffectSpawn(effectID: .ef_diluvio_ice, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_diluvio_ice_bottom, anchor: .target))
        case .em_el_storm_wind:
            effects.append(EffectSpawn(effectID: .ef_procella, anchor: .target))
            effects.append(EffectSpawn(effectID: .ef_procella_bottom, anchor: .target))
        case .em_el_avalanche:
            effects.append(EffectSpawn(effectID: .ef_terremotus, anchor: .target))
        default:
            break
        }
    }
}
