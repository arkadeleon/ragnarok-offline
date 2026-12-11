//
//  ConfigurationEnumControl.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

import SwiftUI

struct ConfigurationEnumControl: View {
    var field: ConfigurationField
    var rawValue: Int
    var options: [ConfigurationField.EnumOption]
    var isDisabled: Bool
    var onChange: (Int) -> Void

    var body: some View {
        let selection = Binding<Int>(
            get: {
                rawValue
            },
            set: { newValue in
                if newValue != rawValue {
                    onChange(newValue)
                }
            }
        )

        Picker(field.title, selection: selection) {
            ForEach(options) { option in
                Text(option.title)
                    .tag(option.value)
            }
        }
        .labelsHidden()
        .pickerStyle(.menu)
        .fixedSize(horizontal: true, vertical: false)
        .disabled(isDisabled)
    }
}
