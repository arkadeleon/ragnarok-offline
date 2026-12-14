//
//  ConfigurationRangeControl.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/13.
//

import SwiftUI

struct ConfigurationRangeControl: View {
    var field: ConfigurationField
    var range: ClosedRange<Int>
    var minRange: ClosedRange<Int>
    var maxRange: ClosedRange<Int>
    var unit: ConfigurationField.Unit
    var isDisabled: Bool
    @Binding var errorMessage: String?
    var onChange: (ClosedRange<Int>) -> Void

    @State private var minErrorMessage: String?
    @State private var maxErrorMessage: String?

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            RangeEndpointInput(
                label: String(localized: "control.range.min", bundle: .module),
                field: field,
                rawValue: range.lowerBound,
                validRange: minRange,
                unit: unit,
                isDisabled: isDisabled,
                wouldCrossBound: { $0 > range.upperBound },
                errorMessage: $minErrorMessage,
                onCommit: { newMin in
                    let newMax = max(newMin, range.upperBound)
                    if maxRange.contains(newMax) {
                        onChange(newMin...newMax)
                    }
                }
            )

            Text(verbatim: "–")
                .foregroundStyle(.secondary)
                .padding(.bottom, 6)

            RangeEndpointInput(
                label: String(localized: "control.range.max", bundle: .module),
                field: field,
                rawValue: range.upperBound,
                validRange: maxRange,
                unit: unit,
                isDisabled: isDisabled,
                wouldCrossBound: { $0 < range.lowerBound },
                errorMessage: $maxErrorMessage,
                onCommit: { newMax in
                    let newMin = min(range.lowerBound, newMax)
                    if minRange.contains(newMin) {
                        onChange(newMin...newMax)
                    }
                }
            )
        }
        .onChange(of: minErrorMessage) { _, _ in
            errorMessage = minErrorMessage ?? maxErrorMessage
        }
        .onChange(of: maxErrorMessage) { _, _ in
            errorMessage = minErrorMessage ?? maxErrorMessage
        }
    }
}

private struct RangeEndpointInput: View {
    private static let textFieldWidth: CGFloat = 90

    var label: String
    var field: ConfigurationField
    var rawValue: Int
    var validRange: ClosedRange<Int>
    var unit: ConfigurationField.Unit
    var isDisabled: Bool
    var wouldCrossBound: (Int) -> Bool
    @Binding var errorMessage: String?
    var onCommit: (Int) -> Void

    @State private var text: String
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)

            HStack(spacing: 4) {
                TextField(label, text: $text)
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
                    #if os(iOS) || os(visionOS)
                    .keyboardType(unit.allowsDecimalInput ? .decimalPad : .numberPad)
                    #endif
                    .frame(width: Self.textFieldWidth)
                    .focused($isFocused)
                    .disabled(isDisabled)
                    .onSubmit {
                        commitOrRestoreText()
                    }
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
                    .onDisappear {
                        commitOrRestoreText()
                    }

                if let suffix = unit.suffix {
                    Text(suffix)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
        }
    }

    init(
        label: String,
        field: ConfigurationField,
        rawValue: Int,
        validRange: ClosedRange<Int>,
        unit: ConfigurationField.Unit,
        isDisabled: Bool,
        wouldCrossBound: @escaping (Int) -> Bool,
        errorMessage: Binding<String?>,
        onCommit: @escaping (Int) -> Void
    ) {
        self.label = label
        self.field = field
        self.rawValue = rawValue
        self.validRange = validRange
        self.unit = unit
        self.isDisabled = isDisabled
        self.wouldCrossBound = wouldCrossBound
        self._errorMessage = errorMessage
        self.onCommit = onCommit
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

        guard validRange.contains(parsed) else {
            errorMessage = field.validationMessage(for: .outOfRange(validRange))
            return
        }

        errorMessage = nil
        // Defer bound-crossing commits until submit/blur so intermediate digits do not clobber the sibling bound.
        if parsed != rawValue && !wouldCrossBound(parsed) {
            onCommit(parsed)
        }
    }

    private func commitOrRestoreText() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let parsed = unit.parseRawValue(from: trimmed),
              validRange.contains(parsed) else {
            text = unit.editableText(from: rawValue)
            errorMessage = nil
            return
        }

        errorMessage = nil
        if parsed != rawValue {
            onCommit(parsed)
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
