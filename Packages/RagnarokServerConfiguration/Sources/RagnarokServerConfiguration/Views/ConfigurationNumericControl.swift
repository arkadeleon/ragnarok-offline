//
//  ConfigurationNumericControl.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

import SwiftUI

struct ConfigurationNumericControl: View {
    var field: ConfigurationField
    var rawValue: Int
    var unit: ConfigurationField.Unit
    var quickValues: [Int]
    var isDisabled: Bool
    var onChange: (Int) -> Void

    @State private var text: String
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                TextField(field.title, text: $text)
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
                    #if os(iOS)
                    .keyboardType(unit.allowsDecimalInput ? .decimalPad : .numberPad)
                    #endif
                    .frame(maxWidth: 120)
                    .disabled(isDisabled)
                    .onChange(of: text) { _, newText in
                        handleTextChange(newText)
                    }
                    .onChange(of: rawValue) { _, newRawValue in
                        syncTextIfNeeded(with: newRawValue)
                    }

                if let suffix = unit.suffix {
                    Text(suffix)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            if !quickValues.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(quickValues, id: \.self) { quickValue in
                            let isSelected = rawValue == quickValue && errorMessage == nil
                            Button {
                                applyQuickValue(quickValue)
                            } label: {
                                Text(unit.formattedValue(from: quickValue))
                                    .font(.caption.monospacedDigit())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(
                                        isSelected ? Color.accentColor : Color.secondary.opacity(0.15),
                                        in: Capsule()
                                    )
                                    .foregroundStyle(isSelected ? Color.white : Color.primary)
                            }
                            .buttonStyle(.plain)
                            .disabled(isDisabled)
                        }
                    }
                }
            }
        }
    }

    init(
        field: ConfigurationField,
        rawValue: Int,
        unit: ConfigurationField.Unit,
        quickValues: [Int],
        isDisabled: Bool,
        onChange: @escaping (Int) -> Void
    ) {
        self.field = field
        self.rawValue = rawValue
        self.unit = unit
        self.quickValues = quickValues
        self.isDisabled = isDisabled
        self.onChange = onChange
        self._text = State(initialValue: unit.editableText(from: rawValue))
    }

    private func handleTextChange(_ newText: String) {
        guard let parsed = unit.parseRawValue(from: newText) else {
            errorMessage = String(localized: "validation.invalid_number", bundle: .module)
            return
        }

        if let validationError = field.validate(.int(parsed)) {
            errorMessage = field.validationMessage(for: validationError)
            return
        }

        errorMessage = nil
        if parsed != rawValue {
            onChange(parsed)
        }
    }

    private func syncTextIfNeeded(with newRawValue: Int) {
        if let parsed = unit.parseRawValue(from: text), parsed == newRawValue, errorMessage == nil {
            return
        }
        text = unit.editableText(from: newRawValue)
        errorMessage = nil
    }

    private func applyQuickValue(_ quickValue: Int) {
        text = unit.editableText(from: quickValue)
        errorMessage = nil
        if quickValue != rawValue {
            onChange(quickValue)
        }
    }
}
