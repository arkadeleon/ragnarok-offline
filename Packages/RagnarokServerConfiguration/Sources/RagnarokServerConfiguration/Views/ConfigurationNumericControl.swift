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
    var unit: ConfigurationField.Unit
    var quickValues: [Int]
    var isDisabled: Bool
    @Binding var errorMessage: String?
    var onChange: (Int) -> Void

    @State private var text: String
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                TextField(field.title, text: $text)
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

                if let suffix = unit.suffix {
                    Text(suffix)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }

            if !quickValues.isEmpty {
                QuickValueFlowLayout(spacing: 4) {
                    ForEach(quickValues, id: \.self) { quickValue in
                        let isSelected = rawValue == quickValue && errorMessage == nil
                        Button {
                            applyQuickValue(quickValue)
                        } label: {
                            Text(unit.formattedValue(from: quickValue))
                                .font(.caption.monospacedDigit())
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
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
                .frame(width: Self.textFieldWidth, alignment: .trailing)
            }
        }
    }

    init(
        field: ConfigurationField,
        rawValue: Int,
        unit: ConfigurationField.Unit,
        quickValues: [Int],
        isDisabled: Bool,
        errorMessage: Binding<String?>,
        onChange: @escaping (Int) -> Void
    ) {
        self.field = field
        self.rawValue = rawValue
        self.unit = unit
        self.quickValues = quickValues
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

    private func applyQuickValue(_ quickValue: Int) {
        text = unit.editableText(from: quickValue)
        errorMessage = nil
        isFocused = false
        if quickValue != rawValue {
            onChange(quickValue)
        }
    }
}

private struct QuickValueFlowLayout: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let rows = makeRows(for: subviews, maxWidth: maxWidth)
        let width = rows.map(\.width).max() ?? 0
        let height = rows.reduce(CGFloat(0)) { partial, row in
            partial + row.height
        } + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let rows = makeRows(for: subviews, maxWidth: bounds.width)
        var currentY = bounds.minY

        for row in rows {
            var currentX = bounds.maxX - row.width
            for item in row.items {
                item.subview.place(
                    at: CGPoint(x: currentX, y: currentY),
                    proposal: ProposedViewSize(item.size)
                )
                currentX += item.size.width + spacing
            }
            currentY += row.height + spacing
        }
    }

    private struct Row {
        var items: [(subview: LayoutSubview, size: CGSize)] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func makeRows(for subviews: Subviews, maxWidth: CGFloat) -> [Row] {
        var rows: [Row] = []
        var currentRow = Row()

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let nextWidth = currentRow.items.isEmpty ? size.width : currentRow.width + spacing + size.width
            if !currentRow.items.isEmpty && nextWidth > maxWidth {
                rows.append(currentRow)
                currentRow = Row(items: [(subview, size)], width: size.width, height: size.height)
            } else {
                currentRow.items.append((subview, size))
                currentRow.width = nextWidth
                currentRow.height = max(currentRow.height, size.height)
            }
        }

        if !currentRow.items.isEmpty {
            rows.append(currentRow)
        }

        return rows
    }
}
