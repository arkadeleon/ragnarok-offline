//
//  ConfigurationBitmaskControl.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

import SwiftUI

struct ConfigurationBitmaskControl<Label: View>: View {
    var field: ConfigurationField
    var rawValue: Int
    var options: [ConfigurationField.BitmaskOption]
    var isEditable: Bool
    var isDisabled: Bool
    var onChange: (Int) -> Void
    @ViewBuilder var label: () -> Label

    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(options) { option in
                    let isSet = (rawValue & option.bit) != 0
                    if isEditable {
                        let isOn = Binding<Bool>(
                            get: {
                                isSet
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
                    } else {
                        HStack {
                            Text(option.title)
                                .foregroundStyle(isSet ? .primary : .secondary)

                            Spacer()

                            if isSet {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.tint)
                            }
                        }
                    }
                }
            }
            .padding(.top, 4)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                label()

                Spacer(minLength: 8)

                Text(field.formattedValue(.int(rawValue)))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
    }
}
