//
//  NPCOverlayView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/25.
//

import RagnarokNetwork
import SwiftUI

struct NPCOverlayView: View {
    var illustration: NPCIllustration?
    var dialog: NPCDialog?

    @Environment(\.gameLayout) private var gameLayout

    var body: some View {
        ZStack {
            if let illustration {
                NPCIllustrationView(illustration: illustration)
            }

            if let dialog {
                dialogView(dialog)
            }
        }
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func dialogView(_ dialog: NPCDialog) -> some View {
        if let illustration {
            switch gameLayout.sizeClass {
            case .compactWidth:
                NPCDialogView(dialog: dialog)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, max(110 + gameLayout.safeAreaInsets.top, gameLayout.scaledHeight(100)))
            case .compactHeight:
                NPCDialogView(dialog: dialog)
                    .offset(x: compactHeightDialogOffsetX(for: illustration.position))
            case .regular:
                NPCDialogView(dialog: dialog)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, max(60, gameLayout.scaledHeight(100)))
            }
        } else {
            NPCDialogView(dialog: dialog)
        }
    }

    private func compactHeightDialogOffsetX(for position: NPCIllustrationPosition) -> CGFloat {
        switch position {
        case .bottomLeft, .multiBottomLeft:
            floor(gameLayout.scaledWidth(45))
        case .bottomRight, .multiBottomRight:
            -floor(gameLayout.scaledWidth(45))
        default:
            0
        }
    }
}

private extension NPCDialog {
    static var preview: NPCDialog {
        NPCDialog(
            npcID: 0,
            message: "[Kafra Employee]\nWelcome to the Kafra Corporation.\nThe Kafra Services are always on your side.",
            action: .next,
            menu: [
                "Save",
                "Use Storage",
                "Use Teleport Service",
                "Cancel",
            ]
        )
    }
}

#Preview("Bottom Left") {
    NPCOverlayView(
        illustration: NPCIllustration(imageName: "kafra_01", position: .bottomLeft),
        dialog: .preview
    )
    .observeGameLayout()
    .environment(GameContext.testing)
    .environment(PlaySession.testing)
}

#Preview("Bottom Center") {
    NPCOverlayView(
        illustration: NPCIllustration(imageName: "kafra_02", position: .bottomCenter),
        dialog: .preview
    )
    .observeGameLayout()
    .environment(GameContext.testing)
    .environment(PlaySession.testing)
}

#Preview("Bottom Right") {
    NPCOverlayView(
        illustration: NPCIllustration(imageName: "kafra_03", position: .bottomRight),
        dialog: .preview
    )
    .observeGameLayout()
    .environment(GameContext.testing)
    .environment(PlaySession.testing)
}

#Preview("Center Titled") {
    NPCOverlayView(
        illustration: NPCIllustration(imageName: "kafra_04", position: .centerTitled),
        dialog: .preview
    )
    .observeGameLayout()
    .environment(GameContext.testing)
    .environment(PlaySession.testing)
}

#Preview("Center Closable") {
    NPCOverlayView(
        illustration: NPCIllustration(imageName: "kafra_05", position: .centerClosable),
        dialog: .preview
    )
    .observeGameLayout()
    .environment(GameContext.testing)
    .environment(PlaySession.testing)
}
