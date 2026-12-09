//
//  ConfigurationFieldRow.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

import SwiftUI

struct ConfigurationFieldRow: View {
    var field: ConfigurationField
    var value: ConfigurationValue
    var isModified: Bool
    var isDependencySatisfied: Bool
    var isEditable: Bool
    var onChange: (ConfigurationValue) -> Void
    var onReset: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            headerView

            controlView

            footerView
        }
        .padding(.vertical, 2)
        .opacity(isDependencySatisfied ? 1.0 : 0.6)
    }

    @ViewBuilder
    private var headerView: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(field.title)
                .font(.body)

            if isModified {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 7, height: 7)
            }

            Spacer()

            if isModified {
                Button(action: onReset) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.caption)
                }
                .buttonStyle(.borderless)
                .help(String(localized: "control.reset_field", bundle: .module))
                .accessibilityLabel(String(localized: "control.reset_field", bundle: .module))
            }
        }
    }

    @ViewBuilder
    private var controlView: some View {
        switch (field.kind, value) {
        case (.bool, .bool(let flag)):
            Toggle(
                field.title,
                isOn: Binding(
                    get: {
                        flag
                    },
                    set: { newValue in
                        if newValue != flag {
                            onChange(.bool(newValue))
                        }
                    }
                )
            )
            .labelsHidden()
            .disabled(isControlDisabled)

        case (.int(_, let unit, let quickValues), .int(let intValue)):
            ConfigurationNumericControl(
                field: field,
                rawValue: intValue,
                unit: unit,
                quickValues: quickValues,
                isDisabled: isControlDisabled,
                onChange: { onChange(.int($0)) }
            )

        case (.enumeration(let options), .int(let intValue)):
            ConfigurationEnumControl(
                field: field,
                rawValue: intValue,
                options: options,
                isDisabled: isControlDisabled,
                onChange: { onChange(.int($0)) }
            )

        case (.bitmask(let options, _), .int(let intValue)):
            ConfigurationBitmaskControl(
                field: field,
                rawValue: intValue,
                options: options,
                isDisabled: isControlDisabled,
                onChange: { onChange(.int($0)) }
            )

        case (.string, .string(let stringValue)):
            ConfigurationStringControl(
                field: field,
                stringValue: stringValue,
                isDisabled: isControlDisabled,
                onChange: { onChange(.string($0)) }
            )

        default:
            Text(field.formattedValue(value))
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var footerView: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(field.description)
                .font(.caption)
                .foregroundStyle(.secondary)

            if !isDependencySatisfied {
                Text(String(localized: "control.dependency_inactive", bundle: .module))
                    .font(.caption)
                    .foregroundStyle(.orange)
            }

            Text(field.key)
                .font(.caption2.monospaced())
                .foregroundStyle(.tertiary)
        }
    }

    private var isControlDisabled: Bool {
        !isEditable || !isDependencySatisfied
    }
}

#Preview {
    Form {
        ForEach(ConfigurationField.experienceFields) { field in
            ConfigurationFieldRow(
                field: field,
                value: field.effectiveDefault,
                isModified: field.key == "base_exp_rate",
                isDependencySatisfied: field.key != "death_penalty_job",
                isEditable: true,
                onChange: { _ in },
                onReset: {}
            )
        }
    }
    .formStyle(.grouped)
}
