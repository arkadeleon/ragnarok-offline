//
//  RagnarokMetrics.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

public struct RagnarokMetrics: Sendable, Hashable {
    public static let regular = RagnarokMetrics(controlSize: .regular)
    public static let large = RagnarokMetrics(controlSize: .large)

    // MARK: - Invariant RO Visual Geometry

    public static let borderWidth: CGFloat = 1
    public static let windowCornerRadius: CGFloat = 3
    public static let controlCornerRadius: CGFloat = 3
    public static let insetCornerRadius: CGFloat = 2
    public static let pinstripeStep: CGFloat = 2
    public static let scrollbarThickness: CGFloat = 13
    public static let tooltipOffset: CGFloat = 26

    // MARK: - Control-Size Metrics

    public let isLarge: Bool

    public var font: RagnarokFont {
        isLarge ? .large : .regular
    }

    public var titleBarHeight: CGFloat {
        isLarge ? 28 : 17
    }

    public var titleBarOrbSize: CGFloat {
        isLarge ? 16 : 11
    }

    public var bottomBarHeight: CGFloat {
        isLarge ? 36 : 21
    }

    public var bottomBarWideHeight: CGFloat {
        isLarge ? 48 : 29
    }

    public var buttonHeight: CGFloat {
        isLarge ? 34 : 20
    }

    public var buttonMinWidth: CGFloat {
        isLarge ? 64 : 42
    }

    public var largeButtonHeight: CGFloat {
        isLarge ? 44 : 24
    }

    public var largeButtonMinWidth: CGFloat {
        isLarge ? 120 : 96
    }

    public var textFieldHeight: CGFloat {
        isLarge ? 36 : 20
    }

    public var checkboxSize: CGFloat {
        isLarge ? 16 : 10
    }

    public var radioSize: CGFloat {
        isLarge ? 18 : 12
    }

    public var tabHeight: CGFloat {
        isLarge ? 32 : 21
    }

    public var verticalTabWidth: CGFloat {
        isLarge ? 28 : 20
    }

    public var verticalTabMinHeight: CGFloat {
        isLarge ? 48 : 34
    }

    public var gaugeHeight: CGFloat {
        isLarge ? 14 : 9
    }

    public var expGaugeHeight: CGFloat {
        isLarge ? 8 : 6
    }

    public var sliderTrackHeight: CGFloat {
        isLarge ? 6 : 4
    }

    public var sliderThumbWidth: CGFloat {
        isLarge ? 20 : 12
    }

    public var sliderThumbHeight: CGFloat {
        isLarge ? 14 : 8
    }

    public var slotSize: CGFloat {
        isLarge ? 44 : 32
    }

    public var minTouchTarget: CGFloat {
        isLarge ? 44 : 0
    }

    public init(controlSize: ControlSize) {
        switch controlSize {
        case .large, .extraLarge:
            self.isLarge = true
        default:
            self.isLarge = false
        }
    }
}

private struct RagnarokTouchTargetModifier: ViewModifier {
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

public extension View {
    /// Expands the interactive hit area to 44x44pt when running under `.controlSize(.large)`.
    func ragnarokTouchTarget() -> some View {
        modifier(RagnarokTouchTargetModifier())
    }
}
