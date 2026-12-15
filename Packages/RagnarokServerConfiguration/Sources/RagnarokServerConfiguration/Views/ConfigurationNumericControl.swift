//
//  ConfigurationNumericControl.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

import SwiftUI

struct ConfigurationNumericControl: View {
    private static let textFieldWidth: CGFloat = 120

    var field: ConfigurationField
    var rawValue: Int
    var validRange: ClosedRange<Int>
    var unit: ConfigurationField.Unit
    var isDisabled: Bool
    @Binding var errorMessage: String?
    var onChange: (Int) -> Void

    @State private var text: String
    @FocusState private var isFocused: Bool

    var body: some View {
        ConfigurationUnitTextField(
            title: rangePlaceholder,
            text: $text,
            suffix: unit.suffix,
            allowsDecimalInput: unit.allowsDecimalInput,
            width: Self.textFieldWidth,
            isDisabled: isDisabled,
            hasError: errorMessage != nil,
            isFocused: $isFocused,
            onSubmit: {
                commitOrRestoreText()
            }
        )
        .accessibilityLabel(field.title)
        .onChange(of: text) { _, newText in
            handleTextChange(newText)
        }
        .onChange(of: isFocused) { _, focused in
            if !focused {
                commitOrRestoreText()
            }
        }
        .onChange(of: rawValue) { _, newRawValue in
            syncTextIfNeeded(with: newRawValue)
        }
    }

    private var rangePlaceholder: String {
        let lower = unit.editableText(from: validRange.lowerBound)
        let upper = unit.editableText(from: validRange.upperBound)
        return "\(lower)–\(upper)"
    }

    init(
        field: ConfigurationField,
        rawValue: Int,
        validRange: ClosedRange<Int>,
        unit: ConfigurationField.Unit,
        isDisabled: Bool,
        errorMessage: Binding<String?>,
        onChange: @escaping (Int) -> Void
    ) {
        self.field = field
        self.rawValue = rawValue
        self.validRange = validRange
        self.unit = unit
        self.isDisabled = isDisabled
        self._errorMessage = errorMessage
        self.onChange = onChange
        self._text = State(initialValue: unit.editableText(from: rawValue))
    }

    private func handleTextChange(_ newText: String) {
        if newText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            if isFocused {
                errorMessage = nil
            } else {
                text = unit.editableText(from: rawValue)
                errorMessage = nil
            }
            return
        }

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

    private func commitOrRestoreText() {
        if errorMessage != nil || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            text = unit.editableText(from: rawValue)
            errorMessage = nil
        }
    }

    private func syncTextIfNeeded(with newRawValue: Int) {
        if let parsed = unit.parseRawValue(from: text), parsed == newRawValue, errorMessage == nil {
            return
        }
        text = unit.editableText(from: newRawValue)
        errorMessage = nil
    }
}
