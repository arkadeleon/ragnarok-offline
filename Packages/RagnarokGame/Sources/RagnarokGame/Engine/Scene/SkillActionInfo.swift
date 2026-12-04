//
//  SkillActionInfo.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/11/30.
//

import RagnarokConstants
import RagnarokCore
import RagnarokEffects
import RagnarokSprites

struct SkillActionInfo: Equatable, Sendable {
    var effectID: EffectID
    var motion: Int
    var soundName: String?

    var spriteActionType: SpriteActionType? {
        switch motion {
        case -1:
            nil
        case 0: // ST_STAND
            .idle
        case 1: // ST_MOVE
            .walk
        case 2, 18...27, 30...34, 38...40, 49, 51...54, 58: // ST_ATTACK and stance attacks
            .attack1
        case 3: // ST_DEAD
            .die
        case 4: // ST_DAMAGE
            .hurt
        case 5: // ST_PICKUP
            .pickup
        case 6: // ST_SIT
            .sit
        case 7, 8, 16, 17, 35...37, 41...46, 50, 55...57, 59: // ST_SKILL, ST_BEGIN_SKILL, class poses
            .skill
        case 9: // ST_ATTACK2
            .attack2
        case 11: // ST_ATTACKWAIT
            .readyToAttack
        case 12, 28: // ST_THROW, ST_THROW2
            .attack3
        default:
            .skill
        }
    }

    func resolvedSpriteActionType(forJobID jobID: Int) -> SpriteActionType? {
        guard let spriteActionType else {
            return nil
        }

        let availableActionTypes = SpriteActionType.availableActionTypes(forJobID: jobID)
        if availableActionTypes.contains(spriteActionType) {
            return spriteActionType
        }
        return availableActionTypes.contains(.attack1) ? .attack1 : availableActionTypes.first
    }
}

