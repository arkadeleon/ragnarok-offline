//
//  ExperienceCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

extension ConfigurationField {
    static let deathPenaltyTypeID = ID(target: .battleConf, key: "death_penalty_type")
    static let multiLevelUpID = ID(target: .battleConf, key: "multi_level_up")
}

extension ConfigurationCategory {
    static let experience: ConfigurationCategory = {
        let rateQuickValues = [100, 200, 500, 1000, 5000]
        let expRange = 0...Int(Int32.max)
        let deathPenaltyEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.deathPenaltyTypeID,
            predicate: .notEquals(.int(0))
        )
        let multiLevelUpEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.multiLevelUpID,
            predicate: .equals(.bool(true))
        )

        return ConfigurationCategory(
            id: "experience",
            title: String(localized: "category.experience.title", bundle: .module),
            systemImage: "sparkles",
            sections: [
                Section(
                    id: "experience.rates",
                    title: String(localized: "section.experience.rates.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "base_exp_rate",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: expRange, unit: .multiplier(base: 100), quickValues: rateQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.base_exp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.base_exp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "job_exp_rate",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: expRange, unit: .multiplier(base: 100), quickValues: rateQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.job_exp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.job_exp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "quest_exp_rate",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: expRange, unit: .multiplier(base: 100), quickValues: rateQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.quest_exp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.quest_exp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mvp_exp_rate",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: expRange, unit: .multiplier(base: 100), quickValues: rateQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.mvp_exp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mvp_exp_rate.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "experience.leveling",
                    title: String(localized: "section.experience.leveling.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "multi_level_up",
                            sourceFile: "battle/exp.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.multi_level_up.title", bundle: .module),
                            description: String(localized: "field.battle_conf.multi_level_up.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "multi_level_up_base",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: 0...275, unit: .none, quickValues: [0, 99, 175, 250, 275]),
                            confDefault: .int(0),
                            dependencies: [multiLevelUpEnabled],
                            title: String(localized: "field.battle_conf.multi_level_up_base.title", bundle: .module),
                            description: String(localized: "field.battle_conf.multi_level_up_base.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "multi_level_up_job",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: 0...275, unit: .none, quickValues: [0, 50, 60, 70]),
                            confDefault: .int(0),
                            dependencies: [multiLevelUpEnabled],
                            title: String(localized: "field.battle_conf.multi_level_up_job.title", bundle: .module),
                            description: String(localized: "field.battle_conf.multi_level_up_job.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "max_exp_gain_rate",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: expRange, unit: .percentage(base: 10), quickValues: [0, 500, 1000, 2000]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.max_exp_gain_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.max_exp_gain_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "heal_exp",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: expRange, unit: .none, quickValues: [0, 5, 10, 50, 100]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.heal_exp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.heal_exp.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "shop_exp",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: expRange, unit: .percentage(base: 100), quickValues: [0, 500, 1000, 10_000]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.shop_exp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.shop_exp.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "experience.death_penalty",
                    title: String(localized: "section.experience.death_penalty.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "death_penalty_type",
                            sourceFile: "battle/exp.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.death_penalty_type.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.death_penalty_type.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.death_penalty_type.option.2", bundle: .module)),
                            ]),
                            confDefault: .int(1),
                            title: String(localized: "field.battle_conf.death_penalty_type.title", bundle: .module),
                            description: String(localized: "field.battle_conf.death_penalty_type.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "death_penalty_base",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: 0...10_000, unit: .percentage(base: 100), quickValues: [0, 100, 500, 1000]),
                            confDefault: .int(100),
                            dependencies: [deathPenaltyEnabled],
                            title: String(localized: "field.battle_conf.death_penalty_base.title", bundle: .module),
                            description: String(localized: "field.battle_conf.death_penalty_base.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "death_penalty_job",
                            sourceFile: "battle/exp.conf",
                            kind: .int(range: 0...10_000, unit: .percentage(base: 100), quickValues: [0, 100, 500, 1000]),
                            confDefault: .int(100),
                            dependencies: [deathPenaltyEnabled],
                            title: String(localized: "field.battle_conf.death_penalty_job.title", bundle: .module),
                            description: String(localized: "field.battle_conf.death_penalty_job.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "death_penalty_maxlv",
                            sourceFile: "battle/exp.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.death_penalty_maxlv.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.death_penalty_maxlv.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.death_penalty_maxlv.option.2", bundle: .module)),
                                .init(value: 3, title: String(localized: "field.battle_conf.death_penalty_maxlv.option.3", bundle: .module)),
                            ]),
                            confDefault: .int(0),
                            dependencies: [deathPenaltyEnabled],
                            title: String(localized: "field.battle_conf.death_penalty_maxlv.title", bundle: .module),
                            description: String(localized: "field.battle_conf.death_penalty_maxlv.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "experience.notifications",
                    title: String(localized: "section.experience.notifications.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "disp_experience",
                            sourceFile: "battle/exp.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.disp_experience.title", bundle: .module),
                            description: String(localized: "field.battle_conf.disp_experience.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "disp_zeny",
                            sourceFile: "battle/exp.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.disp_zeny.title", bundle: .module),
                            description: String(localized: "field.battle_conf.disp_zeny.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}
