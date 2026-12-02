//
//  SkillActionHook+Status.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/1.
//

import Foundation
import RagnarokConstants
import RagnarokEffects

extension SkillActionHook {
    static func statusBeginHook(for statusID: OfficialStatusChangeID, value1: Int) -> SkillActionHook {
        var hook = SkillActionHook()
        switch statusID {
        case .efst_attack_stance:
            hook.effects.append(EffectSpawn(target: .named("new_attack_stance_loop_bottom"), anchor: .source))
        case .efst_guardian_s:
            hook.effects.append(EffectSpawn(target: .named("new_guardianshield_buff_start"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("new_guardianshield_buff_loop"), anchor: .source))
        case .efst_guard_stance:
            hook.effects.append(EffectSpawn(target: .named("new_guard_stance_loop_bottom"), anchor: .source))
        case .efst_holy_s:
            hook.effects.append(EffectSpawn(target: .named("new_holy_shield_loop"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("new_holy_shield_loop_bottom"), anchor: .source))
        case .efst_spear_scar:
            hook.effects.append(EffectSpawn(target: .named("new_grand_judgement_buff"), anchor: .source))
        case .efst_ultimate_s:
            hook.effects.append(EffectSpawn(target: .named("ultimate_sacrifice_buff"), anchor: .source))
        case .efst_gradual_gravity:
            hook.effects.append(EffectSpawn(target: .id(.ef_agiup3), anchor: .source))
        case .efst_hidden_card:
            hook.effects.append(EffectSpawn(target: .named("hiddencard_thunder"), anchor: .source))
        case .efst_intensive_aim_count:
            if (0...10).contains(value1) {
                hook.effects.append(EffectSpawn(
                    target: .named(String(format: "intensive_aim_%02d", value1)),
                    anchor: .source
                ))
                if value1 == 10 {
                    hook.effects.append(EffectSpawn(target: .named("intensiveaim_full"), anchor: .source))
                }
            }
        case .efst_nightmare:
            hook.effects.append(EffectSpawn(target: .named("efst_nightmare"), anchor: .source))
        case .efst_shadow_clock:
            hook.effects.append(EffectSpawn(target: .named("kagekakusi"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .id(.ef_graybody), anchor: .source))
        case .efst_dawn_moon:
            hook.effects.append(EffectSpawn(target: .named("ske_rising_moon_04"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("ske_rising_moon_05"), anchor: .source))
        case .efst_midnight_moon:
            hook.effects.append(EffectSpawn(target: .named("ske_rising_moon_02"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("ske_rising_moon_03"), anchor: .source))
        case .efst_noon_sun:
            hook.effects.append(EffectSpawn(target: .named("ske_rising_sun_02"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("ske_rising_sun_03"), anchor: .source))
        case .efst_rising_moon:
            hook.effects.append(EffectSpawn(target: .named("ske_rising_moon_00"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("ske_rising_moon_01"), anchor: .source))
        case .efst_rising_sun:
            hook.effects.append(EffectSpawn(target: .named("ske_rising_sun_00"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("ske_rising_sun_01"), anchor: .source))
        case .efst_sky_enchant:
            hook.effects.append(EffectSpawn(target: .named("ske_enchanting_sky_00"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("ske_enchanting_sky_01"), anchor: .source))
        case .efst_star_burst:
            hook.effects.append(EffectSpawn(target: .id(.ef_ske_twinkling_galaxy), anchor: .source))
        case .efst_sunset_sun:
            hook.effects.append(EffectSpawn(target: .named("ske_rising_sun_04"), anchor: .sourceWorld))
            hook.effects.append(EffectSpawn(target: .named("ske_rising_sun_05"), anchor: .source))
        case .efst_heaven_and_earth:
            hook.effects.append(EffectSpawn(target: .named("soul_of_heaven_and_earth_buff"), anchor: .source))
        case .efst_t_first_god:
            hook.effects.append(EffectSpawn(target: .id(.ef_talisman_mark), anchor: .source, level: 1))
        case .efst_t_second_god:
            hook.effects.append(EffectSpawn(target: .id(.ef_talisman_mark), anchor: .source, level: 2))
        case .efst_t_third_god:
            hook.effects.append(EffectSpawn(target: .id(.ef_talisman_mark), anchor: .source, level: 3))
        case .efst_t_fourth_god:
            hook.effects.append(EffectSpawn(target: .id(.ef_talisman_mark), anchor: .source, level: 4))
        case .efst_t_fiveth_god:
            hook.effects.append(EffectSpawn(target: .named("circle_directions_elements_loop"), anchor: .source))
        case .efst_hogogong:
            hook.effects.append(EffectSpawn(target: .named("howling_of_chul_ho_scared"), anchor: .source))
        case .efst_marine_festival:
            hook.effects.append(EffectSpawn(target: .named("marine_festival_of_ki_sul"), anchor: .sourceWorld))
        case .efst_sandy_festival:
            hook.effects.append(EffectSpawn(target: .named("sandy_festival_of_ki_sul"), anchor: .sourceWorld))
        case .efst_temporary_communion:
            hook.effects.append(EffectSpawn(target: .named("temporary_communion_buff_bottom"), anchor: .source))
            hook.effects.append(EffectSpawn(target: .named("temporary_communion_buff"), anchor: .source))
        case .efst_ain_rhapsody:
            hook.effects.append(EffectSpawn(target: .id(.ef_status_res_down), anchor: .sourceWorld))
        case .efst_gef_nocturn:
            hook.effects.append(EffectSpawn(target: .id(.ef_status_mres_down), anchor: .sourceWorld))
        case .efst_jawaii_serenade:
            hook.effects.append(EffectSpawn(target: .id(.ef_status_smatk_up), anchor: .sourceWorld))
        case .efst_mystic_symphony:
            hook.effects.append(EffectSpawn(target: .named("mysticsymphony_note"), anchor: .source))
        case .efst_pron_march:
            hook.effects.append(EffectSpawn(target: .id(.ef_status_patk_up), anchor: .sourceWorld))
        case .efst_calamitygale:
            hook.effects.append(EffectSpawn(target: .named("calumitygale_loop"), anchor: .source))
        default:
            break
        }
        return hook
    }

    static func additionalStatusIDsToClearOnEnd(for statusID: OfficialStatusChangeID) -> [OfficialStatusChangeID] {
        switch statusID {
        case .efst_intensive_aim:
            [.efst_intensive_aim_count]
        case .efst_t_first_god, .efst_t_second_god, .efst_t_third_god, .efst_t_fourth_god:
            [.efst_t_first_god, .efst_t_second_god, .efst_t_third_god, .efst_t_fourth_god]
        default:
            []
        }
    }
}