extension SkillActionInfo {
    static func castAction(
        for skillID: SkillID,
        element: Element,
        sourceJobID: Int,
        beginEffectID: EffectID? = nil,
        usesMinimalEffects: Bool = false
    ) -> SkillActionInfo {
        var effectID: EffectID = .ef_bash
        var motion = SkillActionHook.castMotion(for: skillID) ?? 8
        var soundName: String?

        switch skillID {
        case .ko_bakuretsu, .ko_huumaranka:
            motion = 36
        case .ko_meikyousisui, .ko_kyougaku, .ko_jyusatsu, .ko_kahu_enten, .ko_hyouhu_hubuki,
             .ko_kazehu_seiran, .ko_dohu_koukai, .ko_genwaku, .ob_zangetsu, .ob_oborogensou,
             .ob_akaitsuki:
            motion = 37
        default:
            break
        }

        if let beginEffectID {
            return SkillActionInfo(effectID: beginEffectID, motion: motion)
        }

        switch skillID {
        case .ra_clusterbomb, .ra_firingtrap, .ra_iceboundtrap:
            motion = 5
        case .kn_autocounter, .tf_throwstone:
            effectID = .ef_none
            motion = 11
        case .tf_sprinklesand:
            motion = 11
        case .kn_brandishspear:
            effectID = .ef_brandish2
            motion = 2
        case .sm_bash, .sm_magnum, .mc_mammonite, .ac_double, .bs_hammerfall,
             .ht_power, .ht_phantasmic, .ms_magnum:
            motion = 2
        case .kn_spearboomerang:
            effectID = .ef_none
            motion = 12
        case .ac_concentration:
            effectID = .ef_incagidex
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .ac_shower:
            effectID = .ef_none
            motion = 18
        case .tf_pickstone:
            effectID = .ef_none
            motion = 5
        case .mo_extremityfist:
            effectID = sourceJobID < 4016 ? .ef_beginasura : .ef_beginasura11
        case .am_callhomun, .am_rest, .am_resurrecthomun:
            motion = 0
            effectID = .ef_couplecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .dc_uglydance, .dc_humming, .dc_dontforgetme, .dc_fortunekiss, .dc_serviceforyou,
             .we_male, .we_callpartner, .we_baby, .we_callparent, .we_callbaby,
             .we_callallfamily, .we_oneforever, .we_cheerup:
            effectID = .ef_couplecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .st_chasewalk:
            motion = 0
            effectID = .ef_autoshadowspell_active
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .we_female:
            effectID = .ef_heartcasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sn_sharpshooting, .cg_arrowvulcan:
            motion = 18
            effectID = .ef_beginspell6
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .bd_lullaby, .bd_eternalchaos, .bd_rokisweil, .hp_assumptio, .hp_basilica,
             .pa_pressure, .sn_windwalk, .pa_shieldchain, .hw_ganbantein, .cg_tarotcard,
             .cash_assumptio, .rk_refresh, .ab_renovatio, .ab_secrament, .sj_novaexplosing,
             .sj_gravitycontrol, .sj_bookofcreatingstar, .ab_convenio, .em_elemental_veil:
            effectID = .ef_beginspell6
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .lk_spiralpierce:
            effectID = .ef_piercebody
            motion = 11
        case .al_blessing, .cash_blessing:
            effectID = .ef_beginspell
            motion = 0
        case .am_acidterror, .am_potionpitcher, .am_cannibalize, .am_cp_weapon, .am_cp_shield,
             .am_cp_armor, .am_cp_helm, .mo_steelbody, .cr_fullprotection:
            motion = 0
            effectID = .ef_beginspell
        case .mg_srecovery, .mg_sight, .mg_napalmbeat, .mg_safetywall, .mg_soulstrike,
             .mg_coldbolt, .mg_frostdiver, .mg_stonecurse, .mg_fireball, .mg_firewall,
             .mg_firebolt, .mg_lightningbolt, .mg_thunderstorm, .al_dp, .al_demonbane,
             .al_ruwach, .al_pneuma, .al_teleport, .al_warp, .al_heal,
             .al_decagi, .al_holywater, .al_crucis, .al_angelus, .al_cure,
             .all_resurrection, .pr_impositio, .pr_suffragium, .pr_aspersio, .pr_benedictio,
             .pr_sanctuary, .pr_strecovery, .pr_kyrie, .pr_magnificat, .pr_gloria,
             .pr_lexdivina, .pr_turnundead, .pr_lexaeterna, .pr_magnus, .wz_firepillar,
             .wz_sightrasher, .wz_fireivy, .wz_meteor, .wz_jupitel, .wz_vermilion,
             .wz_waterball, .wz_icewall, .wz_frostnova, .wz_stormgust, .wz_earthspike,
             .wz_heavendrive, .wz_quagmire, .bs_repairweapon, .al_holylight, .mg_energycoat,
             .cr_grandcross, .cr_devotion, .cr_providence, .mo_callspirits, .mo_absorbspirits,
             .mo_investigate, .mo_fingeroffensive, .sa_spellbreaker, .sa_autospell, .sa_flamelauncher,
             .sa_frostweapon, .sa_lightningloader, .sa_seismicweapon, .sa_volcano, .sa_deluge,
             .sa_violentgale, .sa_landprotector, .sa_dispell, .sa_abracadabra, .bd_richmankim,
             .bd_drumbattlefield, .bd_ringnibelungen, .bd_intoabyss, .bd_siegfried, .npc_granddarkness,
             .npc_darkstrike, .npc_darkthunder, .npc_stop, .hw_magiccrasher, .pf_hpconversion,
             .pf_soulchange, .pf_soulburn, .hw_napalmvulcan, .ch_soulcollect, .pf_mindbreaker,
             .pf_memorize, .pf_spiderweb, .pf_doublecasting, .hw_gravitation, .npc_widesight,
             .all_angel_protect, .npc_millenniumshield, .npc_stormgust2, .npc_cheal, .npc_dragonbreath,
             .npc_venomimpress, .npc_ignitionbreak, .npc_phantomthrust, .npc_rainofmeteor, .npc_grounddrive,
             .wz_sightblaster, .mo_kitranslation, .rk_enchantblade, .rk_hundredspear, .rk_ignitionbreak,
             .rk_dragonbreath, .rk_millenniumshield, .rk_crushstrike, .rk_giantgrowth, .rk_stonehardskin,
             .rk_fightingspirit, .rk_abundance, .rk_phantomthrust, .gc_venomimpress, .gc_rollingcutter,
             .ab_adoramus, .ab_cheal, .ab_epiclesis, .ab_oratio, .ab_highnessheal,
             .ab_expiatio, .ab_duplelight, .ab_silentium, .sc_chaospanic, .all_odins_recall,
             .return_to_eldicastes, .all_guardian_recall, .all_odins_power, .sj_newmoonkick, .sj_fallingstar,
             .rk_dragonbreath_water, .su_cn_meteor, .su_cn_meteor2, .dk_dragonic_aura, .cd_reparatio,
             .mer_magnificat, .em_el_flamerock, .em_el_age_of_ice, .em_el_storm_wind, .em_el_avalanche,
             .em_el_deadly_poison:
            effectID = .ef_beginspell
        case .cr_slimpitcher, .cr_aciddemonstration:
            motion = 28
            effectID = .ef_beginspell
        case .st_preserve:
            motion = 0
            effectID = .ef_beginspell7
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .as_splasher, .npc_armorbrake, .npc_helmbrake, .npc_shieldbrake, .npc_agiup,
             .asc_breaker, .asc_meteorassault, .npc_pulsestrike, .npc_pulsestrike2:
            effectID = .ef_beginspell7
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .tk_sevenwind, .tk_mission:
            motion = 0
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .ba_dissonance, .ba_whistle, .ba_assassincross, .ba_poembragi, .ba_appleidun,
             .tk_run, .sg_feel, .sg_hate, .sg_fusion, .sl_alchemist,
             .sl_monk, .sl_star, .sl_sage, .sl_crusader, .sl_supernovice,
             .sl_knight, .sl_wizard, .sl_priest, .sl_barddancer, .sl_rogue,
             .sl_assasin, .sl_blacksmith, .sl_hunter, .sl_soullinker, .sl_kaizel,
             .sl_kaahi, .sl_kaupe, .sl_kaite, .sl_stin, .sl_stun,
             .sl_sma, .sl_swoo, .sl_ske, .sl_ska, .sl_high,
             .sl_deathknight, .sl_collector, .sl_ninja, .sl_gunner, .ab_ancilla,
             .sc_manhole, .sc_dimensiondoor, .sc_bloodylust, .sp_soulgolem, .sp_soulshadow,
             .sp_soulfalcon, .sp_soulfairy, .sp_soulunity, .sp_soulreaper, .sp_soulrevolve:
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .am_berserkpitcher:
            motion = 12
            effectID = .ef_beginspell
        case .am_twilight1:
            motion = 7
            effectID = .ef_twilight1
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .am_twilight2:
            motion = 7
            effectID = .ef_twilight2
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .am_twilight3:
            motion = 7
            effectID = .ef_twilight3
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nj_huuma, .nj_bunsinjyutsu, .nj_nen:
            motion = 37
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nj_kouenka, .nj_kaensin, .nj_bakuenryu:
            motion = 37
            effectID = .ef_beginspell3
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sa_elementfire:
            effectID = .ef_beginspell3
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nj_hyousensou, .nj_suiton, .nj_hyousyouraku:
            motion = 37
            effectID = .ef_beginspell2
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nj_huujin, .nj_raigekisai, .nj_kamaitachi:
            motion = 37
            effectID = .ef_beginspell5
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sa_elementwind:
            effectID = .ef_beginspell5
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .gs_bullseye, .gs_madnesscancel, .gs_adjustment, .gs_tracking, .gs_disarm,
             .gs_piercingshot, .gs_rapidshower, .gs_gatlingfever:
            motion = 41
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .gs_dust, .gs_fullbuster, .gs_spreadattack, .gs_grounddrift:
            motion = 42
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .kn_chargeatk, .ba_pangvoice, .pr_redemptio:
            motion = 0
            effectID = .ef_beginspell6
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .ab_clearance:
            effectID = .ef_new_heal_white
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .kn_pierce, .kn_spearstab, .kn_bowlingbash, .ab_duplelight_melee:
            effectID = .ef_none
            motion = 2
        case .rk_sonicwave:
            effectID = .ef_beginspell
            motion = 2
        case .ht_skidtrap, .ht_landmine, .ht_anklesnare, .ht_shockwave, .ht_sandman,
             .ht_flasher, .ht_freezingtrap, .ht_blastmine, .ht_claymoretrap, .ht_removetrap,
             .ht_talkiebox, .gm_sandman:
            motion = 5
        case .sr_dragoncombo, .sr_skynetblow, .sr_earthshaker, .sr_fallenempire, .sr_tigercannon,
             .sr_rampageblaster, .sr_raisingdragon, .sr_assimilatepower, .sr_powervelocity, .sr_gentletouch_quiet,
             .sr_gentletouch_cure, .sr_gentletouch_energygain, .sr_gentletouch_change, .sr_gentletouch_revitalize, .sr_rideinlightning:
            motion = -1
            effectID = .ef_beginspell_n2
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .mb_m_teleport, .sc_invisibility, .sc_feintbomb:
            motion = 0
            effectID = .ef_castspin
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sc_enervation, .sc_groomy, .sc_ignorance, .sc_laziness, .sc_unlucky,
             .sc_weakness, .sc_stripaccessary:
            motion = 7
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sc_maelstrom:
            effectID = .ef_new_heal_blue
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .rl_fallen_angel:
            motion = 46
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .tf_hiding, .kn_spearmastery, .kn_twohandquicken, .kn_riding, .kn_cavaliermastery,
             .wz_estimation, .npc_piercingatt, .npc_mentalbreaker, .npc_rangeattack, .npc_attrichange,
             .npc_changewater, .npc_changeground, .npc_changefire, .npc_changewind, .npc_changepoison,
             .npc_changeholy, .npc_changedarkness, .npc_changetelekinesis, .npc_criticalslash, .npc_comboattack,
             .npc_guidedattack, .npc_selfdestruction, .npc_splashattack, .npc_suicide, .npc_poison,
             .npc_blindattack, .npc_silenceattack, .npc_stunattack, .npc_petrifyattack, .npc_curseattack,
             .npc_sleepattack, .npc_randomattack, .npc_waterattack, .npc_groundattack, .npc_fireattack,
             .npc_windattack, .npc_poisonattack, .npc_holyattack, .npc_darknessattack, .npc_telekinesisattack,
             .npc_magicalattack, .cr_spearquicken, .mo_chaincombo, .mo_combofinish, .npc_darkcross,
             .npc_undeadattack, .pa_sacrifice, .ch_palmstrike, .ch_tigerfist, .ch_chaincrush,
             .lk_headcrush, .lk_jointbeat, .kn_onehand, .npc_firebreath, .npc_widesilence,
             .npc_widestone, .npc_wideconfuse, .npc_widesleep, .npc_stoneskin, .npc_antimagic,
             .npc_widestun, .npc_wideweb, .npc_firestorm, .npc_widesilence2, .npc_widestun2,
             .npc_widestone2, .npc_widesleep2, .npc_wideconfuse2, .npc_curse_of_blue_cube, .npc_killing_aura,
             .mo_balkyoung, .rk_windcutter, .ab_judex, .nc_axeboomerang, .ag_deadly_projection,
             .ag_destructive_hurricane, .ag_rain_of_crystal, .ag_mystery_illusion, .ag_violent_quake, .ag_soul_vc_strike,
             .ag_strantum_tremor, .ag_all_bloom, .ag_crystal_impact, .ag_tornado_storm, .ag_floral_flare_road,
             .ag_astral_strike, .ag_climax, .ag_rock_down, .ag_storm_cannon, .ag_crimson_arrow,
             .ag_frozen_slash, .iq_oleum_sanctum, .iq_exposion_blaster, .iq_first_faith_power, .iq_judge,
             .iq_third_exor_flame, .cd_mediale_votum, .cd_argutus_vita, .cd_argutus_telum, .cd_arbitrium,
             .cd_presens_acies, .cd_competentia, .cd_dilectio_heal, .cd_religio, .cd_benedictum,
             .abc_strip_shadow, .abc_unlucky_rush, .abc_chain_reaction_shot, .abc_abyss_slayer, .abc_abyss_strike,
             .wh_hawkboomerang, .wh_solidtrap, .bo_the_whole_protection, .bo_advance_protection, .bo_acidified_zone_water,
             .bo_acidified_zone_ground, .bo_acidified_zone_wind, .bo_acidified_zone_fire, .bo_woodenwarrior, .bo_wooden_fairy,
             .bo_creeper, .bo_researchreport, .bo_helltree, .tr_soundblend, .tr_musical_interlude,
             .em_activity_burn, .em_increasing_activity, .em_diamond_storm, .em_lightning_land, .em_venom_swamp,
             .em_conflagration, .em_terra_drive, .em_summon_elemental_ardor, .em_summon_elemental_diluvio, .em_summon_elemental_procella,
             .em_summon_elemental_terremotus, .em_summon_elemental_serpens, .em_elemental_buster, .abc_chain_reaction_shot_atk, .em_elemental_buster_fire,
             .em_elemental_buster_water, .em_elemental_buster_wind, .em_elemental_buster_ground, .em_elemental_buster_poison, .em_el_flamearmor,
             .em_el_crystal_armor, .em_el_eyes_of_storm, .em_el_strong_protection, .em_el_poison_shield, .abr_net_repair,
             .abr_net_support, .abr_infinity_buster:
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .npc_electricwalk, .so_electricwalk:
            motion = -1
            effectID = .ef_beginspell5
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .so_earthgrave:
            motion = -1
            effectID = .ef_new_sanctuary
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .so_varetyr_spear:
            motion = 7
            effectID = .ef_new_heal_yellow
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .npc_mandragora, .gn_cart_tornado, .gn_blood_sucker, .gn_changematerial, .gn_mix_cooking,
             .gn_makebomb, .gn_s_pharmacy:
            motion = -1
            effectID = .ef_greencasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .gn_cartboost:
            motion = -1
            effectID = .ef_new_safetywall
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sr_gateofhell, .gn_mandragora, .sr_howlingoflion:
            motion = -1
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .gn_spore_explosion, .gn_demonic_fire:
            motion = 12
            effectID = .ef_greencasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .gn_thorns_trap, .gn_crazyweed, .gn_fire_expansion, .gn_hells_plant:
            motion = 7
            effectID = .ef_greencasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .gn_wallofthorn:
            motion = 7
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wl_jackfrost:
            effectID = .ef_new_frostmisty
            motion = 7
        case .wl_comet:
            effectID = .ef_new_moon_slash
            motion = 7
        case .wl_tetravortex:
            effectID = .ef_tetracasting
            motion = 7
        case .wl_summonfb, .wl_summonbl, .wl_summonwb, .wl_summonstone:
            effectID = usesMinimalEffects ? .ef_mineffect_tetra_cast : .ef_tetra_vortex_cast
            soundName = "effect\\EF_BeginSpell.wav"
            motion = 7
        case .sc_triangleshot:
            effectID = .ef_bluecasting
            motion = 18
        case .sc_shadowform:
            effectID = .ef_darkcasting2
            motion = 7
        case .al_incagi, .cash_incagi, .npc_comet, .npc_jackfrost, .npc_arrowstorm,
             .wl_whiteimprison, .wl_frostmisty, .wl_marshofabyss, .wl_siennaexecrate, .wl_drainlife,
             .wl_crimsonrock, .wl_earthstrain, .wl_release, .ra_arrowstorm, .ra_detonator,
             .ra_wugstrike, .ra_wugbite, .ra_sensitivekeen:
            effectID = .ef_beginspell
            motion = 7
        case .wl_stasis, .ra_wugmastery, .sc_autoshadowspell:
            effectID = .ef_bluecasting
            motion = 7
        case .as_sonicblow, .npc_rayofgenesis, .gc_crossimpact, .ab_duplelight_magic, .wl_soulexpansion,
             .wl_hellinferno, .wl_chainlightning, .ra_aimedbolt, .lg_overbrand, .lg_rayofgenesis:
            effectID = .ef_none
            motion = 7
        case .lg_earthdrive:
            effectID = .ef_new_earthdrive_cast
            motion = 7
        case .lg_piety:
            effectID = .ef_beginspell_n1
            motion = 7
        case .ra_wugrider, .ra_wugdash, .gn_cartcannon, .lg_overbrand_plusatk:
            effectID = .ef_none
            motion = -1
        case .lg_exeedbreak:
            effectID = .ef_primecharge
            motion = 7
        case .nc_axetornado:
            motion = 2
            effectID = .ef_castspin2
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nc_flamelauncher:
            motion = 2
            effectID = .ef_beginspell
        case .nc_armscannon:
            motion = 2
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .npc_psychic_wave, .npc_cloud_kill, .npc_poison_buster, .nc_boostknuckle, .nc_vulcanarm,
             .nc_coldslower, .nc_acceleration, .nc_shapeshift, .so_diamonddust, .so_poison_buster,
             .so_psychic_wave, .so_cloud_kill, .so_striking, .so_warmer, .so_vacuum_extreme,
             .so_arrullo, .so_el_control, .so_summon_agni, .so_summon_aqua, .so_summon_ventus,
             .so_summon_tera:
            motion = -1
            effectID = .ef_beginspell
        case .nc_selfdestruction:
            motion = -1
            effectID = .ef_castspin2
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .npc_firewalk, .nc_infraredscan, .so_firewalk:
            motion = -1
            effectID = .ef_beginspell3
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nc_magneticfield:
            motion = -1
            effectID = .ef_beginspell2
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nc_analyze, .nc_neutralbarrier, .nc_repair:
            motion = -1
            effectID = .ef_beginspell6
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nc_stealthfield:
            motion = -1
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wa_swing_dance, .wa_symphony_of_lover, .wm_dominion_impulse, .wm_voiceofsiren, .wm_lullaby_deepsleep,
             .wm_randomizespell, .wm_gloomyday, .wa_moonlit_serenade, .wm_poemofnetherworld:
            motion = 16
            effectID = .ef_beginspell_n3
            if skillID == .wm_poemofnetherworld {
                soundName = K2L("effect\\나락의노래.wav")
            } else if skillID == .wa_moonlit_serenade {
                soundName = K2L("effect\\달빛세레나데.wav")
            }
        case .wm_reverberation:
            motion = 16
            effectID = .ef_new_epiclesis_cast
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .dc_winkcharm, .wm_metalicsound:
            motion = 16
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wm_severe_rainstorm:
            motion = 16
            effectID = .ef_new_severerainstorm_hit
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wm_deadhillhere, .wm_sircleofnature:
            motion = 16
            effectID = .ef_beginspell_n4
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .mi_rush_windmill, .mi_echosong:
            motion = 16
            effectID = .ef_beginspell_n7
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wm_great_echo, .wm_song_of_mana, .wm_dance_with_wug, .wm_saturday_night_fever, .wm_melodyofsink,
             .wm_beyond_of_warcry, .wm_unlimited_humming_voice, .wm_lerads_dew:
            motion = 16
            effectID = .ef_beginspell_n6
            if skillID == .wm_lerads_dew {
                soundName = K2L("effect\\레라드의이슬.wav")
            }
        case .wm_sound_of_destruction:
            effectID = .ef_none
            motion = 16
        case .mi_harmonize:
            motion = 16
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sj_staremperor:
            motion = 19
            effectID = .ef_beginspell6
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sp_curseexplosion, .sp_soulcurse, .sp_spa, .sp_sha, .sp_swhoo,
             .sp_souldivision, .sp_soulexplosion:
            effectID = .ef_darkcasting
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .tk_highjump, .su_lope:
            motion = 19
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .su_sv_stemspear, .su_cn_powdering, .su_scaroftarou, .su_pickypeck, .su_arclousedash,
             .su_lunaticcarrotbeat, .su_tunabelly, .su_bunchofshrimp, .su_lunaticcarrotbeat2:
            motion = 50
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .ab_clementia, .ab_canto, .ab_praefatio, .ab_laudaagnus, .ab_laudaramus,
             .ab_vituperatum:
            effectID = .ef_beginspell_n1
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wl_recognizedspell, .wl_reading_sb, .lg_forceofvanguard, .lg_rageburst, .lg_shieldspell,
             .lg_prestige, .lg_banding, .lg_moonslasher, .lg_hesperuslit, .lg_inspiration,
             .wl_reading_sb_reading:
            effectID = .ef_beginspell6
            motion = 7
        case .iq_sincere_faith:
            effectID = .ef_sincere_faith_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .iq_powerful_faith:
            effectID = .ef_powerful_faith_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .iq_firm_faith:
            effectID = .ef_firm_faith_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .cd_pneumaticus_procella:
            effectID = .ef_pneumaticus_procella_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .cd_framen:
            effectID = .ef_new_pramen_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wh_flametrap:
            effectID = .ef_flame_trap_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .mt_summon_abr_infinity:
            effectID = .ef_abr_infinity_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .mt_summon_abr_battle_warior:
            effectID = .ef_new_battle_w_entity
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .mt_summon_abr_dual_cannon:
            effectID = .ef_new_d_cannon_entity
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .mt_summon_abr_mother_net:
            effectID = .ef_abr_mother
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wh_deepblindtrap:
            effectID = .ef_new_pneuma
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .wh_swifttrap:
            effectID = .ef_new_sw_cast
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .abc_abyss_square:
            effectID = .ef_none
            motion = -1
            soundName = "effect\\EF_BeginSpell.wav"
        case .gc_poisonsmoke, .ra_fearbreeze, .ra_unlimit:
            soundName = "effect\\EF_BeginSpell.wav"
        case .shc_fatal_shadow_crow:
            soundName = "effect\\EF_BeginSpell.wav"
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .bo_hell_dusty:
            effectID = .ef_research_report_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .bo_wooden_throwrock, .bo_wooden_attack:
            effectID = .ef_wooden_warrior_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .bo_fairy_dusty:
            effectID = .ef_wooden_fairy_ring
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .npc_summonslave, .npc_summonmonster, .cr_autoguard, .mo_explosionspirits, .npc_powerup,
             .ml_autoguard:
            motion = 0
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .el_circle_of_fire, .el_fire_arrow, .el_fire_bomb, .el_fire_wave:
            motion = 7
            effectID = .ef_beginspell3
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .el_ice_needle, .el_water_screw, .el_tidal_weapon:
            motion = 7
            effectID = .ef_beginspell2
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .el_wind_slash, .el_hurricane:
            motion = 7
            effectID = .ef_beginspell5
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .el_stone_rain:
            motion = 7
            effectID = .ef_beginspell4
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .sa_elementground:
            effectID = .ef_beginspell4
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .nv_basic, .sm_sword, .sm_twohand, .sm_recovery, .sm_provoke,
             .sm_endure, .mc_inccarry, .mc_discount, .mc_overcharge, .mc_pushcart,
             .mc_identify, .mc_vending, .ac_owl, .ac_vulture, .tf_double,
             .tf_miss, .tf_steal, .tf_poison, .tf_detoxify, .bs_iron,
             .bs_steel, .bs_enchantedstone, .bs_orideocon, .bs_dagger, .bs_sword,
             .bs_twohandsword, .bs_axe, .bs_mace, .bs_knuckle, .bs_spear,
             .bs_hiltbinding, .bs_findingore, .bs_weaponresearch, .bs_skintemper, .bs_adrenaline,
             .bs_weaponperfect, .bs_overthrust, .bs_maximize, .ht_beastbane, .ht_falcon,
             .ht_steelcrow, .ht_blitzbeat, .ht_detecting, .ht_springtrap, .as_right,
             .as_left, .as_katar, .as_cloaking, .as_grimtooth, .as_enchantpoison,
             .as_poisonreact, .as_venomdust, .bs_adrenaline2, .ws_overthrustmax, .gc_cloakingexceed:
            break
        case .sa_elementwater:
            effectID = .ef_beginspell2
            return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
        case .as_venomknife:
            effectID = .ef_none
            motion = 11
        default:
            if (5401...5507).contains(skillID.rawValue) || (6001...6006).contains(skillID.rawValue) || (6525...6606).contains(skillID.rawValue) {
                effectID = .ef_none
            }
        }

        if effectID == .ef_beginspell {
            switch element {
            case .water:
                effectID = .ef_beginspell2
            case .earth:
                effectID = .ef_beginspell4
            case .fire:
                effectID = .ef_beginspell3
            case .wind:
                effectID = .ef_beginspell5
            case .poison:
                effectID = .ef_beginspell7
            case .holy:
                effectID = .ef_beginspell6
            default:
                break
            }
        }

        return SkillActionInfo(effectID: effectID, motion: motion, soundName: soundName)
    }

