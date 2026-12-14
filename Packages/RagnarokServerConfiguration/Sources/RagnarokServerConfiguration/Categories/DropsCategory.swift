//
//  DropsCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

extension ConfigurationCategory {
    static let drops: ConfigurationCategory = {
        let dropRange = 0...1_000_000
        let dropQuickValues = [100, 200, 500, 1000, 5000]

        return ConfigurationCategory(
            id: "drops",
            title: String(localized: "category.drops.title", bundle: .module),
            systemImage: "shippingbox",
            sections: [
                Section(
                    id: "drops.rates",
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_common",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_common.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_common.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_heal",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_heal.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_heal.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_use",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_use.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_use.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_equip",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_equip.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_equip.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_card",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_card.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_card.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_mvp",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_mvp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_mvp.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}
