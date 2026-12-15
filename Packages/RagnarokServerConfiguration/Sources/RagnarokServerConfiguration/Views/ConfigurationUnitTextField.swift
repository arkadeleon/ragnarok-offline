//
//  ConfigurationUnitTextField.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

import SwiftUI

struct ConfigurationUnitTextField: View {
    var title: String
    @Binding var text: String
    var suffix: String?
    var allowsDecimalInput: Bool
    var width: CGFloat
    var isDisabled: Bool
    var hasError: Bool
    var isFocused: FocusState<Bool>.Binding
    var onSubmit: () -> Void

    var body: some View {
        HStack(spacing: 3) {
            TextField(title, text: $text)
                .labelsHidden()
                .textFieldStyle(.plain)
                .focusEffectDisabled()
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                #if os(iOS) || os(visionOS)
                .keyboardType(allowsDecimalInput ? .decimalPad : .numberPad)
                #endif
                .focused(isFocused)
                .disabled(isDisabled)
                .onSubmit(onSubmit)

            if let suffix {
                Text(suffix)
                    .foregroundStyle(.tertiary)
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, 8)
        #if os(macOS)
        .padding(.vertical, 4)
        #else
        .padding(.vertical, 6)
        #endif
        .frame(width: width)
        .overlay {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .strokeBorder(borderColor, lineWidth: isFocused.wrappedValue || hasError ? 1.5 : 1)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if !isDisabled {
                isFocused.wrappedValue = true
            }
        }
    }

    private var borderColor: Color {
        if hasError {
            .red
        } else if isFocused.wrappedValue {
            .accentColor
        } else {
            Color.primary.opacity(0.15)
        }
    }
}