    static func performAction(
        for skillID: SkillID,
        beginEffectID: EffectID? = nil
    ) -> SkillActionInfo {
        var effectID: EffectID = .ef_bash
        var motion = SkillActionHook.isWithoutMotion(for: skillID) ? -1 : (SkillActionHook.attackMotion(for: skillID) ?? 7)

        switch skillID {
        case .ko_jyumonjikiri:
            motion = 9
        case .ko_setsudan, .ko_bakuretsu, .ko_happokunai, .ko_huumaranka, .ko_zenkai,
             .ko_izayoi, .kg_kagehumi:
            motion = 36
        case .ko_meikyousisui, .ko_kyougaku, .ko_jyusatsu, .ko_kahu_enten, .ko_hyouhu_hubuki,
             .ko_kazehu_seiran, .ko_dohu_koukai, .ko_genwaku, .ob_zangetsu, .ob_oborogensou,
             .ob_akaitsuki:
            motion = 37
        default:
            break
        }

        if let beginEffectID {
            return SkillActionInfo(effectID: beginEffectID, motion: motion)
        }

        switch skillID {
        case .nv_basic, .sm_sword, .sm_twohand, .sm_recovery, .sm_provoke,
             .sm_endure, .mc_inccarry, .mc_discount, .mc_overcharge, .mc_pushcart,
             .mc_identify, .mc_vending, .ac_owl, .ac_vulture, .tf_double,
             .tf_miss, .tf_steal, .tf_poison, .tf_detoxify, .lk_aurablade:
            break
        case .sm_bash, .sm_magnum, .mc_mammonite, .ac_double, .hw_magicpower,
             .ht_power, .ht_phantasmic, .ms_magnum:
            motion = 2
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .mg_srecovery, .mg_sight, .mg_napalmbeat, .mg_safetywall, .mg_soulstrike,
             .mg_coldbolt, .mg_frostdiver, .mg_stonecurse, .mg_fireball, .mg_firewall,
             .mg_firebolt, .mg_lightningbolt, .mg_thunderstorm, .al_dp, .al_demonbane,
             .al_ruwach, .al_pneuma, .al_teleport, .al_warp, .al_decagi,
             .al_holywater, .al_crucis, .al_angelus, .al_cure, .all_resurrection,
             .pr_macemastery, .pr_impositio, .pr_suffragium, .pr_aspersio, .pr_benedictio,
             .pr_sanctuary, .pr_slowpoison, .pr_strecovery, .pr_kyrie, .pr_magnificat,
             .pr_gloria, .pr_lexdivina, .pr_turnundead, .pr_lexaeterna, .pr_magnus,
             .wz_firepillar, .wz_sightrasher, .wz_fireivy, .wz_meteor, .wz_jupitel,
             .wz_vermilion, .wz_waterball, .wz_icewall, .wz_frostnova, .wz_stormgust,
             .wz_earthspike, .wz_heavendrive, .wz_quagmire, .npc_darkstrike, .npc_darkthunder,
             .npc_stop, .hw_napalmvulcan, .hw_ganbantein, .npc_widesight, .all_angel_protect,
             .npc_stormgust2, .npc_rainofmeteor, .npc_grounddrive, .wz_sightblaster, .all_odins_recall,
             .return_to_eldicastes, .all_guardian_recall, .all_odins_power, .mer_magnificat:
            effectID = .ef_beginspell
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .ac_concentration:
            effectID = .ef_incagidex
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .kn_brandishspear:
            effectID = .ef_brandish2
            motion = 2
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .npc_undeadattack:
            effectID = .ef_darkcasting
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .ba_dissonance, .ba_whistle, .ba_assassincross, .ba_poembragi, .ba_appleidun:
            effectID = .ef_none
            motion = 17
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .al_incagi, .tf_pickstone, .bd_adaptation, .cash_incagi:
            effectID = .ef_none
            motion = 0
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .cr_providence, .mo_callspirits, .mo_bladestop, .pa_gospel, .ch_soulcollect,
             .npc_sr_cursedcircle, .mo_kitranslation, .sr_cursedcircle:
            motion = 0
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .hw_souldrain:
            motion = 1
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .bd_lullaby, .bd_richmankim, .bd_eternalchaos, .bd_drumbattlefield, .bd_ringnibelungen,
             .bd_rokisweil, .bd_intoabyss, .bd_siegfried, .dc_uglydance, .dc_humming,
             .dc_dontforgetme, .dc_fortunekiss, .dc_serviceforyou, .cg_moonlit, .cg_marionette,
             .cg_hermode:
            effectID = .ef_none
            motion = 16
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .sg_sun_warm, .sg_moon_warm, .sg_star_warm:
            motion = 34
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .sg_sun_comfort, .sg_moon_comfort, .sg_star_comfort:
            motion = 33
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_counter:
            motion = 26
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nj_tatamigaeshi, .nj_kasumikiri, .nj_shadowjump, .nj_bunsinjyutsu, .nj_kaensin,
             .nj_bakuenryu, .nj_hyousensou, .nj_suiton:
            motion = 35
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gs_fling, .gs_madnesscancel, .gs_adjustment, .gs_increasing, .gs_desperado,
             .gs_gatlingfever:
            motion = 38
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gs_cracker, .gs_grounddrift:
            motion = 40
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .npc_hellburning:
            effectID = .ef_firehit
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .dc_winkcharm:
            motion = 16
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .kn_spearboomerang, .tf_sprinklesand, .tf_throwstone, .as_venomknife:
            effectID = .ef_none
            motion = 12
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .bs_greed:
            motion = 5
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .npc_millenniumshield, .rk_deathbound, .rk_millenniumshield:
            motion = 11
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gc_poisonsmoke:
            motion = 7
            effectID = .ef_poisonwav
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gc_poisoningweapon:
            motion = 7
            effectID = .ef_purplebody
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gc_counterslash:
            motion = 2
            effectID = .ef_purplebody
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gc_weaponblocking:
            motion = -1
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_readystorm, .rk_stonehardskin, .sc_reproduce:
            motion = 21
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .sr_skynetblow, .sr_tigercannon:
            motion = 18
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_stormkick, .sr_windmill, .sj_fullmoonkick:
            motion = 30
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_downkick, .lg_forceofvanguard:
            motion = 31
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_turnkick, .lg_reflectdamage, .sr_gentletouch_quiet, .sr_gentletouch_cure, .sr_gentletouch_energygain,
             .sr_gentletouch_change, .sr_gentletouch_revitalize, .sj_prominencekick:
            motion = 32
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_readycounter, .rk_fightingspirit, .sr_gateofhell:
            motion = 24
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_jumpkick, .sr_knucklearrow:
            motion = 27
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .lg_overbrand_plusatk:
            motion = -1
            effectID = .ef_red_hit
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_dodge, .lg_earthdrive:
            motion = 25
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_readyturn, .sl_alchemist, .sl_monk, .sl_star, .sl_sage,
             .sl_crusader, .sl_supernovice, .sl_knight, .sl_wizard, .sl_priest,
             .sl_barddancer, .sl_rogue, .sl_assasin, .sl_blacksmith, .sl_hunter,
             .sl_soullinker, .sl_high, .sl_deathknight, .sl_collector, .sl_ninja,
             .sl_gunner, .sr_crescentelbow, .sr_assimilatepower, .sp_soulgolem, .sp_soulshadow,
             .sp_soulfalcon, .sp_soulfairy:
            motion = 23
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_axeboomerang:
            motion = 12
            effectID = .ef_beginspell
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_powerswing:
            motion = 2
            effectID = .ef_beginspell
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gs_glittering, .nc_boostknuckle, .nc_coldslower, .nc_analyze, .nc_magneticfield:
            motion = 39
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_pilebunker, .so_spellfist:
            motion = 39
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_readydown, .gn_cartboost:
            motion = 22
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_hovering, .nc_f_sideslide, .nc_b_sideslide:
            motion = -1
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_selfdestruction:
            motion = 5
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_shapeshift, .nc_neutralbarrier, .nc_stealthfield:
            motion = 43
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_emergencycool:
            motion = 25
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_infraredscan:
            motion = 44
            effectID = .ef_red_hit
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nc_repair:
            motion = 43
            effectID = .ef_beginspell6
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .sj_flashkick:
            motion = 51
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .nj_syuriken, .nj_kunai, .nj_huuma, .nj_zenynage, .nj_utsusemi,
             .nj_kouenka, .nj_hyousyouraku, .nj_huujin, .nj_raigekisai, .nj_kamaitachi,
             .nj_nen, .ko_bakuretsu, .ko_happokunai, .ko_muchanage:
            motion = 36
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tf_hiding, .kn_spearmastery, .kn_twohandquicken, .kn_riding, .kn_cavaliermastery,
             .wz_estimation, .bs_iron, .bs_steel, .bs_enchantedstone, .bs_orideocon,
             .bs_dagger, .bs_sword, .bs_twohandsword, .bs_axe, .bs_mace,
             .bs_knuckle, .bs_spear, .bs_hiltbinding, .bs_findingore, .bs_weaponresearch,
             .bs_repairweapon, .bs_hammerfall, .bs_adrenaline, .bs_weaponperfect, .bs_overthrust,
             .bs_maximize, .ht_beastbane, .ht_falcon, .ht_steelcrow, .ht_blitzbeat,
             .ht_detecting, .ht_springtrap, .as_right, .as_left, .as_katar,
             .as_cloaking, .as_grimtooth, .as_enchantpoison, .as_poisonreact, .as_venomdust,
             .as_splasher, .mc_cartrevolution, .npc_piercingatt, .npc_mentalbreaker, .npc_rangeattack,
             .npc_attrichange, .npc_changewater, .npc_changeground, .npc_changefire, .npc_changewind,
             .npc_changepoison, .npc_changeholy, .npc_changedarkness, .npc_changetelekinesis, .npc_criticalslash,
             .npc_comboattack, .npc_guidedattack, .npc_selfdestruction, .npc_splashattack, .npc_suicide,
             .npc_poison, .npc_blindattack, .npc_silenceattack, .npc_stunattack, .npc_petrifyattack,
             .npc_curseattack, .npc_sleepattack, .npc_randomattack, .npc_waterattack, .npc_groundattack,
             .npc_fireattack, .npc_windattack, .npc_poisonattack, .npc_holyattack, .npc_darknessattack,
             .npc_telekinesisattack, .npc_magicalattack, .am_cp_weapon, .am_cp_shield, .am_cp_armor,
             .am_cp_helm, .cr_spearquicken, .mo_bodyrelocation, .mo_extremityfist, .mo_chaincombo,
             .mo_combofinish, .ch_tigerfist, .sn_windwalk, .bs_adrenaline2, .cr_fullprotection,
             .ws_overthrustmax, .kn_onehand, .nj_issen, .npc_firebreath, .npc_widesilence,
             .npc_widestone, .npc_wideconfuse, .npc_widesleep, .npc_stoneskin, .npc_antimagic,
             .npc_widestun, .npc_wideweb, .npc_firestorm, .npc_widesilence2, .npc_widestun2,
             .npc_widestone2, .npc_widesleep2, .npc_wideconfuse2, .npc_cane_of_evil_eye, .npc_killing_aura,
             .gc_cloakingexceed, .ab_judex, .ab_adoramus, .ab_duplelight_melee, .ab_duplelight_magic,
             .sr_dragoncombo, .sr_earthshaker, .sr_fallenempire, .sr_rampageblaster, .sr_lightningwalk,
             .sr_raisingdragon, .sr_powervelocity, .lg_overbrand_brandish, .sj_fallingstar, .sj_solarburst,
             .sp_spa, .sp_swhoo, .su_sv_roottwist_atk, .su_lunaticcarrotbeat, .su_lunaticcarrotbeat2,
             .dk_servant_w_demol, .dk_dragonic_aura, .ag_deadly_projection, .ag_soul_vc_strike, .ag_astral_strike,
             .ag_rock_down, .ag_storm_cannon, .ag_crimson_arrow, .ag_frozen_slash, .iq_third_punish,
             .iq_third_flame_bomb, .iq_third_consecration, .ig_shield_shooting, .cd_arbitrium, .cd_arbitrium_atk,
             .cd_framen, .shc_potent_venom, .wh_hawkrush, .wh_hawkboomerang, .bo_bionic_pharmacy,
             .bo_the_whole_protection, .bo_advance_protection, .bo_researchreport, .tr_metalic_fury, .tr_soundblend,
             .em_diamond_storm, .em_terra_drive, .em_elemental_buster, .em_elemental_buster_fire, .em_elemental_buster_water,
             .em_elemental_buster_wind, .em_elemental_buster_ground, .em_elemental_buster_poison, .el_fire_arrow, .el_fire_bomb,
             .el_fire_wave, .el_ice_needle, .el_water_screw, .el_tidal_weapon, .el_wind_slash,
             .el_hurricane, .el_stone_rain, .em_el_flametechnic, .em_el_flamearmor, .em_el_flamerock,
             .em_el_cold_force, .em_el_crystal_armor, .em_el_age_of_ice, .em_el_grace_breeze, .em_el_eyes_of_storm,
             .em_el_storm_wind, .em_el_earth_care, .em_el_strong_protection, .em_el_avalanche, .em_el_deep_poisoning,
             .em_el_poison_shield, .em_el_deadly_poison:
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .al_heal, .al_blessing, .as_sonicblow, .al_holylight, .mg_energycoat,
             .we_male, .we_female, .we_baby, .cg_longingfreedom, .cg_tarotcard,
             .cash_blessing, .ab_highnessheal, .we_callallfamily, .we_oneforever, .we_cheerup:
            effectID = .ef_none
            motion = 7
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .lk_concentration, .lk_berserk, .lk_fury, .hp_assumptio, .hp_basilica,
             .pf_spiderweb, .pf_doublecasting, .cash_assumptio, .ms_berserk, .el_heater,
             .el_tropic, .el_aquaplay, .el_cooler, .el_chilly_air, .el_gust,
             .el_blast, .el_wild_storm, .el_petrology, .el_cursed_soil, .el_upheaval:
            motion = 7
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .tk_highjump, .sj_staremperor, .su_lope:
            motion = 20
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .su_scratch:
            motion = 49
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .am_demonstration, .am_acidterror, .am_potionpitcher, .am_cannibalize, .cr_shieldcharge,
             .cr_shieldboomerang, .pa_shieldchain, .gn_blood_sucker, .gn_slingitem, .bo_acidified_zone_water,
             .bo_acidified_zone_ground, .bo_acidified_zone_wind, .bo_acidified_zone_fire:
            motion = 12
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .am_berserkpitcher, .cr_slimpitcher, .cr_aciddemonstration, .wl_chainlightning_atk, .wl_tetravortex_fire,
             .wl_tetravortex_water, .wl_tetravortex_wind, .wl_tetravortex_ground, .ra_wugmastery, .ra_wugrider,
             .ra_wugdash, .wm_reverberation_melee, .wm_reverberation_magic, .gn_spore_explosion, .gn_wallofthorn,
             .gn_crazyweed_atk, .gn_demonic_fire, .gn_fire_expansion, .gn_hells_plant, .wm_severe_rainstorm_melee,
             .ag_violent_quake_atk, .ag_all_bloom_atk, .ag_all_bloom_atk2, .ag_crystal_impact_atk, .ag_astral_strike_atk,
             .ag_crimson_arrow_atk, .iq_massive_f_blaster, .iq_exposion_blaster:
            motion = -1
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .ht_skidtrap, .ht_landmine, .ht_anklesnare, .ht_shockwave, .ht_sandman,
             .ht_flasher, .ht_freezingtrap, .ht_blastmine, .ht_claymoretrap, .ht_removetrap,
             .ht_talkiebox, .gm_sandman, .ra_electricshocker, .ra_clusterbomb, .ra_magentatrap,
             .ra_cobalttrap, .ra_maizetrap, .ra_verduretrap, .ra_firingtrap, .ra_iceboundtrap,
             .wh_flametrap:
            motion = 5
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .ba_musicalstrike, .dc_throwarrow, .cg_arrowvulcan, .nj_kirikage, .nc_vulcanarm,
             .lg_cannonspear, .lg_banishingpoint, .lg_pinpointattack, .wh_galestorm:
            motion = 9
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .kn_pierce, .kn_spearstab, .kn_autocounter, .kn_bowlingbash, .bs_skintemper,
             .mo_tripleattack, .ch_palmstrike, .ch_chaincrush, .lk_spiralpierce, .lk_headcrush,
             .lk_jointbeat, .hw_gravitation, .mo_balkyoung, .rk_sonicwave, .gc_crossimpact,
             .abc_abyss_dagger, .abc_unlucky_rush, .abc_chain_reaction_shot, .abc_deft_stab, .abc_frenzy_shot,
             .abc_chain_reaction_shot_atk:
            effectID = .ef_none
            motion = 2
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .npc_summonslave, .npc_summonmonster, .cr_autoguard, .cr_reflectshield, .cr_defender,
             .mo_steelbody, .npc_powerup, .npc_agiup, .lk_parrying, .sn_sight,
             .ws_meltdown, .ws_cartboost, .tk_run, .sg_fusion, .ms_parrying,
             .ml_defender, .ml_autoguard:
            motion = 0
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gc_phantommenace, .nc_acceleration, .el_water_screen, .el_water_barrier:
            motion = 7
            effectID = .ef_bluecasting
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .gn_changematerial, .gn_mix_cooking, .gn_makebomb, .gn_s_pharmacy, .el_wind_step,
             .el_zephyr:
            motion = 7
            effectID = .ef_greencasting
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .el_solid_skin:
            motion = 7
            effectID = .ef_beginspell4
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .am_callhomun, .am_rest, .am_resurrecthomun, .itm_tomahawk, .npc_armorbrake,
             .npc_helmbrake, .npc_shieldbrake, .hw_magiccrasher, .pf_hpconversion, .pf_soulchange,
             .pf_soulburn, .sn_falconassault, .st_chasewalk, .pf_mindbreaker, .pf_memorize,
             .tk_sevenwind, .sg_feel, .sg_hate, .sl_kaizel, .sl_kaahi,
             .sl_kaupe, .sl_kaite, .sl_stin, .sl_stun, .sl_sma,
             .sl_swoo, .sl_ske, .sl_ska, .ws_carttermination, .tk_mission,
             .npc_jackfrost, .npc_dragonbreath, .npc_mandragora, .npc_psychic_wave, .npc_rayofgenesis,
             .npc_venomimpress, .npc_cloud_kill, .npc_phantomthrust, .npc_poison_buster, .npc_electricwalk,
             .npc_firewalk, .rk_enchantblade, .rk_dragonbreath, .rk_dragonhowling, .rk_crushstrike,
             .rk_refresh, .rk_giantgrowth, .rk_abundance, .rk_phantomthrust, .gc_venomimpress,
             .wl_soulexpansion, .wl_frostmisty, .wl_jackfrost, .wl_crimsonrock, .wl_hellinferno,
             .wl_chainlightning, .wl_tetravortex, .wl_release, .wl_reading_sb, .ra_detonator,
             .ra_wugstrike, .ra_wugbite, .ra_sensitivekeen, .sc_autoshadowspell, .sc_shadowform,
             .sc_bodypaint, .sc_invisibility, .sc_deadlyinfect, .sc_enervation, .sc_groomy,
             .sc_ignorance, .sc_laziness, .sc_unlucky, .sc_weakness, .sc_manhole,
             .sc_dimensiondoor, .sc_chaospanic, .sc_maelstrom, .sc_bloodylust, .sc_feintbomb,
             .lg_trample, .lg_shieldpress, .lg_shieldspell, .lg_exeedbreak, .lg_prestige,
             .lg_banding, .lg_rayofgenesis, .lg_piety, .lg_inspiration, .wa_swing_dance,
             .wa_symphony_of_lover, .wa_moonlit_serenade, .mi_rush_windmill, .mi_echosong, .mi_harmonize,
             .wm_metalicsound, .wm_reverberation, .wm_dominion_impulse, .wm_severe_rainstorm, .wm_poemofnetherworld,
             .wm_voiceofsiren, .wm_lullaby_deepsleep, .wm_great_echo, .wm_sound_of_destruction, .so_firewalk,
             .so_electricwalk, .so_earthgrave, .so_diamonddust, .so_poison_buster, .so_psychic_wave,
             .so_cloud_kill, .so_striking, .so_warmer, .so_vacuum_extreme, .so_varetyr_spear,
             .so_arrullo, .so_el_control, .so_summon_agni, .so_summon_aqua, .so_summon_ventus,
             .so_summon_tera, .gn_cartcannon, .gn_thorns_trap, .gn_crazyweed, .gn_mandragora,
             .sr_rideinlightning, .rk_dragonbreath_water, .wl_reading_sb_reading, .hfli_moon, .hfli_sbr44,
             .el_circle_of_fire:
            motion = 7
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        case .ac_shower, .rg_backstap, .rg_raid, .rg_intimidate, .cr_holycross,
             .mo_investigate, .mo_fingeroffensive, .npc_darkcross, .pa_pressure, .pa_sacrifice,
             .asc_breaker, .sn_sharpshooting, .asc_meteorassault, .gs_tripleaction, .gs_bullseye,
             .gs_tracking, .gs_disarm, .gs_piercingshot, .gs_rapidshower, .gs_dust,
             .gs_fullbuster, .gs_spreadattack, .npc_pulsestrike, .npc_expulsion, .npc_pulsestrike2,
             .npc_arrowstorm, .npc_fatalmenace, .npc_ignitionbreak, .kn_chargeatk, .rg_closeconfine,
             .rk_hundredspear, .rk_windcutter, .rk_ignitionbreak, .rk_stormblast, .gc_darkillusion,
             .gc_weaponcrush, .gc_venompressure, .gc_rollingcutter, .gc_crossripperslasher, .ra_arrowstorm,
             .ra_aimedbolt, .nc_flamelauncher, .nc_armscannon, .nc_axetornado, .sc_fatalmenace,
             .sc_triangleshot, .sc_stripaccessary, .lg_rageburst, .lg_overbrand, .lg_moonslasher,
             .lg_hesperuslit, .sr_crescentelbow_autospell, .gn_cart_tornado, .iq_first_brand, .iq_second_flame,
             .iq_second_faith, .iq_second_judgement, .cd_effligo, .cd_petitio, .shc_savage_impact,
             .shc_eternal_slash, .shc_fatal_shadow_crow, .mt_axe_stomp, .mt_rush_quake, .bo_woodenwarrior,
             .bo_wooden_fairy, .bo_creeper, .bo_helltree, .abr_battle_buster, .abr_dual_cannon_fire,
             .abr_net_repair, .abr_net_support, .abr_infinity_buster:
            motion = 2
            effectID = .ef_none
            return SkillActionInfo(effectID: effectID, motion: motion)
        default:
            break
        }

        if (5401...5507).contains(skillID.rawValue) || (6001...6006).contains(skillID.rawValue) || (6525...6606).contains(skillID.rawValue) {
            effectID = .ef_none
        }

        return SkillActionInfo(effectID: effectID, motion: motion)
    }
}
