//
//  ACTFilePreviewView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/4/24.
//

import RagnarokFileFormats
import RagnarokSprites
import SwiftUI

struct ACTFilePreviewView: View {
    var file: File

    private enum ViewMode {
        case actions
        case tree
    }

    @State private var viewMode: ViewMode = .actions

    var body: some View {
        Group {
            switch viewMode {
            case .actions:
                ACTFileActionView(file: file)
            case .tree:
                FileJSONViewer(file: file)
            }
        }
        .toolbar {
            Menu {
                Picker("View Mode", selection: $viewMode) {
                    Label("Actions", systemImage: "square.grid.2x2")
                        .tag(ViewMode.actions)
                    Label("Tree", systemImage: "list.bullet.indent")
                        .tag(ViewMode.tree)
                }
            } label: {
                Image(systemName: "ellipsis")
            }
        }
    }
}

struct ACTFileActionView: View {
    struct ActionSection: Sendable {
        var index: Int
        var actionSize: CGSize
        var actions: [Action]
    }

    struct Action: Sendable {
        var index: Int
        var animatedImage: AnimatedImage
    }

    var file: File

    var body: some View {
        AsyncContentView {
            try await loadActionSections(from: file)
        } content: { sections in
            ScrollView {
                ForEach(sections, id: \.index) { section in
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: section.actionSize.width), spacing: 16)], spacing: 32) {
                        ForEach(section.actions, id: \.index) { action in
                            AnimatedImageView(animatedImage: action.animatedImage)
                                .frame(width: section.actionSize.width, height: section.actionSize.height)
                                .contextMenu {
                                    AnimatedImageShareLink(
                                        animatedImage: action.animatedImage,
                                        filename: String(format: "%@.%03d", file.name, action.index)
                                    )
                                }
                        }
                    }
                    .padding(32)
                }
            }
        }
    }

    @concurrent
    private func loadActionSections(from file: File) async throws -> [ActionSection] {
        let actData = try file.contents()

        let sprData: Data
        switch file.node {
        case .regularFile(let url):
            let sprURL = url.deletingPathExtension().appendingPathExtension("spr")
            sprData = try Data(contentsOf: sprURL)
        case .grfArchiveNode(let grfArchive, let node) where !node.isDirectory:
            let sprPath = node.path.replacingExtension("spr")
            sprData = try grfArchive.contentsOfEntryNode(at: sprPath)
        default:
            throw FileError.fileIsDirectory
        }

        let act = try ACT(data: actData)
        let spr = try SPR(data: sprData)

        let sprite = SpriteResource(act: act, spr: spr)
        let renderer = SpriteAnimationRenderer()

        var animatedImages: [AnimatedImage] = []
        for actionIndex in 0..<act.actions.count {
            let animation = await renderer.render(sprite: sprite, actionIndex: actionIndex)
            let animatedImage = AnimatedImage(animation: animation)
            animatedImages.append(animatedImage)
        }

        if animatedImages.count % 8 != 0 {
            let minimumSize = CGSize(width: 80, height: 80)
            let size = animatedImages.reduce(minimumSize) { size, animatedImage in
                CGSize(
                    width: max(size.width, animatedImage.frameWidth),
                    height: max(size.height, animatedImage.frameHeight)
                )
            }
            let actions = animatedImages.enumerated().map { (index, animatedImage) in
                Action(index: index, animatedImage: animatedImage)
            }
            let actionSection = ActionSection(index: 0, actionSize: size, actions: actions)
            return [actionSection]
        } else {
            let sectionCount = animatedImages.count / 8
            let actionSections = (0..<sectionCount).map { sectionIndex in
                let startIndex = sectionIndex * 8
                let endIndex = (sectionIndex + 1) * 8
                let animatedImages = Array(animatedImages[startIndex..<endIndex])
                let minimumSize = CGSize(width: 80, height: 80)
                let size = animatedImages.reduce(minimumSize) { size, animatedImage in
                    CGSize(
                        width: max(size.width, animatedImage.frameWidth),
                        height: max(size.height, animatedImage.frameHeight)
                    )
                }
                let actions = animatedImages.enumerated().map { (index, animatedImage) in
                    Action(index: startIndex + index, animatedImage: animatedImage)
                }
                let actionSection = ActionSection(index: sectionIndex, actionSize: size, actions: actions)
                return actionSection
            }
            return actionSections
        }
    }
}

#Preview {
    AsyncContentView {
        try await File.previewACT()
    } content: { file in
        ACTFilePreviewView(file: file)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
