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

        var suffix: String? {
            switch self {
            case .none:
                nil
            case .multiplier:
                "×"
            case .percentage:
                "%"
            case .milliseconds, .seconds:
                "s"
            }
        }

        var allowsDecimalInput: Bool {
            switch self {
            case .none, .seconds:
                false
            case .multiplier(let base), .percentage(let base):
                base > 1
            case .milliseconds:
                true
            }
        }

        func editableText(from rawValue: Int) -> String {
            guard allowsDecimalInput else {
                return String(rawValue)
            }
            return displayValue(from: rawValue).formatted(
                .number
                    .grouping(.never)
                    .precision(.fractionLength(0...3))
                    .locale(Locale(identifier: "en_US_POSIX"))
            )
        }

        func formattedValue(from rawValue: Int) -> String {
            let numberText: String
            if allowsDecimalInput {
                numberText = displayValue(from: rawValue).formatted(
                    .number.precision(.fractionLength(0...3))
                )
            } else {
                numberText = rawValue.formatted()
            }

            switch self {
            case .none:
                return numberText
            case .multiplier:
                return "\(numberText)×"
            case .percentage:
                return "\(numberText)%"
            case .milliseconds, .seconds:
                return "\(numberText) s"
            }
        }

        func parseRawValue(from text: String) -> Int? {
            var cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleaned.isEmpty else {
                return nil
            }

            switch self {
            case .none:
                break
            case .multiplier:
                if cleaned.hasSuffix("×") || cleaned.hasSuffix("x") || cleaned.hasSuffix("X") {
                    cleaned.removeLast()
                }
            case .percentage:
                if cleaned.hasSuffix("%") {
                    cleaned.removeLast()
                }
            case .milliseconds, .seconds:
                if cleaned.hasSuffix("s") || cleaned.hasSuffix("S") {
                    cleaned.removeLast()
                }
            }

            cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleaned.isEmpty else {
                return nil
            }

            if !allowsDecimalInput {
                return Int(cleaned)
            }

            let normalized: String
            if let decimalSeparator = Locale.current.decimalSeparator,
               decimalSeparator != ".",
               cleaned.contains(decimalSeparator),
               !cleaned.contains(".") {
                normalized = cleaned.replacingOccurrences(of: decimalSeparator, with: ".")
            } else {
                normalized = cleaned
            }

            guard let display = Double(normalized), display.isFinite else {
                return nil
            }

            let scaled: Double = switch self {
            case .none, .seconds:
                display
            case .multiplier(let base), .percentage(let base):
                display * Double(base)
            case .milliseconds:
                display * 1000.0
            }

            guard scaled.isFinite else {
                return nil
            }
            return Int(exactly: scaled.rounded())
        }
    }

    struct EnumOption: Hashable, Identifiable, Sendable {
        let value: Int
        let title: String

        var id: Int {
            value
        }
    }

    struct BitmaskOption: Hashable, Identifiable, Sendable {
        let bit: Int
        let title: String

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
    let title: String
    let description: String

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
        title: String,
        description: String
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
        self.title = title
        self.description = description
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

    func formattedValue(_ value: ConfigurationValue) -> String {
        switch (kind, value) {
        case (.bool, .bool(let flag)):
            return String(localized: flag ? "control.bool.on" : "control.bool.off", bundle: .module)

        case (.int(_, let unit, _), .int(let intValue)):
            return unit.formattedValue(from: intValue)

        case (.enumeration(let options), .int(let intValue)):
            if let option = options.first(where: { $0.value == intValue }) {
                return option.title
            }
            return String(intValue)

        case (.bitmask(let options, _), .int(let intValue)):
            let selectedCount = options.filter { (intValue & $0.bit) != 0 }.count
            if selectedCount == 0 {
                return String(localized: "control.bitmask.none", bundle: .module)
            }
            let format = String(localized: "control.bitmask.selected_count", bundle: .module)
            return String(format: format, locale: .current, Int64(selectedCount))

        case (.string, .string(let stringValue)):
            return stringValue

        default:
            return serialize(value)
        }
    }

    func validationMessage(for error: ValidationError) -> String {
        switch error {
        case .typeMismatch:
            return String(localized: "validation.type_mismatch", bundle: .module)
        case .outOfRange(let range):
            let format = String(localized: "validation.out_of_range", bundle: .module)
            if case .int(_, let unit, _) = kind {
                return String(
                    format: format,
                    locale: .current,
                    unit.formattedValue(from: range.lowerBound),
                    unit.formattedValue(from: range.upperBound)
                )
            }
            return String(
                format: format,
                locale: .current,
                String(range.lowerBound),
                String(range.upperBound)
            )
        case .invalidEnumValue:
            return String(localized: "validation.invalid_enum", bundle: .module)
        case .negativeBitmask:
            return String(localized: "validation.negative_bitmask", bundle: .module)
        case .stringTooLong(let maxLength):
            let format = String(localized: "validation.string_too_long", bundle: .module)
            return String(format: format, locale: .current, Int64(maxLength))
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
