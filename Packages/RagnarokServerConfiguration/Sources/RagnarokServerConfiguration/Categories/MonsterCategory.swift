//
//  MonsterCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

extension ConfigurationField {
    static let mvpTombEnabledID = ID(target: .battleConf, key: "mvp_tomb_enabled")
    static let mobsLevelUpID = ID(target: .battleConf, key: "mobs_level_up")
}

extension ConfigurationCategory {
    static let monster: ConfigurationCategory = {
        let nonNegativeInt32Range = 0...Int(Int32.max)
        let positiveInt32Range = 1...Int(Int32.max)
        let respawnTimeRange = 1000...Int(Int32.max)
        let mvpTombEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.mvpTombEnabledID,
            predicate: .equals(.bool(true))
        )
        let mobsLevelUpEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.mobsLevelUpID,
            predicate: .equals(.bool(true))
        )

        return ConfigurationCategory(
            id: "monster",
            title: String(localized: "category.monster.title", bundle: .module),
            systemImage: "pawprint",
            sections: [
                Section(
                    id: "monster.hp_spawning",
                    title: String(localized: "section.monster.hp_spawning.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "monster_hp_rate",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: positiveInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.monster_hp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.monster_hp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mvp_hp_rate",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: positiveInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.mvp_hp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mvp_hp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mob_count_rate",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 200, 300]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.mob_count_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mob_count_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mob_spawn_delay",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [25, 50, 100, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.mob_spawn_delay.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mob_spawn_delay.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "plant_spawn_delay",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [25, 50, 100, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.plant_spawn_delay.title", bundle: .module),
                            description: String(localized: "field.battle_conf.plant_spawn_delay.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "boss_spawn_delay",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [25, 50, 100, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.boss_spawn_delay.title", bundle: .module),
                            description: String(localized: "field.battle_conf.boss_spawn_delay.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mob_respawn_time",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: respawnTimeRange, unit: .milliseconds, quickValues: [1000, 3000, 5000, 10_000]),
                            confDefault: .int(1000),
                            title: String(localized: "field.battle_conf.mob_respawn_time.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mob_respawn_time.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "monster.skills_aggro",
                    title: String(localized: "section.monster.skills_aggro.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "mob_skill_rate",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [0, 50, 100, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.mob_skill_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mob_skill_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mob_skill_delay",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.mob_skill_delay.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mob_skill_delay.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "monster_active_enable",
                            sourceFile: "battle/monster.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.monster_active_enable.title", bundle: .module),
                            description: String(localized: "field.battle_conf.monster_active_enable.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "view_range_rate",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.view_range_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.view_range_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "chase_range_rate",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.chase_range_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.chase_range_rate.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "monster.display_mvp",
                    title: String(localized: "section.monster.display_mvp.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "show_mob_info",
                            sourceFile: "battle/monster.conf",
                            kind: .bitmask(
                                options: [
                                    .init(bit: 1, title: String(localized: "field.battle_conf.show_mob_info.bit.1", bundle: .module)),
                                    .init(bit: 2, title: String(localized: "field.battle_conf.show_mob_info.bit.2", bundle: .module)),
                                    .init(bit: 4, title: String(localized: "field.battle_conf.show_mob_info.bit.4", bundle: .module)),
                                ],
                                hexEncoded: false
                            ),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.show_mob_info.title", bundle: .module),
                            description: String(localized: "field.battle_conf.show_mob_info.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "monster_hp_bars_info",
                            sourceFile: "battle/monster.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.monster_hp_bars_info.title", bundle: .module),
                            description: String(localized: "field.battle_conf.monster_hp_bars_info.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mvp_tomb_enabled",
                            sourceFile: "battle/monster.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.mvp_tomb_enabled.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mvp_tomb_enabled.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mvp_tomb_delay",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .milliseconds, quickValues: [0, 3000, 9000, 15_000]),
                            confDefault: .int(9000),
                            dependencies: [mvpTombEnabled],
                            title: String(localized: "field.battle_conf.mvp_tomb_delay.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mvp_tomb_delay.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "monster.behavior_ai",
                    title: String(localized: "section.monster.behavior_ai.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "zeny_from_mobs",
                            sourceFile: "battle/monster.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.zeny_from_mobs.title", bundle: .module),
                            description: String(localized: "field.battle_conf.zeny_from_mobs.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mobs_level_up",
                            sourceFile: "battle/monster.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.mobs_level_up.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mobs_level_up.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mobs_level_up_exp_rate",
                            sourceFile: "battle/monster.conf",
                            kind: .int(range: positiveInt32Range, unit: .none, quickValues: [1, 5, 10, 25]),
                            confDefault: .int(1),
                            dependencies: [mobsLevelUpEnabled],
                            title: String(localized: "field.battle_conf.mobs_level_up_exp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mobs_level_up_exp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "monster_loot_type",
                            sourceFile: "battle/monster.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.monster_loot_type.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.monster_loot_type.option.1", bundle: .module)),
                            ]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.monster_loot_type.title", bundle: .module),
                            description: String(localized: "field.battle_conf.monster_loot_type.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "force_random_spawn",
                            sourceFile: "battle/monster.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.force_random_spawn.title", bundle: .module),
                            description: String(localized: "field.battle_conf.force_random_spawn.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "monster_ai",
                            sourceFile: "battle/monster.conf",
                            kind: .bitmask(
                                options: [
                                    .init(bit: 0x0001, title: String(localized: "field.battle_conf.monster_ai.bit.1", bundle: .module)),
                                    .init(bit: 0x0002, title: String(localized: "field.battle_conf.monster_ai.bit.2", bundle: .module)),
                                    .init(bit: 0x0004, title: String(localized: "field.battle_conf.monster_ai.bit.4", bundle: .module)),
                                    .init(bit: 0x0008, title: String(localized: "field.battle_conf.monster_ai.bit.8", bundle: .module)),
                                    .init(bit: 0x0010, title: String(localized: "field.battle_conf.monster_ai.bit.16", bundle: .module)),
                                    .init(bit: 0x0020, title: String(localized: "field.battle_conf.monster_ai.bit.32", bundle: .module)),
                                    .init(bit: 0x0040, title: String(localized: "field.battle_conf.monster_ai.bit.64", bundle: .module)),
                                    .init(bit: 0x0080, title: String(localized: "field.battle_conf.monster_ai.bit.128", bundle: .module)),
                                    .init(bit: 0x0100, title: String(localized: "field.battle_conf.monster_ai.bit.256", bundle: .module)),
                                    .init(bit: 0x0200, title: String(localized: "field.battle_conf.monster_ai.bit.512", bundle: .module)),
                                    .init(bit: 0x0400, title: String(localized: "field.battle_conf.monster_ai.bit.1024", bundle: .module)),
                                    .init(bit: 0x0800, title: String(localized: "field.battle_conf.monster_ai.bit.2048", bundle: .module)),
                                    .init(bit: 0x1000, title: String(localized: "field.battle_conf.monster_ai.bit.4096", bundle: .module)),
                                    .init(bit: 0x2000, title: String(localized: "field.battle_conf.monster_ai.bit.8192", bundle: .module)),
                                ],
                                hexEncoded: true
                            ),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.monster_ai.title", bundle: .module),
                            description: String(localized: "field.battle_conf.monster_ai.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}
