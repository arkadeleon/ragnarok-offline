//
//  RagnarokMetrics.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct RagnarokMetrics: Sendable, Hashable {
    static let regular = RagnarokMetrics(controlSize: .regular)
    static let large = RagnarokMetrics(controlSize: .large)

    // MARK: - Invariant RO Visual Geometry

    static let borderWidth: CGFloat = 1
    static let windowCornerRadius: CGFloat = 3
    static let controlCornerRadius: CGFloat = 3
    static let insetCornerRadius: CGFloat = 2
    static let pinstripeStep: CGFloat = 2
    static let scrollbarThickness: CGFloat = 13
    static let tooltipOffset: CGFloat = 26

    // MARK: - Control-Size Metrics

    let isLarge: Bool

    var font: RagnarokFont {
        isLarge ? .large : .regular
    }

    var titleBarHeight: CGFloat {
        isLarge ? 28 : 17
    }

    var titleBarOrbSize: CGFloat {
        isLarge ? 16 : 11
    }

    var bottomBarHeight: CGFloat {
        isLarge ? 36 : 21
    }

    var bottomBarWideHeight: CGFloat {
        isLarge ? 48 : 29
    }

    var buttonHeight: CGFloat {
        isLarge ? 34 : 20
    }

    var buttonMinWidth: CGFloat {
        isLarge ? 64 : 42
    }

    var largeButtonHeight: CGFloat {
        isLarge ? 44 : 24
    }

    var largeButtonMinWidth: CGFloat {
        isLarge ? 120 : 96
    }

    var textFieldHeight: CGFloat {
        isLarge ? 36 : 20
    }

    var checkboxSize: CGFloat {
        isLarge ? 16 : 10
    }

    var radioSize: CGFloat {
        isLarge ? 18 : 12
    }

    var tabHeight: CGFloat {
        isLarge ? 32 : 21
    }

    var verticalTabWidth: CGFloat {
        isLarge ? 28 : 20
    }

    var verticalTabMinHeight: CGFloat {
        isLarge ? 48 : 34
    }

    var gaugeHeight: CGFloat {
        isLarge ? 14 : 9
    }

    var expGaugeHeight: CGFloat {
        isLarge ? 8 : 6
    }

    var sliderTrackHeight: CGFloat {
        isLarge ? 6 : 4
    }

    var sliderThumbWidth: CGFloat {
        isLarge ? 20 : 12
    }

    var sliderThumbHeight: CGFloat {
        isLarge ? 14 : 8
    }

    var slotSize: CGFloat {
        isLarge ? 44 : 32
    }

    var minTouchTarget: CGFloat {
        isLarge ? 44 : 0
    }

    init(controlSize: ControlSize) {
        switch controlSize {
        case .large, .extraLarge:
            self.isLarge = true
        default:
            self.isLarge = false
        }
    }
}

private struct TouchTargetModifier: ViewModifier {
    @Environment(\.controlSize) private var controlSize

    func body(content: Content) -> some View {
        let target = RagnarokMetrics(controlSize: controlSize).minTouchTarget
        if target > 0 {
            content
                .frame(minWidth: target, minHeight: target)
                .contentShape(Rectangle())
        } else {
            content
                .contentShape(Rectangle())
        }
    }
}

extension View {
    /// Expands the interactive hit area to 44x44pt when running under `.controlSize(.large)`.
    func ragnarokTouchTarget() -> some View {
        modifier(TouchTargetModifier())
    }
}
