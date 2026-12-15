//
//  ConfigurationValue.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

enum ConfigurationValue: Codable, Hashable, Sendable {
    enum BoolFormat: String, Codable, Hashable, Sendable {
        case yesNo
        case onOff
        case zeroOne
        case trueFalse
    }

    case bool(Bool)
    case int(Int)
    case intRange(ClosedRange<Int>)
    case string(String)

    var boolValue: Bool? {
        if case .bool(let value) = self {
            return value
        }
        return nil
    }

    var intValue: Int? {
        if case .int(let value) = self {
            return value
        }
        return nil
    }

    var intRangeValue: ClosedRange<Int>? {
        if case .intRange(let value) = self {
            return value
        }
        return nil
    }

    var stringValue: String? {
        if case .string(let value) = self {
            return value
        }
        return nil
    }

    func serialized(
        boolFormat: BoolFormat = .yesNo,
        hexEncoded: Bool = false
    ) -> String {
        switch self {
        case .bool(let value):
            switch boolFormat {
            case .yesNo:
                value ? "yes" : "no"
            case .onOff:
                value ? "on" : "off"
            case .zeroOne:
                value ? "1" : "0"
            case .trueFalse:
                value ? "true" : "false"
            }
        case .int(let value):
            if hexEncoded {
                "0x" + String(value, radix: 16, uppercase: true)
            } else {
                String(value)
            }
        case .intRange(let range):
            "\(range.lowerBound)...\(range.upperBound)"
        case .string(let value):
            value
        }
    }
}
