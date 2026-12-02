//
//  SkillUnitEffectInfo.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/1.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokEffects

struct SkillUnitEffectInfo {
    struct EntryEffect {
        let effectID: EffectID
        let passesLevel: Bool
        let delay: TimeInterval
        let strTransform: STREffectTransform?
        let followCamera: Bool?
        let requiresVisible: Bool

        init(
            _ effectID: EffectID,
            passesLevel: Bool = false,
            delay: TimeInterval = 0,
            strTransform: STREffectTransform? = nil,
            followCamera: Bool? = nil,
            requiresVisible: Bool = false
        ) {
            self.effectID = effectID
            self.passesLevel = passesLevel
            self.delay = delay
            self.strTransform = strTransform
            self.followCamera = followCamera
            self.requiresVisible = requiresVisible
        }
    }

    enum TickBehavior {
        case none
        case keepAlive(
            effectID: EffectID,
            shakesCamera: Bool = false,
            randomSubEffects: [EffectID] = []
        )
        case oneShot(
            effects: [EffectID],
            passesDoubleRangeAsLevel: Bool = false,
            usesDetonationEffectThenSwitchesTo: EffectID? = nil
        )
        case periodic(
            effectID: EffectID,
            minimalEffectID: EffectID? = nil,
            intervalSourceEffectID: EffectID? = nil,
            intervalOffset: Int,
            soundName: String? = nil,
            colorChannels: [Int32]? = nil
        )
        case areaScatter(
            effectID: EffectID,
            extraEffectY: Float = 0
        )
    }

    static func trapModelName(for unitID: SkillUnitID) -> String? {
        switch unitID {
        case .blastmine, .reverberation, .netherworld, .wallofthorn:
            K2L("외부소품\\트랩03_3.rsm")
        case .skidtrap:
            K2L("외부소품\\트랩02.rsm")
        case .thorns_trap:
            K2L("event\\3차트랩_가시01.rsm")
        case .landmine:
            K2L("외부소품\\트랩03.rsm")
        case .shockwave:
            K2L("외부소품\\트랩03_6.rsm")
        case .sandman:
            K2L("외부소품\\트랩03_4.rsm")
        case .flasher:
            K2L("외부소품\\트랩03_5.rsm")
        case .freezingtrap:
            K2L("외부소품\\트랩03_2.rsm")
        case .claymoretrap:
            K2L("외부소품\\트랩04.rsm")
        case .talkiebox:
            K2L("외부소품\\트랩05.rsm")
        case .anklesnare, .earthstrain:
            K2L("외부소품\\트랩01.rsm")
        case .magentatrap:
            K2L("event\\3차트랩_변화01.rsm")
        case .cobalttrap:
            K2L("event\\3차트랩_변수01.rsm")
        case .maizetrap:
            K2L("event\\3차트랩_변지01.rsm")
        case .verduretrap:
            K2L("event\\3차트랩_변풍01.rsm")
        case .firingtrap:
            K2L("event\\3차트랩_화01.rsm")
        case .iceboundtrap:
            K2L("event\\3차트랩_수01.rsm")
        case .electricshocker:
            K2L("event\\3차트랩_풍01.rsm")
        case .clusterbomb:
            K2L("event\\3차트랩_지01.rsm")
        case .deepblindtrap:
            "effect\\deepblindtrap\\deep_trap.rsm2"
        case .solidtrap:
            "effect\\solidtrap\\sol_trap.rsm2"
        case .swifttrap:
            "effect\\swifttrap\\swi_trap.rsm2"
        case .flametrap:
            "effect\\flametrap\\fla_trap.rsm2"
        default:
            nil
        }
    }

    static func showsTrapModelOnEntry(for unitID: SkillUnitID) -> Bool {
        switch unitID {
        case .trap, .blastmine, .skidtrap, .anklesnare, .landmine, .talkiebox,
             .thorns_trap, .sandman, .flasher, .freezingtrap, .claymoretrap, .shockwave,
             .magentatrap, .cobalttrap, .maizetrap, .verduretrap,
             .electricshocker, .firingtrap, .clusterbomb, .iceboundtrap,
             .deepblindtrap, .solidtrap, .swifttrap, .flametrap:
            true
        default:
            false
        }
    }

