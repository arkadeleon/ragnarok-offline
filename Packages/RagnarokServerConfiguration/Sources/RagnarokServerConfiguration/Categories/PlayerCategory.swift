//
//  PlayerCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

extension ConfigurationCategory {
    static let player: ConfigurationCategory = {
        let positiveInt32Range = 1...Int(Int32.max)
        let nonNegativeInt32Range = 0...Int(Int32.max)
        let statCapRange = 10...Int(Int16.max)
        let hpSpCapRange = 100...1_000_000_000
        let naturalHealRange = 500...Int(Int32.max)
        let aspdRange = 100...199
        let percentRange = 0...100

        return ConfigurationCategory(
            id: "player",
            title: String(localized: "category.player.title", bundle: .module),
            systemImage: "person.fill",
            sections: [
                Section(
                    id: "player.vitals_recovery",
                    title: String(localized: "section.player.vitals_recovery.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "hp_rate",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: positiveInt32Range, unit: .multiplier(base: 100), quickValues: [100, 150, 200, 500]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.hp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.hp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "sp_rate",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: positiveInt32Range, unit: .multiplier(base: 100), quickValues: [100, 150, 200, 500]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.sp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.sp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "restart_hp_rate",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: percentRange, unit: .percentage(base: 1), quickValues: [0, 50, 100]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.restart_hp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.restart_hp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "restart_sp_rate",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: percentRange, unit: .percentage(base: 1), quickValues: [0, 50, 100]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.restart_sp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.restart_sp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "natural_healhp_interval",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: naturalHealRange, unit: .milliseconds, quickValues: [2000, 4000, 6000, 10_000]),
                            confDefault: .int(6000),
                            title: String(localized: "field.battle_conf.natural_healhp_interval.title", bundle: .module),
                            description: String(localized: "field.battle_conf.natural_healhp_interval.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "natural_healsp_interval",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: naturalHealRange, unit: .milliseconds, quickValues: [2000, 4000, 8000, 10_000]),
                            confDefault: .int(8000),
                            title: String(localized: "field.battle_conf.natural_healsp_interval.title", bundle: .module),
                            description: String(localized: "field.battle_conf.natural_healsp_interval.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "natural_heal_skill_interval",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: naturalHealRange, unit: .milliseconds, quickValues: [3000, 5000, 10_000]),
                            confDefault: .int(10_000),
                            title: String(localized: "field.battle_conf.natural_heal_skill_interval.title", bundle: .module),
                            description: String(localized: "field.battle_conf.natural_heal_skill_interval.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_hp_lv99",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: hpSpCapRange, unit: .none, quickValues: [330_000, 500_000, 1_000_000]),
                            confDefault: .int(330_000),
                            title: String(localized: "field.battle_conf.max_hp_lv99.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_hp_lv99.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_hp_lv150",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: hpSpCapRange, unit: .none, quickValues: [660_000, 1_000_000, 2_000_000]),
                            confDefault: .int(660_000),
                            title: String(localized: "field.battle_conf.max_hp_lv150.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_hp_lv150.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_hp",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: hpSpCapRange, unit: .none, quickValues: [1_100_000, 2_000_000, 5_000_000]),
                            confDefault: .int(1_100_000),
                            title: String(localized: "field.battle_conf.max_hp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_hp.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_sp",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: hpSpCapRange, unit: .none, quickValues: [100_000, 500_000, 1_000_000]),
                            confDefault: .int(1_000_000),
                            title: String(localized: "field.battle_conf.max_sp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_sp.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "player.speed_weight",
                    title: String(localized: "section.player.speed_weight.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_aspd",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: aspdRange, unit: .none, quickValues: [190, 193, 195, 199]),
                            confDefault: .int(190),
                            title: String(localized: "field.battle_conf.max_aspd.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_aspd.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_third_aspd",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: aspdRange, unit: .none, quickValues: [193, 195, 199]),
                            confDefault: .int(193),
                            title: String(localized: "field.battle_conf.max_third_aspd.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_third_aspd.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_extended_aspd",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: aspdRange, unit: .none, quickValues: [193, 195, 199]),
                            confDefault: .int(193),
                            title: String(localized: "field.battle_conf.max_extended_aspd.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_extended_aspd.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_summoner_aspd",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: aspdRange, unit: .none, quickValues: [193, 195, 199]),
                            confDefault: .int(193),
                            title: String(localized: "field.battle_conf.max_summoner_aspd.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_summoner_aspd.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_walk_speed",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: 100...15_000, unit: .percentage(base: 1), quickValues: [150, 200, 300, 500]),
                            confDefault: .int(300),
                            title: String(localized: "field.battle_conf.max_walk_speed.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_walk_speed.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "rental_mount_speed_boost",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: percentRange, unit: .percentage(base: 1), quickValues: [0, 25, 50, 100]),
                            confDefault: .int(25),
                            title: String(localized: "field.battle_conf.rental_mount_speed_boost.title", bundle: .module),
                            description: String(localized: "field.battle_conf.rental_mount_speed_boost.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "major_overweight_rate",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: percentRange, unit: .percentage(base: 1), quickValues: [70, 90, 100]),
                            confDefault: .int(90),
                            title: String(localized: "field.battle_conf.major_overweight_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.major_overweight_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_cart_weight",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: 100...1_000_000, unit: .none, quickValues: [8000, 20_000, 50_000, 100_000]),
                            confDefault: .int(8000),
                            title: String(localized: "field.battle_conf.max_cart_weight.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_cart_weight.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "player.stats_defense",
                    title: String(localized: "section.player.stats_defense.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_parameter",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: statCapRange, unit: .none, quickValues: [99, 120, 150, 255]),
                            confDefault: .int(99),
                            title: String(localized: "field.battle_conf.max_parameter.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_parameter.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_trans_parameter",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: statCapRange, unit: .none, quickValues: [99, 120, 150, 255]),
                            confDefault: .int(99),
                            title: String(localized: "field.battle_conf.max_trans_parameter.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_trans_parameter.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_third_parameter",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: statCapRange, unit: .none, quickValues: [130, 150, 200, 255]),
                            confDefault: .int(130),
                            title: String(localized: "field.battle_conf.max_third_parameter.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_third_parameter.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_third_trans_parameter",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: statCapRange, unit: .none, quickValues: [130, 150, 200, 255]),
                            confDefault: .int(130),
                            title: String(localized: "field.battle_conf.max_third_trans_parameter.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_third_trans_parameter.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_fourth_parameter",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: statCapRange, unit: .none, quickValues: [130, 150, 200, 255]),
                            confDefault: .int(130),
                            title: String(localized: "field.battle_conf.max_fourth_parameter.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_fourth_parameter.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "transcendent_status_points",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: positiveInt32Range, unit: .none, quickValues: [52, 100, 200]),
                            confDefault: .int(52),
                            title: String(localized: "field.battle_conf.transcendent_status_points.title", bundle: .module),
                            description: String(localized: "field.battle_conf.transcendent_status_points.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_def",
                            sourceFile: "battle/player.conf",
                            modeScope: .prerenewalOnly,
                            kind: .int(range: nonNegativeInt32Range, unit: .none, quickValues: [99, 150, 200]),
                            confDefault: .int(99),
                            title: String(localized: "field.battle_conf.max_def.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_def.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "player.skills_behavior",
                    title: String(localized: "section.player.skills_behavior.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "player_skillfree",
                            sourceFile: "battle/player.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.player_skillfree.title", bundle: .module),
                            description: String(localized: "field.battle_conf.player_skillfree.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "player_skillup_limit",
                            sourceFile: "battle/player.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.player_skillup_limit.title", bundle: .module),
                            description: String(localized: "field.battle_conf.player_skillup_limit.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "basic_skill_check",
                            sourceFile: "battle/player.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.basic_skill_check.title", bundle: .module),
                            description: String(localized: "field.battle_conf.basic_skill_check.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "player_invincible_time",
                            sourceFile: "battle/player.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .milliseconds, quickValues: [0, 3000, 5000, 10_000]),
                            confDefault: .int(3000),
                            title: String(localized: "field.battle_conf.player_invincible_time.title", bundle: .module),
                            description: String(localized: "field.battle_conf.player_invincible_time.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "revive_onwarp",
                            sourceFile: "battle/player.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.revive_onwarp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.revive_onwarp.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "show_hp_sp_drain",
                            sourceFile: "battle/player.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.show_hp_sp_drain.title", bundle: .module),
                            description: String(localized: "field.battle_conf.show_hp_sp_drain.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "show_hp_sp_gain",
                            sourceFile: "battle/player.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.show_hp_sp_gain.title", bundle: .module),
                            description: String(localized: "field.battle_conf.show_hp_sp_gain.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "player.fourth_job",
                    title: String(localized: "section.player.fourth_job.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "ap_rate",
                            sourceFile: "battle/player.conf",
                            modeScope: .renewalOnly,
                            kind: .int(range: positiveInt32Range, unit: .multiplier(base: 100), quickValues: [100, 150, 200, 500]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.ap_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.ap_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_ap",
                            sourceFile: "battle/player.conf",
                            modeScope: .renewalOnly,
                            kind: .int(range: hpSpCapRange, unit: .none, quickValues: [1000, 2000, 5000]),
                            confDefault: .int(1000),
                            title: String(localized: "field.battle_conf.max_ap.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_ap.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "restart_ap_rate",
                            sourceFile: "battle/player.conf",
                            modeScope: .renewalOnly,
                            kind: .int(range: percentRange, unit: .percentage(base: 1), quickValues: [0, 50, 100]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.restart_ap_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.restart_ap_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "loose_ap_on_death",
                            sourceFile: "battle/player.conf",
                            modeScope: .renewalOnly,
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.loose_ap_on_death.title", bundle: .module),
                            description: String(localized: "field.battle_conf.loose_ap_on_death.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_trait_parameter",
                            sourceFile: "battle/player.conf",
                            modeScope: .renewalOnly,
                            kind: .int(range: statCapRange, unit: .none, quickValues: [100, 110, 150, 200]),
                            confDefault: .int(110),
                            title: String(localized: "field.battle_conf.max_trait_parameter.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_trait_parameter.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}
