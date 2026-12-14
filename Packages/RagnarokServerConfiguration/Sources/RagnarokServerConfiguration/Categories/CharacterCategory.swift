//
//  CharacterCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

extension ConfigurationField {
    static let charMoveEnabledID = ID(target: .charConf, key: "char_move_enabled")
}

extension ConfigurationCategory {
    static let character: ConfigurationCategory = {
        let nonNegativeInt32Range = 0...Int(Int32.max)
        let charMoveEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.charMoveEnabledID,
            predicate: .equals(.bool(true))
        )

        return ConfigurationCategory(
            id: "character",
            title: String(localized: "category.character.title", bundle: .module),
            systemImage: "person.crop.circle",
            sections: [
                Section(
                    id: "character.creation",
                    title: String(localized: "section.character.creation.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .charConf,
                            key: "char_new",
                            sourceFile: "char_athena.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.char_conf.char_new.title", bundle: .module),
                            description: String(localized: "field.char_conf.char_new.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .charConf,
                            key: "start_zeny",
                            sourceFile: "char_athena.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .none, quickValues: [0, 10_000, 100_000, 1_000_000]),
                            confDefault: .int(0),
                            title: String(localized: "field.char_conf.start_zeny.title", bundle: .module),
                            description: String(localized: "field.char_conf.start_zeny.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .charConf,
                            key: "guild_exp_rate",
                            sourceFile: "char_athena.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [100, 200, 500, 1000]),
                            confDefault: .int(100),
                            title: String(localized: "field.char_conf.guild_exp_rate.title", bundle: .module),
                            description: String(localized: "field.char_conf.guild_exp_rate.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "character.deletion",
                    title: String(localized: "section.character.deletion.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .charConf,
                            key: "char_del_delay",
                            sourceFile: "char_athena.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .seconds, quickValues: [0, 3600, 86_400]),
                            confDefault: .int(86_400),
                            appDefault: .int(0),
                            title: String(localized: "field.char_conf.char_del_delay.title", bundle: .module),
                            description: String(localized: "field.char_conf.char_del_delay.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .charConf,
                            key: "char_del_level",
                            sourceFile: "char_athena.conf",
                            kind: .int(range: -275...275, unit: .none, quickValues: [0, 10, 50, 80]),
                            confDefault: .int(0),
                            title: String(localized: "field.char_conf.char_del_level.title", bundle: .module),
                            description: String(localized: "field.char_conf.char_del_level.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .charConf,
                            key: "char_del_restriction",
                            sourceFile: "char_athena.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.char_conf.char_del_restriction.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.char_conf.char_del_restriction.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.char_conf.char_del_restriction.option.2", bundle: .module)),
                                .init(value: 3, title: String(localized: "field.char_conf.char_del_restriction.option.3", bundle: .module)),
                            ]),
                            confDefault: .int(3),
                            title: String(localized: "field.char_conf.char_del_restriction.title", bundle: .module),
                            description: String(localized: "field.char_conf.char_del_restriction.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "character.slot_movement",
                    title: String(localized: "section.character.slot_movement.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .charConf,
                            key: "char_move_enabled",
                            sourceFile: "char_athena.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.char_conf.char_move_enabled.title", bundle: .module),
                            description: String(localized: "field.char_conf.char_move_enabled.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .charConf,
                            key: "char_moves_unlimited",
                            sourceFile: "char_athena.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            dependencies: [charMoveEnabled],
                            title: String(localized: "field.char_conf.char_moves_unlimited.title", bundle: .module),
                            description: String(localized: "field.char_conf.char_moves_unlimited.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}