    static func supportsVisibilityReveal(for unitID: SkillUnitID) -> Bool {
        if unitID.rawValue > SkillUnitID.trap.rawValue && unitID.rawValue <= SkillUnitID.talkiebox.rawValue {
            return true
        }
        switch unitID {
        case .deepblindtrap, .solidtrap, .swifttrap, .flametrap:
            return true
        default:
            return false
        }
    }

    static func entrySoundName(for unitID: SkillUnitID) -> String? {
        switch unitID {
        case .firewall, .fire_mantle:
            "effect\\EF_FireWall.wav"
        case .kaen:
            Int.random(in: 0..<8) == 0 ? K2L("effect\\화염진.wav") : nil
        case .kings_grace:
            "effect\\lg_kings_grace.wav"
        case .magma_eruption:
            "effect\\NC_MAGMA_ERUPTION.wav"
        case .nyanggrass:
            "effect\\su_nyanggrass.wav"
        case .creatingstar:
            K2L("effect\\g카트토네이도.wav")
        default:
            nil
        }
    }

    static func detonationEffectID(for unitID: SkillUnitID, level: Int) -> EffectID? {
        switch unitID {
        case .grounddrift_wind, .electricshocker, .firingtrap, .clusterbomb, .claymoretrap:
            .ef_claymore
        case .wallofthorn, .warmer, .blastmine:
            .ef_blastminebomb
        case .grounddrift_dark, .grounddrift_fire, .grounddrift_neutral, .flasher:
            .ef_flasher
        case .grounddrift_poison, .magentatrap, .cobalttrap, .maizetrap, .verduretrap, .sandman:
            .ef_sandman
        case .iceboundtrap, .grounddrift_water, .freezingtrap:
            .ef_freezing
        case .reverberation, .netherworld:
            .ef_stormkick6
        case .seedtrap:
            switch level {
            case 1: .ef_bio5_plant_green
            case 2: .ef_bio5_plant_blue
            case 3: .ef_bio5_plant_yellow
            case 4: .ef_bio5_plant_white
            case 5: .ef_bio5_plant_red
            default: nil
            }
        default:
            nil
        }
    }

