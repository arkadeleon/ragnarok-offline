//
//  CommandsCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/11.
//

extension ConfigurationCategory {
    static let commands = ConfigurationCategory(
        id: "commands",
        title: String(localized: "category.commands.title", bundle: .module),
        systemImage: "terminal",
        sections: [
            Section(
                id: "commands.qol",
                title: String(localized: "section.commands.qol.title", bundle: .module),
                fields: [
                    commandField(
                        key: "mapmove",
                        appDefault: true,
                        title: String(localized: "field.groups_commands.mapmove.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mapmove.description", bundle: .module)
                    ),
                    commandField(
                        key: "go",
                        title: String(localized: "field.groups_commands.go.title", bundle: .module),
                        description: String(localized: "field.groups_commands.go.description", bundle: .module)
                    ),
                    commandField(
                        key: "storage",
                        title: String(localized: "field.groups_commands.storage.title", bundle: .module),
                        description: String(localized: "field.groups_commands.storage.description", bundle: .module)
                    ),
                    commandField(
                        key: "autoloot",
                        title: String(localized: "field.groups_commands.autoloot.title", bundle: .module),
                        description: String(localized: "field.groups_commands.autoloot.description", bundle: .module)
                    ),
                    commandField(
                        key: "alootid",
                        title: String(localized: "field.groups_commands.alootid.title", bundle: .module),
                        description: String(localized: "field.groups_commands.alootid.description", bundle: .module)
                    ),
                    commandField(
                        key: "mobinfo",
                        title: String(localized: "field.groups_commands.mobinfo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mobinfo.description", bundle: .module)
                    ),
                    commandField(
                        key: "iteminfo",
                        title: String(localized: "field.groups_commands.iteminfo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.iteminfo.description", bundle: .module)
                    ),
                    commandField(
                        key: "whodrops",
                        title: String(localized: "field.groups_commands.whodrops.title", bundle: .module),
                        description: String(localized: "field.groups_commands.whodrops.description", bundle: .module)
                    ),
                    commandField(
                        key: "rates",
                        title: String(localized: "field.groups_commands.rates.title", bundle: .module),
                        description: String(localized: "field.groups_commands.rates.description", bundle: .module)
                    ),
                    commandField(
                        key: "showexp",
                        title: String(localized: "field.groups_commands.showexp.title", bundle: .module),
                        description: String(localized: "field.groups_commands.showexp.description", bundle: .module)
                    ),
                    commandField(
                        key: "refresh",
                        title: String(localized: "field.groups_commands.refresh.title", bundle: .module),
                        description: String(localized: "field.groups_commands.refresh.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.gm",
                title: String(localized: "section.commands.gm.title", bundle: .module),
                fields: [
                    commandField(
                        key: "heal",
                        title: String(localized: "field.groups_commands.heal.title", bundle: .module),
                        description: String(localized: "field.groups_commands.heal.description", bundle: .module)
                    ),
                    commandField(
                        key: "alive",
                        title: String(localized: "field.groups_commands.alive.title", bundle: .module),
                        description: String(localized: "field.groups_commands.alive.description", bundle: .module)
                    ),
                    commandField(
                        key: "jobchange",
                        title: String(localized: "field.groups_commands.jobchange.title", bundle: .module),
                        description: String(localized: "field.groups_commands.jobchange.description", bundle: .module)
                    ),
                    commandField(
                        key: "baselevelup",
                        title: String(localized: "field.groups_commands.baselevelup.title", bundle: .module),
                        description: String(localized: "field.groups_commands.baselevelup.description", bundle: .module)
                    ),
                    commandField(
                        key: "joblevelup",
                        title: String(localized: "field.groups_commands.joblevelup.title", bundle: .module),
                        description: String(localized: "field.groups_commands.joblevelup.description", bundle: .module)
                    ),
                    commandField(
                        key: "allskill",
                        title: String(localized: "field.groups_commands.allskill.title", bundle: .module),
                        description: String(localized: "field.groups_commands.allskill.description", bundle: .module)
                    ),
                    commandField(
                        key: "item",
                        title: String(localized: "field.groups_commands.item.title", bundle: .module),
                        description: String(localized: "field.groups_commands.item.description", bundle: .module)
                    ),
                    commandField(
                        key: "zeny",
                        title: String(localized: "field.groups_commands.zeny.title", bundle: .module),
                        description: String(localized: "field.groups_commands.zeny.description", bundle: .module)
                    ),
                    commandField(
                        key: "monster",
                        title: String(localized: "field.groups_commands.monster.title", bundle: .module),
                        description: String(localized: "field.groups_commands.monster.description", bundle: .module)
                    ),
                    commandField(
                        key: "str",
                        title: String(localized: "field.groups_commands.str.title", bundle: .module),
                        description: String(localized: "field.groups_commands.str.description", bundle: .module)
                    ),
                    commandField(
                        key: "agi",
                        title: String(localized: "field.groups_commands.agi.title", bundle: .module),
                        description: String(localized: "field.groups_commands.agi.description", bundle: .module)
                    ),
                    commandField(
                        key: "vit",
                        title: String(localized: "field.groups_commands.vit.title", bundle: .module),
                        description: String(localized: "field.groups_commands.vit.description", bundle: .module)
                    ),
                    commandField(
                        key: "int",
                        title: String(localized: "field.groups_commands.int.title", bundle: .module),
                        description: String(localized: "field.groups_commands.int.description", bundle: .module)
                    ),
                    commandField(
                        key: "dex",
                        title: String(localized: "field.groups_commands.dex.title", bundle: .module),
                        description: String(localized: "field.groups_commands.dex.description", bundle: .module)
                    ),
                    commandField(
                        key: "luk",
                        title: String(localized: "field.groups_commands.luk.title", bundle: .module),
                        description: String(localized: "field.groups_commands.luk.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.permissions",
                title: String(localized: "section.commands.permissions.title", bundle: .module),
                fields: [
                    permissionField(
                        key: "any_warp",
                        title: String(localized: "field.groups_permissions.any_warp.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.any_warp.description", bundle: .module)
                    ),
                    permissionField(
                        key: "skill_unconditional",
                        title: String(localized: "field.groups_permissions.skill_unconditional.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.skill_unconditional.description", bundle: .module)
                    ),
                    permissionField(
                        key: "all_commands",
                        title: String(localized: "field.groups_permissions.all_commands.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.all_commands.description", bundle: .module)
                    ),
                ]
            ),
        ]
    )

    private static func commandField(
        key: String,
        appDefault: Bool? = nil,
        title: String,
        description: String
    ) -> ConfigurationField {
        ConfigurationField(
            target: .groupsCommands,
            key: key,
            sourceFile: "groups.yml",
            kind: .bool(format: .trueFalse),
            confDefault: .bool(false),
            appDefault: appDefault.map { .bool($0) },
            title: title,
            description: description
        )
    }

    private static func permissionField(
        key: String,
        appDefault: Bool? = nil,
        title: String,
        description: String
    ) -> ConfigurationField {
        ConfigurationField(
            target: .groupsPermissions,
            key: key,
            sourceFile: "groups.yml",
            kind: .bool(format: .trueFalse),
            confDefault: .bool(false),
            appDefault: appDefault.map { .bool($0) },
            title: title,
            description: description
        )
    }
}
