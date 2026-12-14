//
//  ExperienceCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

extension ConfigurationField {
    static let deathPenaltyTypeID = ID(target: .battleConf, key: "death_penalty_type")
}

extension ConfigurationCategory {
    static let experience: ConfigurationCategory = {
        let rateQuickValues = [100, 200, 500, 1000, 5000]
        let expRange = 0...Int(Int32.max)
        let deathPenaltyEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.deathPenaltyTypeID,
            predicate: .notEquals(.int(0))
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
                    ]
                ),
            ]
        )
    }()
}
