//
//  ConfigurationCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

struct ConfigurationCategory: Identifiable, Hashable, Sendable {
    struct Section: Identifiable, Hashable, Sendable {
        let id: String
        let title: String?
        let fields: [ConfigurationField]

        init(
            id: String,
            title: String? = nil,
            fields: [ConfigurationField]
        ) {
            self.id = id
            self.title = title
            self.fields = fields
        }

        func filtered(for mode: ServerConfigurationMode) -> ConfigurationCategory.Section? {
            let applicableFields = fields.filter { $0.modeScope.applies(to: mode) }
            guard !applicableFields.isEmpty else {
                return nil
            }
            return ConfigurationCategory.Section(id: id, title: title, fields: applicableFields)
        }
    }

    let id: String
    let title: String
    let systemImage: String
    let sections: [ConfigurationCategory.Section]

    func sections(for mode: ServerConfigurationMode) -> [ConfigurationCategory.Section] {
        sections.compactMap { $0.filtered(for: mode) }
    }

    func fields(for mode: ServerConfigurationMode) -> [ConfigurationField] {
        sections.flatMap(\.fields).filter { $0.modeScope.applies(to: mode) }
    }
}

extension ConfigurationCategory {
    static let all: [ConfigurationCategory] = [
        .experience,
        .drops,
        .player,
        .battle,
        .monster,
        .items,
        .pet,
        .homunculus,
        .party,
        .character,
        .commands,
    ]

    static func available(for mode: ServerConfigurationMode) -> [ConfigurationCategory] {
        all.filter { !$0.sections(for: mode).isEmpty }
    }
}
