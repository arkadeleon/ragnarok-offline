//
//  ExperienceFields.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

extension ConfigurationField {
    static let deathPenaltyTypeID = ID(targetFile: .battleConf, key: "death_penalty_type")

    static let experienceFields: [ConfigurationField] = {
        let rateQuickValues = [100, 200, 500, 1000, 5000]
        let expRange = 0...Int(Int32.max)
        let deathPenaltyEnabled = Dependency(
            fieldID: deathPenaltyTypeID,
            predicate: .notEquals(.int(0))
        )

        return [
            ConfigurationField(
                targetFile: .battleConf,
                key: "base_exp_rate",
                sourceFile: "battle/exp.conf",
                category: .experience,
                kind: .int(range: expRange, unit: .multiplier(base: 100), quickValues: rateQuickValues),
                confDefault: .int(100),
                titleKey: "field.battle_conf.base_exp_rate.title",
                descriptionKey: "field.battle_conf.base_exp_rate.description"
            ),
            ConfigurationField(
                targetFile: .battleConf,
                key: "job_exp_rate",
                sourceFile: "battle/exp.conf",
                category: .experience,
                kind: .int(range: expRange, unit: .multiplier(base: 100), quickValues: rateQuickValues),
                confDefault: .int(100),
                titleKey: "field.battle_conf.job_exp_rate.title",
                descriptionKey: "field.battle_conf.job_exp_rate.description"
            ),
            ConfigurationField(
                targetFile: .battleConf,
                key: "quest_exp_rate",
                sourceFile: "battle/exp.conf",
                category: .experience,
                kind: .int(range: expRange, unit: .multiplier(base: 100), quickValues: rateQuickValues),
                confDefault: .int(100),
                titleKey: "field.battle_conf.quest_exp_rate.title",
                descriptionKey: "field.battle_conf.quest_exp_rate.description"
            ),
            ConfigurationField(
                targetFile: .battleConf,
                key: "mvp_exp_rate",
                sourceFile: "battle/exp.conf",
                category: .experience,
                kind: .int(range: expRange, unit: .multiplier(base: 100), quickValues: rateQuickValues),
                confDefault: .int(100),
                titleKey: "field.battle_conf.mvp_exp_rate.title",
                descriptionKey: "field.battle_conf.mvp_exp_rate.description"
            ),
            ConfigurationField(
                targetFile: .battleConf,
                key: "death_penalty_type",
                sourceFile: "battle/exp.conf",
                category: .experience,
                kind: .enumeration(options: [
                    EnumOption(value: 0, titleKey: "field.battle_conf.death_penalty_type.option.0"),
                    EnumOption(value: 1, titleKey: "field.battle_conf.death_penalty_type.option.1"),
                    EnumOption(value: 2, titleKey: "field.battle_conf.death_penalty_type.option.2"),
                ]),
                confDefault: .int(1),
                titleKey: "field.battle_conf.death_penalty_type.title",
                descriptionKey: "field.battle_conf.death_penalty_type.description"
            ),
            ConfigurationField(
                targetFile: .battleConf,
                key: "death_penalty_base",
                sourceFile: "battle/exp.conf",
                category: .experience,
                kind: .int(range: 0...10_000, unit: .percentage(base: 100), quickValues: [0, 100, 500, 1000]),
                confDefault: .int(100),
                dependencies: [deathPenaltyEnabled],
                titleKey: "field.battle_conf.death_penalty_base.title",
                descriptionKey: "field.battle_conf.death_penalty_base.description"
            ),
            ConfigurationField(
                targetFile: .battleConf,
                key: "death_penalty_job",
                sourceFile: "battle/exp.conf",
                category: .experience,
                kind: .int(range: 0...10_000, unit: .percentage(base: 100), quickValues: [0, 100, 500, 1000]),
                confDefault: .int(100),
                dependencies: [deathPenaltyEnabled],
                titleKey: "field.battle_conf.death_penalty_job.title",
                descriptionKey: "field.battle_conf.death_penalty_job.description"
            ),
        ]
    }()
}
