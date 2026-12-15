//
//  ConfigurationStringControl.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

import SwiftUI

struct ConfigurationStringControl: View {
    var field: ConfigurationField
    var stringValue: String
    var isDisabled: Bool
    @Binding var errorMessage: String?
    var onChange: (String) -> Void

    @State private var text: String

    var body: some View {
        TextField(field.title, text: $text)
            .labelsHidden()
            .multilineTextAlignment(.trailing)
            .textFieldStyle(.roundedBorder)
            .frame(maxWidth: 180)
            .disabled(isDisabled)
            .onChange(of: text) { _, newText in
                if let validationError = field.validate(.string(newText)) {
                    errorMessage = field.validationMessage(for: validationError)
                    return
                }
                errorMessage = nil
                if newText != stringValue {
                    onChange(newText)
                }
            }
            .onChange(of: stringValue) { _, newValue in
                if text != newValue {
                    text = newValue
                    errorMessage = nil
                }
            }
    }

    init(
        field: ConfigurationField,
        stringValue: String,
        isDisabled: Bool,
        errorMessage: Binding<String?>,
        onChange: @escaping (String) -> Void
    ) {
        self.field = field
        self.stringValue = stringValue
        self.isDisabled = isDisabled
        self._errorMessage = errorMessage
        self.onChange = onChange
        self._text = State(initialValue: stringValue)
    }
}
