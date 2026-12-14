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

        init(target: ConfigurationTarget, key: String) {
            self.rawValue = "\(target.rawValue).\(key)"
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

        func editableText(from rawValue: Int, locale: Locale = .current) -> String {
            guard allowsDecimalInput else {
                return String(rawValue)
            }
            return displayValue(from: rawValue).formatted(
                .number
                    .grouping(.never)
                    .precision(.fractionLength(0...3))
                    .locale(locale)
            )
        }

        func formattedValue(from rawValue: Int, locale: Locale = .current) -> String {
            let numberText: String
            if allowsDecimalInput {
                numberText = displayValue(from: rawValue).formatted(
                    .number
                        .precision(.fractionLength(0...3))
                        .locale(locale)
                )
            } else {
                numberText = rawValue.formatted(.number.locale(locale))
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

        func parseRawValue(from text: String, locale: Locale = .current) -> Int? {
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
            if let decimalSeparator = locale.decimalSeparator,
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
        case intRange(minKey: String, maxKey: String, minRange: ClosedRange<Int>, maxRange: ClosedRange<Int>, unit: Unit = .none)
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
    let target: ConfigurationTarget
    let key: String
    let sourceFile: String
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
        target: ConfigurationTarget,
        key: String,
        sourceFile: String,
        modeScope: ModeScope = .all,
        kind: Kind,
        confDefault: ConfigurationValue,
        appDefault: ConfigurationValue? = nil,
        dependencies: [Dependency] = [],
        title: String,
        description: String
    ) {
        self.id = ID(target: target, key: key)
        self.target = target
        self.key = key
        self.sourceFile = sourceFile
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
        case (.intRange(_, _, let minRange, let maxRange, _), .intRange(let range)):
            guard minRange.contains(range.lowerBound) else {
                return .outOfRange(minRange)
            }
            guard maxRange.contains(range.upperBound) else {
                return .outOfRange(maxRange)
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
        case .int, .intRange, .enumeration, .string:
            value.serialized()
        }
    }

    func serializedEntries(for value: ConfigurationValue) -> [(key: String, value: String)] {
        switch (kind, value, effectiveDefault) {
        case (.intRange(let minKey, let maxKey, _, _, _), .intRange(let range), .intRange(let defaultRange)):
            var entries: [(key: String, value: String)] = []
            if range.lowerBound != defaultRange.lowerBound {
                entries.append((key: minKey, value: String(range.lowerBound)))
            }
            if range.upperBound != defaultRange.upperBound {
                entries.append((key: maxKey, value: String(range.upperBound)))
            }
            return entries
        default:
            guard value != effectiveDefault else {
                return []
            }
            return [(key: key, value: serialize(value))]
        }
    }

    func formattedValue(_ value: ConfigurationValue) -> String {
        switch (kind, value) {
        case (.bool, .bool(let flag)):
            return String(localized: flag ? "control.bool.on" : "control.bool.off", bundle: .module)
        case (.int(_, let unit, _), .int(let intValue)):
            return unit.formattedValue(from: intValue)
        case (.intRange(_, _, _, _, let unit), .intRange(let range)):
            return "\(unit.formattedValue(from: range.lowerBound)) – \(unit.formattedValue(from: range.upperBound))"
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
            switch kind {
            case .int(_, let unit, _), .intRange(_, _, _, _, let unit):
                return String(
                    format: format,
                    locale: .current,
                    unit.formattedValue(from: range.lowerBound),
                    unit.formattedValue(from: range.upperBound)
                )
            default:
                return String(
                    format: format,
                    locale: .current,
                    String(range.lowerBound),
                    String(range.upperBound)
                )
            }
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
    static let all: [ConfigurationField] = ConfigurationCategory.all.flatMap(\.sections).flatMap(\.fields)

    static let byID: [ID : ConfigurationField] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    /// Keys managed exclusively by the App baseline that user overrides must never overwrite.
    static let protectedIDs: Set<ID> = [
        ID(target: .battleConf, key: "area_size"),
        ID(target: .battleConf, key: "max_walk_path"),
        ID(target: .charConf, key: "login_ip"),
        ID(target: .charConf, key: "stdout_with_ansisequence"),
        ID(target: .charConf, key: "char_name_option"),
        ID(target: .charConf, key: "pincode_enabled"),
        ID(target: .loginConf, key: "stdout_with_ansisequence"),
        ID(target: .loginConf, key: "new_account"),
        ID(target: .mapConf, key: "char_ip"),
        ID(target: .mapConf, key: "stdout_with_ansisequence"),
        ID(target: .webConf, key: "stdout_with_ansisequence"),
        ID(target: .interConf, key: "login_server_db"),
        ID(target: .interConf, key: "ipban_db_db"),
        ID(target: .interConf, key: "char_server_db"),
        ID(target: .interConf, key: "map_server_db"),
        ID(target: .interConf, key: "web_server_db"),
        ID(target: .interConf, key: "log_db_db"),
    ]

    static func field(for id: ID) -> ConfigurationField? {
        byID[id]
    }
}
