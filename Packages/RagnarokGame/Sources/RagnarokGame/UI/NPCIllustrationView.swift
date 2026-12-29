//
//  NPCIllustrationView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/24.
//

import RagnarokNetwork
import RagnarokResources
import SwiftUI

struct NPCIllustrationView: View {
    var illustration: NPCIllustration

    @Environment(GameContext.self) private var gameContext
    @Environment(\.gameLayout) private var gameLayout

    @State private var image: Resources.Image?

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: alignment) {
                Color.clear

                if let image {
                    let size = fittedSize(for: image, in: proxy.size)
                    NPCIllustrationImageView(illustration: illustration, image: image, size: size)
                        .padding(.leading, leadingInset)
                        .padding(.trailing, trailingInset)
                        .padding(.top, topInset)
                        .padding(.bottom, bottomInset)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .allowsHitTesting(illustration.isClosable)
        .task(id: illustration.imageName) {
            image = try? await gameContext.resourceManager.illustrationImage(forName: illustration.imageName)
        }
    }

    private var alignment: Alignment {
        switch illustration.position {
        case .bottomLeft, .multiBottomLeft:
            .bottomLeading
        case .bottomCenter, .multiBottomCenter:
            .bottom
        case .bottomRight, .multiBottomRight:
            .bottomTrailing
        case .centerTitled, .centerClosable, .multiCenter:
            .center
        }
    }

    private var isCentered: Bool {
        switch illustration.position {
        case .centerTitled, .centerClosable, .multiCenter:
            true
        default:
            false
        }
    }

    private var leadingInset: CGFloat {
        if illustration.position == .bottomLeft {
            floor(gameLayout.scaledWidth(40))
        } else if isCentered {
            12
        } else {
            0
        }
    }

    private var trailingInset: CGFloat {
        if illustration.position == .bottomRight {
            floor(gameLayout.scaledWidth(40))
        } else if isCentered {
            12
        } else {
            0
        }
    }

    private var topInset: CGFloat {
        isCentered ? 12 : 8
    }

    private var bottomInset: CGFloat {
        isCentered ? 12 : 0
    }

    private var maxWidthFraction: CGFloat {
        switch gameLayout.sizeClass {
        case .compactWidth:
            2.0 / 3.0
        case .compactHeight, .regular:
            0.5
        }
    }

    private func fittedSize(for image: Resources.Image, in containerSize: CGSize) -> CGSize {
        let chromeHeight: CGFloat = illustration.hasTitleBar ? 17 : 0
        let maxWidth = gameLayout.size.width * maxWidthFraction
        let availableWidth = max(min(containerSize.width - leadingInset - trailingInset, maxWidth), 1)
        let availableHeight = max(containerSize.height - topInset - bottomInset - chromeHeight, 1)

        let imageSize = CGSize(width: image.cgImage.width, height: image.cgImage.height)
        guard imageSize.width > 0, imageSize.height > 0 else {
            return .zero
        }

        let scale = min(1, availableWidth / imageSize.width, availableHeight / imageSize.height)
        return CGSize(
            width: floor(imageSize.width * scale),
            height: floor(imageSize.height * scale)
        )
    }
}

private struct NPCIllustrationImageView: View {
    var illustration: NPCIllustration
    var image: Resources.Image
    var size: CGSize

    @Environment(PlaySession.self) private var playSession

    var body: some View {
        if illustration.hasTitleBar {
            VStack(spacing: 0) {
                GameTitleBar(nil) {
                    playSession.closeIllustration()
                }

                Image(decorative: image.cgImage, scale: 1)
                    .resizable()
                    .frame(width: size.width, height: size.height)
            }
            .frame(width: size.width)
        } else if illustration.isClosable {
            Image(decorative: image.cgImage, scale: 1)
                .resizable()
                .frame(width: size.width, height: size.height)
                .overlay(alignment: .topTrailing) {
                    GameCloseButton {
                        playSession.closeIllustration()
                    }
                    .padding(3)
                }
        } else {
            Image(decorative: image.cgImage, scale: 1)
                .resizable()
                .frame(width: size.width, height: size.height)
        }
    }
}

#Preview {
    NPCIllustrationView(illustration: NPCIllustration(imageName: "kafra_01", position: .bottomRight))
        .observeGameLayout()
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
