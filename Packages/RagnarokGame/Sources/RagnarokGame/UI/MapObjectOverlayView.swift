//
//  MapObjectOverlayView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/30.
//

import RagnarokNetwork
import SwiftUI

struct MapObjectOverlayView: View {
    var overlayState: MapObjectOverlayState

    var body: some View {
        MapObjectOverlayLayout {
            ForEach(overlayState.overlays) { overlay in
                if let hpBar = overlay.hpBar, let position = overlay.hpBarPosition {
                    HPBarView(
                        hp: hpBar.hp,
                        maxHp: hpBar.maxHp,
                        sp: hpBar.maxSp > 0 ? hpBar.sp : nil,
                        maxSp: hpBar.maxSp > 0 ? hpBar.maxSp : nil,
                        objectType: hpBar.objectType
                    )
                    .layoutValue(key: OverlayPositionKey.self, value: position)
                }

                if let name = overlay.name, let position = overlay.namePosition {
                    MapObjectNameView(text: name.text, objectType: name.objectType)
                        .layoutValue(key: OverlayPositionKey.self, value: position)
                        .layoutValue(key: OverlayClampToBoundsKey.self, value: true)
                }

                if let castProgress = overlay.castProgress, let position = overlay.castBarPosition {
                    CastBarView(progress: CGFloat(castProgress))
                        .layoutValue(key: OverlayPositionKey.self, value: position)
                }

                if let chat = overlay.chat, let position = overlay.chatPosition {
                    MapObjectChatView(message: chat.message, color: chat.color)
                        .layoutValue(key: OverlayPositionKey.self, value: position)
                        .layoutValue(key: OverlayVerticalAnchorKey.self, value: .bottom)
                        .layoutValue(key: OverlayMaxWidthKey.self, value: 220)
                        .layoutValue(key: OverlayClampToBoundsKey.self, value: true)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private enum OverlayVerticalAnchor {
    case top
    case bottom
}

private struct MapObjectOverlayLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            guard let position = subview[OverlayPositionKey.self] else {
                continue
            }

            let subviewProposal = ProposedViewSize(width: subview[OverlayMaxWidthKey.self], height: nil)
            let size = subview.sizeThatFits(subviewProposal)
            var x = bounds.minX + position.x - size.width / 2
            var y = switch subview[OverlayVerticalAnchorKey.self] {
            case .top:
                bounds.minY + position.y
            case .bottom:
                bounds.minY + position.y - size.height
            }

            if subview[OverlayClampToBoundsKey.self] {
                let margin: CGFloat = 3
                let minX = bounds.minX - margin
                let maxX = max(minX, bounds.maxX - size.width + margin)
                let minY = bounds.minY - margin
                let maxY = max(minY, bounds.maxY - size.height + margin)
                x = min(max(x, minX), maxX)
                y = min(max(y, minY), maxY)
            }

            subview.place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(size))
        }
    }
}

private struct OverlayPositionKey: LayoutValueKey {
    static let defaultValue: CGPoint? = nil
}

private struct OverlayVerticalAnchorKey: LayoutValueKey {
    static let defaultValue: OverlayVerticalAnchor = .top
}

private struct OverlayMaxWidthKey: LayoutValueKey {
    static let defaultValue: CGFloat? = nil
}

private struct OverlayClampToBoundsKey: LayoutValueKey {
    static let defaultValue = false
}
