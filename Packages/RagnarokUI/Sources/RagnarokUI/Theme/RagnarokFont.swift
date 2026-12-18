//
//  RagnarokFont.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

public struct RagnarokFont: Sendable, Hashable {
    public static let regular = RagnarokFont(controlSize: .regular)
    public static let large = RagnarokFont(controlSize: .large)

    public let isLarge: Bool

    public var windowTitle: Font {
        .system(size: isLarge ? 15 : 11.5, weight: .bold)
    }

    public var sectionHeader: Font {
        .system(size: isLarge ? 14 : 11, weight: .bold)
    }

    public var body: Font {
        .system(size: isLarge ? 14 : 11, weight: .regular)
    }

    public var caption: Font {
        .system(size: isLarge ? 12 : 10, weight: .regular)
    }

    public var numeric: Font {
        .system(size: isLarge ? 13 : 10, weight: .medium).monospacedDigit()
    }

    public var badge: Font {
        .system(size: isLarge ? 11 : 9, weight: .bold).monospacedDigit()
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