    static func entryEffects(for unitID: SkillUnitID?, rawUnitID: Int, level: Int) -> [EntryEffect] {
        guard let unitID else {
            // Blast Forge ground unit uses raw job ID 20856.
            if rawUnitID == 20856 {
                return [EntryEffect(.ef_blast_forge)]
            }
            return []
        }

        switch unitID {
        case .electricshocker:
            return [EntryEffect(.ef_shockwave)]
        case .shockwave:
            return [EntryEffect(.ef_shockwave, requiresVisible: true)]
        case .pneuma:
            return [EntryEffect(.ef_pneuma)]
        case .b_trap:
            switch level {
            case 1:
                return [EntryEffect(.ef_bind_trap1)]
            case 2, 3:
                return [EntryEffect(.ef_bind_trap2)]
            case 4, 5:
                return [EntryEffect(.ef_bind_trap3)]
            default:
                return []
            }
        case .catnippowder:
            return [EntryEffect(.ef_su_cn_powdering, passesLevel: true)]
        case .nyanggrass:
            return [EntryEffect(.ef_su_lope, passesLevel: true)]
        case .creatingstar:
            return [EntryEffect(.ef_thunder_plazma_blast)]
        case .pneumaticus_procella:
            return [EntryEffect(.ef_pneumaticus_procella, passesLevel: true)]
        case .rain_of_crystal:
            return [EntryEffect(.ef_rain_of_crystal_particles, passesLevel: true)]
        case .violent_quake:
            return [EntryEffect(.ef_violent_quake_bottom, passesLevel: true)]
        case .astral_strike:
            return [EntryEffect(.ef_astral_strike, passesLevel: true)]
        case .mystery_illusion:
            return [EntryEffect(.ef_mystery_illusion_bottom, passesLevel: true)]
        case .tornado_storm:
            return [
                EntryEffect(.ef_tornado_storm, passesLevel: true),
                EntryEffect(.ef_tornado_storm_bottom, passesLevel: true),
            ]
        case .all_bloom:
            return [
                EntryEffect(.ef_all_bloom, passesLevel: true),
                EntryEffect(.ef_all_bloom_bottom, passesLevel: true),
            ]
        case .floral_flare_road:
            return [EntryEffect(.ef_floral_flare_road, passesLevel: true)]
        case .strantum_tremor:
            let transform = STREffectTransform(angle: 90)
            return [
                EntryEffect(.ef_stratum_tremor, passesLevel: true, strTransform: transform, followCamera: true),
                EntryEffect(.ef_stratum_tremor_bottom, passesLevel: true, strTransform: transform, followCamera: true),
            ]
        case .venom_swamp:
            return [EntryEffect(.ef_venom_swamp_bottom)]
        case .lightning_land:
            return [
                EntryEffect(.ef_lightning_land_bottom),
                EntryEffect(.ef_lightning_land),
            ]
        case .conflagration:
            return [
                EntryEffect(.ef_conflagration_bottom),
                EntryEffect(.ef_conflagration),
            ]
        case .abyss_square:
            return [
                EntryEffect(.ef_abyss_square_bottom),
                EntryEffect(.ef_abyss_square),
            ]
        case .acidified_zone_fire:
            return [
                EntryEffect(.ef_acidified_zone_fire_start),
                EntryEffect(.ef_acidified_zone_fire_start_bottom),
                EntryEffect(.ef_acidified_zone_fire_loop, delay: 10.0 / 1000.0),
                EntryEffect(.ef_acidified_zone_fire_loop_bottom, delay: 10.0 / 1000.0),
            ]
        case .acidified_zone_water:
            return [
                EntryEffect(.ef_acidified_zone_water_start),
                EntryEffect(.ef_acidified_zone_water_start_bottom),
                EntryEffect(.ef_acidified_zone_water_loop, delay: 10.0 / 1000.0),
                EntryEffect(.ef_acidified_zone_water_loop_bottom, delay: 10.0 / 1000.0),
            ]
        case .acidified_zone_wind:
            return [
                EntryEffect(.ef_acidified_zone_wind_start),
                EntryEffect(.ef_acidified_zone_wind_start_bottom),
                EntryEffect(.ef_acidified_zone_wind_loop, delay: 10.0 / 1000.0),
                EntryEffect(.ef_acidified_zone_wind_loop_bottom, delay: 10.0 / 1000.0),
            ]
        case .acidified_zone_ground:
            return [
                EntryEffect(.ef_acidified_zone_ground_start),
                EntryEffect(.ef_acidified_zone_ground_start_bottom),
                EntryEffect(.ef_acidified_zone_ground_loop, delay: 10.0 / 1000.0),
                EntryEffect(.ef_acidified_zone_ground_loop_bottom, delay: 10.0 / 1000.0),
            ]
        case .cane_of_evil_eye:
            return [EntryEffect(.ef_cane_of_evil_eye)]
        case .deepblindtrap:
            return [EntryEffect(.ef_deep_blind_trap, requiresVisible: true)]
        case .solidtrap:
            return [EntryEffect(.ef_solid_trap, requiresVisible: true)]
        case .swifttrap:
            return [EntryEffect(.ef_swift_trap, requiresVisible: true)]
        case .flametrap:
            return [EntryEffect(.ef_flame_trap, requiresVisible: true)]
        default:
            return []
        }
    }

    static func revealEffects(for unitID: SkillUnitID) -> [EffectID] {
        switch unitID {
        case .shockwave:
            [.ef_shockwave]
        case .deepblindtrap:
            [.ef_deep_blind_trap]
        case .solidtrap:
            [.ef_solid_trap]
        case .swifttrap:
            [.ef_swift_trap]
        case .flametrap:
            [.ef_flame_trap]
        default:
            []
        }
    }

