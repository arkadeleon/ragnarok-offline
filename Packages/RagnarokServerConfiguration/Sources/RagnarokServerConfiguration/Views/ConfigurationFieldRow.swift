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

    @State private var errorMessage: String?

    var body: some View {
        if case (.bitmask(let options, _), .int(let intValue)) = (field.kind, value) {
            ConfigurationBitmaskControl(
                field: field,
                rawValue: intValue,
                options: options,
                isEditable: isEditable,
                isDisabled: isControlDisabled,
                onChange: { onChange(.int($0)) }
            ) {
                VStack(alignment: .leading, spacing: 6) {
                    labelView

                    if isEditable && isModified {
                        resetButton
                    }
                }
            }
            .opacity(isDependencySatisfied ? 1.0 : 0.6)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                if isEditable, case (.intRange(_, _, let minRange, let maxRange, let unit), .intRange(let range)) = (field.kind, value) {
                    VStack(alignment: .leading, spacing: 8) {
                        labelView

                        ConfigurationRangeControl(
                            field: field,
                            range: range,
                            minRange: minRange,
                            maxRange: maxRange,
                            unit: unit,
                            isDisabled: isControlDisabled,
                            errorMessage: $errorMessage,
                            onChange: { onChange(.intRange($0)) }
                        )

                        if isModified {
                            resetButton
                        }
                    }
                } else {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            labelView

                            if isEditable && isModified {
                                resetButton
                            }
                        }

                        Spacer(minLength: 8)

                        if isEditable {
                            editableControlView
                        } else {
                            readOnlyValueView
                        }
                    }
                }

                if let errorMessage, isEditable {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            .padding(.vertical, 2)
            .opacity(isDependencySatisfied ? 1.0 : 0.6)
        }
    }

    @ViewBuilder
    private var labelView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(field.title)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)

                if isModified {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 7, height: 7)
                }
            }

            Text(field.description)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var resetButton: some View {
        Button {
            errorMessage = nil
            onReset()
        } label: {
            Text(String(localized: "control.reset_field", bundle: .module))
                .font(.caption)
        }
        .buttonStyle(.borderless)
    }

    @ViewBuilder
    private var readOnlyValueView: some View {
        Text(field.formattedValue(value))
            .foregroundStyle(.secondary)
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
    }

    @ViewBuilder
    private var editableControlView: some View {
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
                errorMessage: $errorMessage,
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
        case (.string, .string(let stringValue)):
            ConfigurationStringControl(
                field: field,
                stringValue: stringValue,
                isDisabled: isControlDisabled,
                errorMessage: $errorMessage,
                onChange: { onChange(.string($0)) }
            )
        default:
            readOnlyValueView
        }
    }

    private var isControlDisabled: Bool {
        !isEditable || !isDependencySatisfied
    }
}

#Preview("Editable") {
    Form {
        ForEach(ConfigurationCategory.experience.fields(for: .renewal)) { field in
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

#Preview("Read-Only") {
    Form {
        ForEach(ConfigurationCategory.experience.fields(for: .renewal)) { field in
            ConfigurationFieldRow(
                field: field,
                value: field.effectiveDefault,
                isModified: field.key == "base_exp_rate",
                isDependencySatisfied: field.key != "death_penalty_job",
                isEditable: false,
                onChange: { _ in },
                onReset: {}
            )
        }
    }
    .formStyle(.grouped)
}
