//
//  ParticleEffectRegistry.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokConstants

/// Static registry mapping built-in `EffectID`s to their `ParticleEffect` types.
enum ParticleEffectRegistry {
    private static let effectTypes: [EffectID : ParticleEffect.Type] = {
        var table: [EffectID : ParticleEffect.Type] = [
            // Core emitters & map script effects
            .ef_emitter: EmitterEffect.self,
            .ef_animated_emitter: AnimatedEmitterEffect.self,
            .ef_magic_floor: MagicFloorEffect.self,
            .ef_evils_paw: EvilsPawEffect.self,
            .ef_wind_effect: WindEffect.self,

            // Atmosphere & ground effects
            .ef_smoke: SmokeEffect.self,
            .ef_cherryblossom: CherryBlossomEffect.self,
            .ef_mapchain: MapChainEffect.self,
            .ef_ra_unlimit: CommonFloorEffect.self,
            .ef_power_of_gaia: RectUpEffect.self,
            .ef_warning_plane: WarningPlaneEffect.self,
            .ef_map_cloud: CloudEffect.self,

            // Range & utility effects
            .ef_kg_kagehumi: SquareRangeEffect.self,
            .ef_ko_makibishi: CellRangeEffect.self,
            .ef_change_size: ChangeSizeEffect.self,
            .ef_show_effect: ShowEffect.self,

            // Character particle bundles
            .ef_kr_chop_chop: ChopChopClawMarksEffect.self,

            // Level auras
            .ef_level99: Level99Effect.self,
            .ef_level99_orb1: Level99Orb1Effect.self,
            .ef_level99_orb2: Level99Orb2Effect.self,
            .ef_level150: Level150Effect.self,
            .ef_level150_sub: Level150SubEffect.self,
            .ef_level160: Level150Effect.self,
            .ef_level160_sub: Level150SubEffect.self,
            .ef_level185: Level150Effect.self,
            .ef_level185_sub: Level150SubEffect.self,
            .ef_level4th: Level150Effect.self,
            .ef_level4th_sub: Level150SubEffect.self,

            // Heal & spirit absorption
            .ef_heal: HealEffect.self,
            .ef_heal2: HealEffect.self,
            .ef_heal3: HealEffect.self,
            .ef_heal4: HealEffect.self,
            .ef_absorbspirits: HealEffect.self,
            .ef_heal_purple: HealEffect.self,
            .ef_heal_cyan: HealEffect.self,
            .ef_heal_yellow: HealEffect.self,

            // Drop item & random option beacons
            .ef_dropitem_pink: DropItemEffect.self,
            .ef_dropitem_yellow: DropItemEffect.self,
            .ef_dropitem_purple: DropItemEffect.self,
            .ef_dropitem_blue: DropItemEffect.self,
            .ef_dropitem_green: DropItemEffect.self,
            .ef_dropitem_red: DropItemEffect.self,
            .ef_randomopt_silver: RandomOptEffect.self,
            .ef_randomopt_blue: RandomOptEffect.self,
            .ef_randomopt_orange: RandomOptEffect.self,

            // Footprints
            .ef_footprint: FootprintEffect.self,
            .ef_footprint_str: FootprintSTREffect.self,

            // Projectiles, throws & curved trajectories
            .ef_acidified_zone_fire: AcidifiedThrow.self,
            .ef_acidified_zone_water: AcidifiedThrow.self,
            .ef_acidified_zone_wind: AcidifiedThrow.self,
            .ef_acidified_zone_ground: AcidifiedThrow.self,
            .ef_new_axeboomerang: AxeBoomerang.self,
            .ef_shield_shooting: AxeBoomerang.self,
            .ef_new_cart_cannon: CartCannon.self,
            .ef_new_chargingpierce: ChargingPierceEffect.self,
            .ef_dk_chargingpierce: ChargingPierceNewEffect.self,
            .ef_crescivebolt: CresciveBolt.self,
            .ef_crimsonarrow: CrimsonArrowEffect.self,
            .ef_rhythmshooting_shot: CrimsonArrowEffect.self,
            .ef_frenzy_shot: CrimsonArrowEffect.self,
            .ef_unlucky_rush: CrimsonArrowEffect.self,
            .ef_judgement_cross_shot: CrimsonArrowEffect.self,
            .ef_hawk_boomerang: HawkVumerangEffect.self,
            .ef_savage_impact: SavageImpactEffect.self,
            .ef_spr_arrow: SprArrowEffect.self,
            .ef_su_sv_stemspear_effect: StemSpearEffect.self,
            .ef_storm_cannon: StormCannonEffect.self,
            .ef_su_svg_spirit_effect: SvgSpiritEffect.self,
            .ef_throwitem: ThrowItemEffect.self,
            .ef_throwitem2: ThrowItemEffect.self,
            .ef_throwitem3: ThrowItemEffect.self,
            .ef_throwitem4: ThrowItemEffect.self,
            .ef_throwitem4_1: ThrowItemEffect.self,
            .ef_throwitem5: ThrowItemEffect.self,
            .ef_throwitem6: ThrowItemEffect.self,
            .ef_throwitem7: ThrowItemEffect.self,
            .ef_throwitem8: ThrowItemEffect.self,
            .ef_throwitem9: ThrowItemEffect.self,
            .ef_throwitem10: ThrowItemEffect.self,
            .ef_throwitem11: ThrowItemEffect.self,
            .ef_throw_bakuretsu: ThrowItemEffect.self,
            .ef_throw_happokunai: ThrowItemEffect.self,
            .ef_throw_multiple_coin: ThrowItemEffect.self,
            .ef_kaihou: ThrowItemEffect.self,
            .ef_new_triangleshot_arrow: TriangleShotArrow.self,
            .ef_kr_thundering_orb: ThunderingOrbEffect.self,
            .ef_dr_wind_bomb: WindBombEffect.self,

            // AOE, traps, rain, whirlwinds & rotating magic
            .ef_su_lunatic_carrot_beat_meteor_shower: MeteorEffect.self,
            .ef_su_lunatic_carrot_beat_meteor_shower2: MeteorEffect.self,
            .ef_su_cn_meteor_fall: MeteorEffect.self,
            .ef_su_cn_meteor_fall2: MeteorEffect.self,
            .ef_new_severerainstorm: SevereRainStormEffect.self,
            .ef_rain_of_crystal_particles: SevereRainStormEffect.self,
            .ef_diamond_storm: SevereRainStormEffect.self,
            .ef_ig_cross_rain: SevereRainStormEffect.self,
            .ef_cross_rain: SevereRainStormEffect.self,
            .ef_ske_twinkling_galaxy: SevereRainStormEffect.self,
            .ef_ske_twinkling_galaxy_star: SevereRainStormEffect.self,
            .ef_ske_star_cannon: SevereRainStormEffect.self,
            .ef_nw_grenades_dropping: SevereRainStormEffect.self,
            .ef_nw_mission_bombard: SevereRainStormEffect.self,
            .ef_hn_jupitel_thunder_storm: JupitelThunderStormEffect.self,
            .ef_evilland: EvilLandEffect.self,
            .ef_bind_trap1: BindTrapEffect.self,
            .ef_bind_trap2: BindTrapEffect.self,
            .ef_bind_trap3: BindTrapEffect.self,
            .ef_stormkick: StormKickEffect.self,
            .ef_stormkick8: StormKickEffect.self,
            .ef_ko_huumaranka: ScatterEffect.self,
            .ef_rotate_huumaranka: RotateItemEffect.self,
            .ef_rotate_line_gray: RotateLineEffect.self,
            .ef_rotate_line_blue: RotateLineEffect.self,
            .ef_gravity_control: GravityControlEffect.self,
            .ef_block_seal_gravity_control: GravityControlEffect.self,
            .ef_gale_storm: GaleStormEffect.self,
            .ef_violentquake: ViolentQuakeEffect.self,
            .ef_all_bloom_ground: ViolentQuakeEffect.self,
            .ef_astral_strike: AstralStrikeEffect.self,
            .ef_cloud_kill: CloudKillEffect.self,
            .ef_new_cloud_kill: NewCloudKillEffect.self,
            .ef_ss_fuumashouaku: FuumaShouakuEffect.self,
            .ef_blast_forge: BlastForgeEffect.self,

            // Orbiting spheres, stances, summons & counters
            .ef_chookgi: EnergyOrbEffect.self,
            .ef_chookgi_water: EnergyOrbEffect.self,
            .ef_chookgi_ground: EnergyOrbEffect.self,
            .ef_chookgi_fire: EnergyOrbEffect.self,
            .ef_chookgi_wind: EnergyOrbEffect.self,
            .ef_ob_gensou: EnergyOrbEffect.self,
            .ef_wm_frigg_song: FriggSongEffect.self,
            .ef_spritemable: SpriteMableEffect.self,
            .ef_tunaparty: TunaPartyEffect.self,
            .ef_su_cn_powdering: PowderingEffect.self,
            .ef_su_sv_roottwist: RootTwistEffect.self,
            .ef_su_lope: NyanggrassEffect.self,
            .ef_rl_b_trap: RichsCoinEffect.self,
            .ef_lightsphere_sun: LightSphereEffect.self,
            .ef_lightsphere_moon: LightSphereEffect.self,
            .ef_lightsphere_star: LightSphereEffect.self,
            .ef_novaexplosing: StarEmperorEffect.self,
            .ef_star_emperor: StarEmperorEffect.self,
            .ef_sun_stance: SunStanceEffect.self,
            .ef_lunar_stance: SunStanceEffect.self,
            .ef_star_stance: SunStanceEffect.self,
            .ef_universe_stance: SunStanceEffect.self,
            .ef_soul_unity: SoulUnityEffect.self,
            .ef_soul_collect: SoulCollectEffect.self,
            .ef_tetra_vortex_ball_1: TetraBallEffect.self,
            .ef_tetra_vortex_ball_2: TetraBallEffect.self,
            .ef_tetra_vortex_ball_3: TetraBallEffect.self,
            .ef_tetra_vortex_ball_4: TetraBallEffect.self,
            .ef_dk_servantweapon: ServantWeaponNewEffect.self,
            .ef_servantweapon: ServantWeaponEffect.self,
            .ef_climax: ClimaxEffect.self,
            .ef_eternal_slash_count: EternalSlashCountEffect.self,
            .ef_from_the_abyss_effect: FromTheAbyssEffect.self,
            .ef_talisman_mark: TalismanMarkEffect.self,

            // Remaining combat, fullscreen & resource-switcher effects
            .ef_fallen_angel: FallenAngelEffect.self,
            .ef_thunder_plazma_blast: JupitelThunderHitEffect.self,
            .ef_floral_flare_road: FloralFlareRoadEffect.self,
            .ef_a_machine: AMachineEffect.self,
            .ef_dancing_knife: DancingKnifeEffect.self,
            .ef_competentia_effect: CompetentiaEffect.self,
            .ef_shc_shadow_exceed: ShadowExceedNewEffect.self,
            .ef_shadow_exceed: ShadowExceedEffect.self,
            .ef_petitio: PetitioEffect.self,
            .ef_pneumaticus_procella: PneumaticusProcellaEffect.self,
            .ef_eternal_slash: EternalSlashAttackEffect.self,
            .ef_second_faith_hit: RandomHitEffect.self,
            .ef_second_judgement: RandomHitEffect.self,
            .ef_niflheim_cast_cylinder: CylinderEffect.self,
            .ef_frostbite_screen: FullScreenEffect.self,
            .ef_npc_curse_of_red_cube: CurseOfCubeEffect.self,
            .ef_npc_curse_of_blue_cube: CurseOfCubeEffect.self,
            .ef_cane_of_evil_eye: CaneOfEvilEyeEffect.self,
            .ef_kr_ice_pillar_loop: EffectResourceSwitcher.self,
            .ef_kr_ice_pillar_loop_bottom: EffectResourceSwitcher.self,
        ]

        // Sprite effects (39 IDs)
        for effectID in SpriteEffect.supportedEffectIDs {
            table[effectID] = SpriteEffect.self
        }

        return table
    }()

    static let supportedEffectIDs: [EffectID] = {
        effectTypes.keys.sorted()
    }()

    static func supports(_ effectID: EffectID) -> Bool {
        effectTypes[effectID] != nil
    }

    @MainActor
    static func make(id: UUID = UUID(), request: EffectSpawnRequest) -> ParticleEffect? {
        effectTypes[request.effectID]?.init(id: id, request: request)
    }
}
