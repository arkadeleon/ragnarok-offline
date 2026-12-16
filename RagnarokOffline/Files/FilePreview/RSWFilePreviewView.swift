//
//  RSWFilePreviewView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/4/25.
//

import RagnarokCore
import RagnarokFileFormats
import RagnarokReality
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import SwiftUI

struct RSWFilePreviewView: View {
    var file: File
    var resourceManager: ResourceManager

    private enum ViewMode {
        case world
        case tree
    }

    @State private var viewMode: ViewMode = .world

    var body: some View {
        Group {
            switch viewMode {
            case .world:
                RSWFileWorldView(file: file, resourceManager: resourceManager)
            case .tree:
                FileJSONViewer(file: file)
            }
        }
        .toolbar {
            Menu {
                Picker("View Mode", selection: $viewMode) {
                    Label("World", systemImage: "map")
                        .tag(ViewMode.world)
                    Label("Tree", systemImage: "list.bullet.indent")
                        .tag(ViewMode.tree)
                }
            } label: {
                Image(systemName: "ellipsis")
            }
        }
    }
}

#if os(visionOS)

import RealityKit

struct RSWFileWorldView: View {
    var file: File
    var resourceManager: ResourceManager

    private let progress = Progress()

    var body: some View {
        RealityView { content in
            if let entity = try? await loadWorldEntity() {
                content.add(entity)
            }
        } placeholder: {
            ProgressView(progress)
                .progressViewStyle(.circular)
        }
    }

    private func loadWorldEntity() async throws -> Entity {
        let worldAsset = try await loadWorldAsset(from: file, resourceManager: resourceManager, progress: progress)
        let worldEntity = try await Entity(from: worldAsset)

        let width = worldAsset.ground.width
        let height = worldAsset.ground.height
        let translation = simd_float4x4(translation: [-Float(width / 2), 0, Float(height / 2)])
        let rotation = simd_float4x4(rotationX: radians(90))
        let scaleFactor = 2 / Float(max(width, height)) / 5
        let scale = simd_float4x4(scale: [scaleFactor, scaleFactor, scaleFactor])

        worldEntity.transform.matrix = scale * rotation * translation

        let entity = Entity()
        entity.addChild(worldEntity)

        return entity
    }

    @concurrent
    private func loadWorldAsset(from file: File, resourceManager: ResourceManager, progress: Progress) async throws -> WorldAsset {
        let rswData = try file.contents()
        let rsw = try RSW(data: rswData)

        let gatData: Data
        let gndData: Data
        switch file.node {
        case .regularFile(let url):
            let gatURL = url.deletingPathExtension().appendingPathExtension("gat")
            gatData = try Data(contentsOf: gatURL)

            let gndURL = url.deletingPathExtension().appendingPathExtension("gnd")
            gndData = try Data(contentsOf: gndURL)
        case .grfArchiveNode(let grfArchive, let node) where !node.isDirectory:
            let gatPath = node.path.replacingExtension("gat")
            gatData = try grfArchive.contentsOfEntryNode(at: gatPath)

            let gndPath = node.path.replacingExtension("gnd")
            gndData = try grfArchive.contentsOfEntryNode(at: gndPath)
        default:
            throw FileError.fileIsDirectory
        }

        let gat = try GAT(data: gatData)
        let gnd = try GND(data: gndData)

        let world = WorldResource(gat: gat, gnd: gnd, rsw: rsw)
        let worldAssetLoader = WorldAssetLoader()
        let worldAsset = try await worldAssetLoader.load(world: world, resourceManager: resourceManager, progress: progress)
        return worldAsset
    }
}

#else

import Metal

struct RSWFileWorldView: View {
    var file: File
    var resourceManager: ResourceManager

    private let progress = Progress()

    @State private var dragStartOffset: CGPoint?
    @State private var magnification: CGFloat = 1

    var body: some View {
        AsyncContentView {
            try await loadRSWRenderer()
        } content: { renderer in
            MetalViewContainer(renderer: renderer)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            let startOffset = dragStartOffset ?? renderer.camera.panOffset
                            dragStartOffset = startOffset
                            let offset = CGPoint(
                                x: startOffset.x + value.translation.width,
                                y: startOffset.y + value.translation.height
                            )
                            renderer.camera.pan(offset: offset)
                        }
                        .onEnded { _ in
                            dragStartOffset = nil
                        }
                )
                .simultaneousGesture(
                    MagnifyGesture()
                        .onChanged { value in
                            renderer.camera.zoom(magnification: magnification * value.magnification)
                        }
                        .onEnded { value in
                            magnification *= value.magnification
                        }
                )
        } placeholder: {
            ProgressView(progress)
                .progressViewStyle(.circular)
        }
    }

    private func loadRSWRenderer() async throws -> RSWFilePreviewRenderer {
        let worldAsset = try await loadWorldAsset(from: file, resourceManager: resourceManager, progress: progress)

        let device = MTLCreateSystemDefaultDevice()!
        let renderer = try RSWFilePreviewRenderer(device: device, configuration: .default, worldAsset: worldAsset)
        return renderer
    }

    @concurrent
    private func loadWorldAsset(from file: File, resourceManager: ResourceManager, progress: Progress) async throws -> WorldAsset {
        let rswData = try file.contents()
        let rsw = try RSW(data: rswData)

        let gatData: Data
        let gndData: Data
        switch file.node {
        case .regularFile(let url):
            let gatURL = url.deletingPathExtension().appendingPathExtension("gat")
            gatData = try Data(contentsOf: gatURL)

            let gndURL = url.deletingPathExtension().appendingPathExtension("gnd")
            gndData = try Data(contentsOf: gndURL)
        case .grfArchiveNode(let grfArchive, let node) where !node.isDirectory:
            let gatPath = node.path.replacingExtension("gat")
            gatData = try grfArchive.contentsOfEntryNode(at: gatPath)

            let gndPath = node.path.replacingExtension("gnd")
            gndData = try grfArchive.contentsOfEntryNode(at: gndPath)
        default:
            throw FileError.fileIsDirectory
        }

        let gat = try GAT(data: gatData)
        let gnd = try GND(data: gndData)

        let world = WorldResource(gat: gat, gnd: gnd, rsw: rsw)
        let worldAssetLoader = WorldAssetLoader()
        let worldAsset = try await worldAssetLoader.load(world: world, resourceManager: resourceManager, progress: progress)
        return worldAsset
    }
}

#endif

#Preview {
    AsyncContentView {
        try await File.previewRSW()
    } content: { file in
        RSWFilePreviewView(file: file, resourceManager: .previewing)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
