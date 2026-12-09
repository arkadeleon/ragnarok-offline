//
//  ConfigurationBitmaskControl.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

import SwiftUI

struct ConfigurationBitmaskControl: View {
    var field: ConfigurationField
    var rawValue: Int
    var options: [ConfigurationField.BitmaskOption]
    var isDisabled: Bool
    var onChange: (Int) -> Void

    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(options) { option in
                    let isOn = Binding<Bool>(
                        get: {
                            (rawValue & option.bit) != 0
                        },
                        set: { newValue in
                            let nextValue = newValue ? (rawValue | option.bit) : (rawValue & ~option.bit)
                            if nextValue != rawValue {
                                onChange(nextValue)
                            }
                        }
                    )

                    Toggle(option.title, isOn: isOn)
                        .disabled(isDisabled)
                }
            }
            .padding(.top, 4)
        } label: {
            Text(field.formattedValue(.int(rawValue)))
                .foregroundStyle(.secondary)
        }
    }
}