    static func tickBehavior(for unitID: SkillUnitID) -> TickBehavior {
        switch unitID {
        // Keep-alive ground effects
        case .manhole:
            .keepAlive(effectID: .ef_bottom_manhole)
        case .earthstrain:
            .keepAlive(effectID: .ef_heavensdrive, shakesCamera: true)
        case .sanctuary:
            .keepAlive(effectID: .ef_bottom_sanc)
        case .demonstration:
            .keepAlive(effectID: .ef_demonstration)
        case .volcano:
            .keepAlive(effectID: .ef_bottom_vo)
        case .poisonsmoke:
            .keepAlive(
                effectID: .ef_poisonsmoke,
                randomSubEffects: [.ef_new_poisonsmoke_1, .ef_new_poisonsmoke_2]
            )
        case .fogwall:
            .keepAlive(effectID: .ef_bottom_fogwall)
        case .deluge:
            .keepAlive(effectID: .ef_bottom_de)
        case .suiton:
            .keepAlive(effectID: .ef_bottom_suiton)
        case .violentgale:
            .keepAlive(effectID: .ef_bottom_vi)
        case .landprotector:
            .keepAlive(effectID: .ef_bottom_la)
        case .dark_runner:
            .keepAlive(effectID: .ef_bottom_runner)
        case .dark_transfer:
            .keepAlive(effectID: .ef_bottom_transfer)
        case .basilica:
            .keepAlive(effectID: .ef_bottom_basilica)
        case .spiderweb:
            .keepAlive(effectID: .ef_bottom_spider)
        case .hermode:
            .keepAlive(effectID: .ef_bottom_hermode)
        case .gravitation:
            .keepAlive(effectID: .ef_gravitation)
        case .neutralbarrier:
            .keepAlive(effectID: .ef_bottom_barrier)
        case .gospel:
            .keepAlive(effectID: .ef_bottom_gospel)
        case .stealthfield:
            .keepAlive(effectID: .ef_bottom_stealth)
        case .venomdust:
            .keepAlive(effectID: .ef_venomdust2)
        case .magnus:
            .keepAlive(effectID: .ef_bottom_mag)
        case .firepillar_waiting, .windattack:
            .keepAlive(effectID: .ef_firepillaron)
        case .icewall, .deathwave, .waterattack:
            .keepAlive(effectID: .ef_icewall)
        case .tatamigaeshi:
            .keepAlive(effectID: .ef_tatami)
        case .water_barrier:
            .keepAlive(effectID: .ef_bottom_de2)

        // One-shot first-tick effects
        case .epiclesis:
            .oneShot(effects: [.ef_new_epiclesis_aura, .ef_new_epiclesis])
        case .evilland:
            .oneShot(effects: [.ef_evilland], passesDoubleRangeAsLevel: true)
        case .cloud_kill:
            .oneShot(effects: [.ef_cloud_kill])
        case .glittering_greed:
            .oneShot(effects: [.ef_tetra_vortex_fire_sub])
        case .seedtrap:
            .oneShot(effects: [], usesDetonationEffectThenSwitchesTo: .ef_new_feintbomb)

        // Periodic ground effects
        case .benedictio:
            .periodic(effectID: .ef_benedictio, intervalOffset: 8)
        case .firepillar_active:
            .periodic(effectID: .ef_firepillarbomb, intervalOffset: 8)
        case .quagmire:
            .periodic(effectID: .ef_quagmire, minimalEffectID: .ef_quagmire_visual, intervalOffset: 20)
        case .warp_active:
            .periodic(effectID: .ef_readyportal2, intervalOffset: 8)
        case .warp_waiting:
            .periodic(effectID: .ef_portal2, intervalOffset: 8)
        case .dimensiondoor:
            .periodic(effectID: .ef_forestlight6, intervalOffset: 8)
        case .chaospanic:
            .periodic(effectID: .ef_bottom_ani, intervalOffset: 8)
        case .maelstrom:
            .periodic(effectID: .ef_bottom_maelstrom, intervalOffset: 8)
        case .reverberation:
            .periodic(effectID: .ef_bot_reverb, intervalOffset: 8, soundName: "effect\\REVERBERATION.wav")
        case .netherworld:
            .periodic(effectID: .ef_bot_reverb2, intervalOffset: 8, soundName: "effect\\POEMOFNETHERWORLD.wav")
        case .severe_rainstorm:
            .periodic(
                effectID: .ef_new_severerainstorm,
                intervalSourceEffectID: .ef_rain_particle,
                intervalOffset: 8,
                soundName: "effect\\rainstorm.wav"
            )
        case .bloodylust:
            .periodic(effectID: .ef_bottom_bloodylust, intervalOffset: 8)
        case .callfamily:
            .periodic(effectID: .ef_portal3, intervalOffset: 8)
        case .safetywall:
            .periodic(effectID: .ef_glasswall2, intervalOffset: 7)
        case .firewall, .fire_mantle:
            .periodic(effectID: .ef_firewall, intervalOffset: 7)
        case .firewalk:
            .periodic(effectID: .ef_firewall2, intervalOffset: 7)
        case .electricwalk:
            .periodic(effectID: .ef_shockwave2, intervalOffset: 7)
        case .vacuum_extreme:
            .periodic(effectID: .ef_vacuum, intervalOffset: 1, soundName: K2L("effect\\S스펠피스트.wav"))
        case .hells_plant:
            .periodic(effectID: .ef_hellsplant, intervalOffset: 1, soundName: K2L("effect\\G가시나무덫.wav"))
        case .kaen:
            .periodic(effectID: .ef_kaen, intervalOffset: 1)
        case .grounddrift_wind:
            .periodic(effectID: .ef_lightning_s, intervalOffset: 1)
        case .grounddrift_dark:
            .periodic(effectID: .ef_blind_s, intervalOffset: 1)
        case .grounddrift_poison:
            .periodic(effectID: .ef_poison_s, intervalOffset: 1)
        case .grounddrift_water:
            .periodic(effectID: .ef_freezing_s, intervalOffset: 1)
        case .grounddrift_fire:
            .periodic(effectID: .ef_flare_s, intervalOffset: 1)
        case .grounddrift_neutral:
            .periodic(effectID: .ef_su_lunatic_carrot_beat, intervalOffset: 1)
        case .wallofthorn:
            .periodic(effectID: .ef_wallofthorn, intervalOffset: 1)
        case .zephyr:
            .periodic(effectID: .ef_stormkick7, intervalOffset: 1)
        case .power_of_gaia:
            .periodic(effectID: .ef_power_of_gaia, intervalOffset: 1)
        case .demonic_fire, .fire_insignia:
            .periodic(effectID: .ef_demonicfire, intervalOffset: 1, soundName: "effect\\EF_FireWall.wav")
        case .water_insignia:
            .periodic(
                effectID: .ef_demonicfire,
                intervalOffset: 1,
                soundName: "effect\\EF_FireWall.wav",
                colorChannels: [20, 20, 180]
            )
        case .wind_insignia:
            .periodic(
                effectID: .ef_demonicfire,
                intervalOffset: 1,
                soundName: "effect\\EF_FireWall.wav",
                colorChannels: [20, 180, 20]
            )
        case .earth_insignia:
            .periodic(
                effectID: .ef_demonicfire,
                intervalOffset: 1,
                soundName: "effect\\EF_FireWall.wav",
                colorChannels: [40, 40, 40]
            )
        case .fire_expansion_smoke_powder:
            .periodic(effectID: .ef_demonicfire2, intervalOffset: 1, soundName: "effect\\EF_FireWall.wav")
        case .fire_expansion_tear_gas:
            .periodic(effectID: .ef_demonicfire3, intervalOffset: 1, soundName: "effect\\EF_FireWall.wav")
        case .warmer:
            .periodic(effectID: .ef_demonicfire4, intervalOffset: 1, soundName: K2L("effect\\S워머.wav"))
        case .icemine:
            .periodic(effectID: .ef_icemine, intervalOffset: 1)
        case .flamecross, .hellburning:
            .periodic(effectID: .ef_firewall, intervalOffset: 1)
        case .kings_grace:
            .periodic(effectID: .ef_lg_kings_grace, intervalOffset: 1)
        case .magma_eruption:
            .periodic(effectID: .ef_nc_magma_eruption, intervalOffset: 1)
        case .fire_rain:
            .periodic(effectID: .ef_fire_rain, intervalOffset: 1)

        // Area-scatter ground effects
        case .poison_mist:
            .areaScatter(effectID: .ef_poison_mist, extraEffectY: 20.0)
        case .lava_slide:
            .areaScatter(effectID: .ef_lava_slide)
        case .volcanic_ash:
            .areaScatter(effectID: .ef_volcanic_ash, extraEffectY: 20.0)
        case .zenkai_water:
            .areaScatter(effectID: .ef_ko_zenkai_water)
        case .zenkai_land:
            .areaScatter(effectID: .ef_ko_zenkai_land)
        case .zenkai_fire:
            .areaScatter(effectID: .ef_ko_zenkai_fire)
        case .zenkai_wind:
            .areaScatter(effectID: .ef_ko_zenkai_wind)
        case .makibishi:
            .areaScatter(effectID: .ef_ko_makibishi)
        case .venomfog:
            .areaScatter(effectID: .ef_venomfog)

        default:
            .none
        }
    }
}
