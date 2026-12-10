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
    var onChange: (String) -> Void

    @State private var text: String
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField(field.title, text: $text)
                .labelsHidden()
                .textFieldStyle(.roundedBorder)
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

            if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    init(
        field: ConfigurationField,
        stringValue: String,
        isDisabled: Bool,
        onChange: @escaping (String) -> Void
    ) {
        self.field = field
        self.stringValue = stringValue
        self.isDisabled = isDisabled
        self.onChange = onChange
        self._text = State(initialValue: stringValue)
    }
}
