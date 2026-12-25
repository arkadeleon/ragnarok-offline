//
//  GameLayout.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/25.
//

import SwiftUI

struct GameLayout: Equatable, Sendable {
    static let referenceSize = CGSize(width: 640, height: 480)

    enum SizeClass: Equatable, Sendable {
        case compactWidth
        case compactHeight
        case regular
    }

    var size = GameLayout.referenceSize
    var safeAreaInsets = EdgeInsets()

    var sizeClass: SizeClass {
        if size.width < 640 {
            .compactWidth
        } else if size.height < 500 {
            .compactHeight
        } else {
            .regular
        }
    }

    func scaledWidth(_ value: CGFloat) -> CGFloat {
        value * size.width / GameLayout.referenceSize.width
    }

    func scaledHeight(_ value: CGFloat) -> CGFloat {
        value * size.height / GameLayout.referenceSize.height
    }
}

extension EnvironmentValues {
    @Entry var gameLayout = GameLayout()
}

private struct GameLayoutObserverModifier: ViewModifier {
    @State private var gameLayout = GameLayout()

    func body(content: Content) -> some View {
        content
            .environment(\.gameLayout, gameLayout)
            .onGeometryChange(for: GameLayout.self) { proxy in
                let size = CGSize(
                    width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                    height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
                )
                return GameLayout(size: size, safeAreaInsets: proxy.safeAreaInsets)
            } action: { newLayout in
                gameLayout = newLayout
            }
    }
}

extension View {
    func observeGameLayout() -> some View {
        modifier(GameLayoutObserverModifier())
    }
}
