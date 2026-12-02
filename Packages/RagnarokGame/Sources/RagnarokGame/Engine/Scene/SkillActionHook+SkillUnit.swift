//
//  SkillActionHook+SkillUnit.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/1.
//

import Foundation
import RagnarokConstants
import RagnarokEffects

extension SkillActionHook {
    static func skillUnitCreateHook(for unitID: SkillUnitID, level: Int) -> SkillActionHook {
        var hook = SkillActionHook()
        switch unitID {
        case .cross_rain:
            hook.effects.append(EffectSpawn(target: .named("new_cross_rain_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_ig_cross_rain), anchor: .source, level: level))
        case .grenades_dropping:
            hook.effects.append(EffectSpawn(target: .id(.ef_nw_grenades_dropping), anchor: .source, level: level))
        case .mission_bombard:
            hook.effects.append(EffectSpawn(target: .named("mission_bombard"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("mission_bombard_fire"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("mission_bombard_fire_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .id(.ef_nw_mission_bombard), anchor: .source))
        case .totem_of_tutelary:
            hook.effects.append(EffectSpawn(target: .named("totem_of_tutelary_bottom_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("totem_of_tutelary_bottom_loop"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("totem_of_tutelary_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("totem_of_tutelary_loop"), anchor: .source))
        case .hyun_roks_breeze:
            hook.effects.append(EffectSpawn(target: .named("hyun_roks_breeze_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("hyun_roks_breeze"), anchor: .source))
        case .shinkirou:
            hook.effects.append(EffectSpawn(target: .named("shinkirou_idle_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("shinkirou_idle_loop"), anchor: .source))
        case .kunaikaiten, .kunaiwaikyoku, .kunaikussetsu:
            hook.effects.append(EffectSpawn(target: .named("kunaiarea_01_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("kunaiarea_01_loop"), anchor: .source))
        case .fuumashouaku:
            hook.effects.append(EffectSpawn(target: .id(.ef_ss_fuumashouaku), anchor: .sourceToTarget))
        case .jack_frost_nova:
            hook.effects.append(EffectSpawn(target: .named("jack_frost_nova_start_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("jack_frost_nova_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("jack_frost_nova_loop_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("jack_frost_nova_loop"), anchor: .source))
        case .ground_gravitation:
            hook.effects.append(EffectSpawn(target: .named("ground_gravitation_bottom_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("ground_gravitation_start"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("ground_gravitation_bottom_loop"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("ground_gravitation_loop"), anchor: .source))
        case .star_cannon:
            hook.effects.append(EffectSpawn(target: .id(.ef_ske_star_cannon), anchor: .source, level: level))
        case .twinkling_galaxy:
            hook.effects.append(EffectSpawn(target: .id(.ef_ske_twinkling_galaxy_star), anchor: .source, level: level))
        default:
            break
        }
        return hook
    }

    static func skillUnitRemoveHook(for unitID: SkillUnitID) -> SkillActionHook {
        var hook = SkillActionHook()
        switch unitID {
        case .totem_of_tutelary:
            hook.effects.append(EffectSpawn(target: .named("totem_of_tutelary_bottom_end"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("totem_of_tutelary_end"), anchor: .sourceWorld))
        case .shinkirou:
            hook.effects.append(EffectSpawn(target: .named("shinkirou_idle_end"), anchor: .sourceWorld))
        case .kunaikaiten, .kunaiwaikyoku, .kunaikussetsu:
            hook.effects.append(EffectSpawn(target: .named("kunaiarea_01_end"), anchor: .sourceWorld))
        case .jack_frost_nova:
            hook.effects.append(EffectSpawn(target: .named("jack_frost_nova_end"), anchor: .sourceWorld))
        default:
            break
        }
        return hook
    }
}
