//
//  ConfigurationField.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

import Foundation

struct ConfigurationField: Identifiable, Hashable, Sendable {
    struct ID: RawRepresentable, Codable, Hashable, Comparable, Sendable, CustomStringConvertible {
        let rawValue: String

        var description: String {
            rawValue
        }

        init(rawValue: String) {
            self.rawValue = rawValue
        }

        init(targetFile: ConfigurationTargetFile, key: String) {
            self.rawValue = "\(targetFile.rawValue).\(key)"
        }

        static func < (lhs: ID, rhs: ID) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    enum ModeScope: Hashable, Sendable {
        case all
        case renewalOnly
        case prerenewalOnly

        func applies(to mode: ServerConfigurationMode) -> Bool {
            switch (self, mode) {
            case (.all, _):
                true
            case (.renewalOnly, .renewal):
                true
            case (.prerenewalOnly, .prerenewal):
                true
            default:
                false
            }
        }
    }

    enum Unit: Hashable, Sendable {
        case none
        case multiplier(base: Int)
        case percentage(base: Int)
        case milliseconds
        case seconds

        func displayValue(from rawValue: Int) -> Double {
            switch self {
            case .none, .seconds:
                Double(rawValue)
            case .multiplier(let base), .percentage(let base):
                Double(rawValue) / Double(base)
            case .milliseconds:
                Double(rawValue) / 1000.0
            }
        }

        func rawValue(from displayValue: Double) -> Int {
            switch self {
            case .none, .seconds:
                Int(displayValue.rounded())
            case .multiplier(let base), .percentage(let base):
                Int((displayValue * Double(base)).rounded())
            case .milliseconds:
                Int((displayValue * 1000.0).rounded())
            }
        }
    }

    struct EnumOption: Hashable, Identifiable, Sendable {
        let value: Int
        let titleKey: String

        var id: Int {
            value
        }
    }

    struct BitmaskOption: Hashable, Identifiable, Sendable {
        let bit: Int
        let titleKey: String

        var id: Int {
            bit
        }
    }

    enum Kind: Hashable, Sendable {
        case bool(format: ConfigurationValue.BoolFormat)
        case int(range: ClosedRange<Int>, unit: Unit = .none, quickValues: [Int] = [])
        case enumeration(options: [EnumOption])
        case bitmask(options: [BitmaskOption], hexEncoded: Bool = false)
        case string(maxLength: Int? = nil)
    }

    struct Dependency: Hashable, Sendable {
        enum Predicate: Hashable, Sendable {
            case equals(ConfigurationValue)
            case notEquals(ConfigurationValue)
        }

        let fieldID: ID
        let predicate: Predicate

        func isSatisfied(using resolve: (ID) -> ConfigurationValue?) -> Bool {
            guard let value = resolve(fieldID) else {
                return false
            }
            switch predicate {
            case .equals(let expected):
                return value == expected
            case .notEquals(let excluded):
                return value != excluded
            }
        }
    }

    enum ValidationError: Error, Equatable, Sendable {
        case typeMismatch
        case outOfRange(ClosedRange<Int>)
        case invalidEnumValue(Int)
        case negativeBitmask(Int)
        case stringTooLong(maxLength: Int)
    }

    let id: ID
    let targetFile: ConfigurationTargetFile
    let key: String
    let sourceFile: String
    let category: ConfigurationCategory
    let modeScope: ModeScope
    let kind: Kind
    let confDefault: ConfigurationValue
    let appDefault: ConfigurationValue?
    let dependencies: [Dependency]
    let titleKey: String
    let descriptionKey: String

    var effectiveDefault: ConfigurationValue {
        appDefault ?? confDefault
    }

    init(
        targetFile: ConfigurationTargetFile,
        key: String,
        sourceFile: String,
        category: ConfigurationCategory,
        modeScope: ModeScope = .all,
        kind: Kind,
        confDefault: ConfigurationValue,
        appDefault: ConfigurationValue? = nil,
        dependencies: [Dependency] = [],
        titleKey: String,
        descriptionKey: String
    ) {
        self.id = ID(targetFile: targetFile, key: key)
        self.targetFile = targetFile
        self.key = key
        self.sourceFile = sourceFile
        self.category = category
        self.modeScope = modeScope
        self.kind = kind
        self.confDefault = confDefault
        self.appDefault = appDefault
        self.dependencies = dependencies
        self.titleKey = titleKey
        self.descriptionKey = descriptionKey
    }

    func validate(_ value: ConfigurationValue) -> ValidationError? {
        switch (kind, value) {
        case (.bool, .bool):
            return nil

        case (.int(let range, _, _), .int(let intValue)):
            guard range.contains(intValue) else {
                return .outOfRange(range)
            }
            return nil

        case (.enumeration(let options), .int(let intValue)):
            guard options.contains(where: { $0.value == intValue }) else {
                return .invalidEnumValue(intValue)
            }
            return nil

        case (.bitmask, .int(let intValue)):
            guard intValue >= 0 else {
                return .negativeBitmask(intValue)
            }
            return nil

        case (.string(let maxLength), .string(let stringValue)):
            if let maxLength, stringValue.count > maxLength {
                return .stringTooLong(maxLength: maxLength)
            }
            return nil

        default:
            return .typeMismatch
        }
    }

    func serialize(_ value: ConfigurationValue) -> String {
        switch kind {
        case .bool(let format):
            value.serialized(boolFormat: format)
        case .bitmask(_, let hexEncoded):
            value.serialized(hexEncoded: hexEncoded)
        case .int, .enumeration, .string:
            value.serialized()
        }
    }
}

extension ConfigurationField {
    static let all: [ConfigurationField] = experienceFields + dropsFields

    static let byID: [ID : ConfigurationField] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    /// Keys managed exclusively by the App baseline that user overrides must never overwrite.
    static let protectedIDs: Set<ID> = [
        ID(targetFile: .battleConf, key: "area_size"),
        ID(targetFile: .battleConf, key: "max_walk_path"),
        ID(targetFile: .charConf, key: "login_ip"),
        ID(targetFile: .charConf, key: "stdout_with_ansisequence"),
        ID(targetFile: .charConf, key: "char_name_option"),
        ID(targetFile: .charConf, key: "pincode_enabled"),
        ID(targetFile: .loginConf, key: "stdout_with_ansisequence"),
        ID(targetFile: .loginConf, key: "new_account"),
        ID(targetFile: .mapConf, key: "char_ip"),
        ID(targetFile: .mapConf, key: "stdout_with_ansisequence"),
        ID(targetFile: .webConf, key: "stdout_with_ansisequence"),
        ID(targetFile: .interConf, key: "login_server_db"),
        ID(targetFile: .interConf, key: "ipban_db_db"),
        ID(targetFile: .interConf, key: "char_server_db"),
        ID(targetFile: .interConf, key: "map_server_db"),
        ID(targetFile: .interConf, key: "web_server_db"),
        ID(targetFile: .interConf, key: "log_db_db"),
    ]

    static func field(for id: ID) -> ConfigurationField? {
        byID[id]
    }

    static func fields(
        in category: ConfigurationCategory,
        for mode: ServerConfigurationMode
    ) -> [ConfigurationField] {
        all.filter { $0.category == category && $0.modeScope.applies(to: mode) }
    }

    static func availableCategories(for mode: ServerConfigurationMode) -> [ConfigurationCategory] {
        ConfigurationCategory.allCases.filter { category in
            all.contains { $0.category == category && $0.modeScope.applies(to: mode) }
        }
    }
}
