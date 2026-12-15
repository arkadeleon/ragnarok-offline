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
    var isEditable: Bool
    var isDisabled: Bool
    var onChange: (Int) -> Void

    @State private var isPresentingSheet = false

    var body: some View {
        Button {
            isPresentingSheet = true
        } label: {
            Text("\(field.formattedValue(.int(rawValue)))…")
                .monospacedDigit()
        }
        .buttonStyle(.bordered)
        .disabled(isEditable && isDisabled)
        .sheet(isPresented: $isPresentingSheet) {
            NavigationStack {
                ConfigurationBitmaskSelectionView(
                    field: field,
                    rawValue: rawValue,
                    options: options,
                    isEditable: isEditable,
                    isDisabled: isDisabled,
                    onChange: onChange
                )
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(String(localized: "control.done", bundle: .module)) {
                            isPresentingSheet = false
                        }
                    }
                }
            }
            #if os(macOS)
            .frame(minWidth: 360, minHeight: 320)
            #elseif os(iOS)
            .presentationDetents([.medium, .large])
            #endif
        }
    }
}

private struct ConfigurationBitmaskSelectionView: View {
    var field: ConfigurationField
    var rawValue: Int
    var options: [ConfigurationField.BitmaskOption]
    var isEditable: Bool
    var isDisabled: Bool
    var onChange: (Int) -> Void

    var body: some View {
        Form {
            Section {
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

                            Spacer()

                            Text(String(localized: isSet ? "control.bool.on" : "control.bool.off", bundle: .module))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle(field.title)
        .toolbarTitleDisplayMode(.inline)
    }
}
