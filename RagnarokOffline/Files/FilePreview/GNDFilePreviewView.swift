//
//  GNDFilePreviewView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/5/16.
//

import RagnarokCore
import RagnarokFileFormats
import RagnarokReality
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import SwiftUI

struct GNDFilePreviewView: View {
    var file: File
    var resourceManager: ResourceManager

    private enum ViewMode {
        case ground
        case tree
    }

    @State private var viewMode: ViewMode = .ground

    var body: some View {
        Group {
            switch viewMode {
            case .ground:
                GNDFileGroundView(file: file, resourceManager: resourceManager)
            case .tree:
                FileJSONViewer(file: file)
            }
        }
        .toolbar {
            Menu {
                Picker("View Mode", selection: $viewMode) {
                    Label("Ground", systemImage: "mountain.2")
                        .tag(ViewMode.ground)
                    Label("Tree", systemImage: "list.bullet.indent")
                        .tag(ViewMode.tree)
                }

                NavigationLink {
                    GNDFileLightmapView(file: file)
                } label: {
                    Label(String("Lightmap"), systemImage: "lightbulb")
                }

                NavigationLink {
                    GNDFileShadowmapView(file: file)
                } label: {
                    Label(String("Shadowmap"), systemImage: "circle.lefthalf.filled")
                }
            } label: {
                Image(systemName: "ellipsis")
            }
        }
    }
}

#if os(visionOS)

import RealityKit

struct GNDFileGroundView: View {
    var file: File
    var resourceManager: ResourceManager

    private let progress = Progress()

    var body: some View {
        RealityView { content in
            if let entity = try? await loadGroundEntity() {
                content.add(entity)
            }
        } placeholder: {
            ProgressView(progress)
                .progressViewStyle(.circular)
        }
    }

    private func loadGroundEntity() async throws -> Entity {
        let (gnd, gat) = try await loadGNDAndGAT(from: file)

        progress.totalUnitCount = Int64(gnd.textures.count)
        progress.completedUnitCount = 0

        let textureImages = await resourceManager.textureImages(forNames: gnd.textures) { _, _ in
            progress.completedUnitCount += 1
        }

        let groundAsset = GroundRenderAsset(
            gat: gat,
            gnd: gnd,
            textureImages: textureImages
        )
        let groundEntity = try await Entity(from: groundAsset)

        let translation = simd_float4x4(translation: [-Float(gat.width / 2), 0, Float(gat.height / 2)])
        let rotation = simd_float4x4(rotationX: radians(90))
        let scaleFactor = 2 / Float(max(gat.width, gat.height)) / 5
        let scale = simd_float4x4(scale: [scaleFactor, scaleFactor, scaleFactor])

        groundEntity.transform.matrix = scale * rotation * translation

        let entity = Entity()
        entity.addChild(groundEntity)

        return entity
    }

    @concurrent
    private func loadGNDAndGAT(from file: File) async throws -> (GND, GAT) {
        let gndData = try file.contents()
        let gnd = try GND(data: gndData)

        let gatData: Data
        switch file.node {
        case .regularFile(let url):
            let gatURL = url.deletingPathExtension().appendingPathExtension("gat")
            gatData = try Data(contentsOf: gatURL)
        case .grfArchiveNode(let grfArchive, let node) where !node.isDirectory:
            let gatPath = node.path.replacingExtension("gat")
            gatData = try grfArchive.contentsOfEntryNode(at: gatPath)
        default:
            throw FileError.fileIsDirectory
        }

        let gat = try GAT(data: gatData)
        return (gnd, gat)
    }
}

#else

import Metal

struct GNDFileGroundView: View {
    var file: File
    var resourceManager: ResourceManager

    private let progress = Progress()

    @State private var dragStartOffset: CGPoint?
    @State private var magnification: CGFloat = 1

    var body: some View {
        AsyncContentView {
            try await loadGNDRenderer()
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

    private func loadGNDRenderer() async throws -> GNDFilePreviewRenderer {
        let (gnd, gat) = try await loadGNDAndGAT(from: file)

        progress.totalUnitCount = Int64(gnd.textures.count)
        progress.completedUnitCount = 0

        let textureImages = await resourceManager.textureImages(forNames: gnd.textures) { _, _ in
            progress.completedUnitCount += 1
        }

        let device = MTLCreateSystemDefaultDevice()!
        let groundAsset = GroundRenderAsset(gat: gat, gnd: gnd, textureImages: textureImages)
        let renderer = try GNDFilePreviewRenderer(device: device, configuration: .default, asset: groundAsset)
        return renderer
    }

    @concurrent
    private func loadGNDAndGAT(from file: File) async throws -> (GND, GAT) {
        let gndData = try file.contents()
        let gnd = try GND(data: gndData)

        let gatData: Data
        switch file.node {
        case .regularFile(let url):
            let gatURL = url.deletingPathExtension().appendingPathExtension("gat")
            gatData = try Data(contentsOf: gatURL)
        case .grfArchiveNode(let grfArchive, let node) where !node.isDirectory:
            let gatPath = node.path.replacingExtension("gat")
            gatData = try grfArchive.contentsOfEntryNode(at: gatPath)
        default:
            throw FileError.fileIsDirectory
        }

        let gat = try GAT(data: gatData)
        return (gnd, gat)
    }
}

#endif

struct GNDFileLightmapView: View {
    var file: File

    var body: some View {
        AsyncContentView {
            try await loadGNDLightmapImage(from: file)
        } content: { image in
            Image(decorative: image, scale: 1)
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }

    @concurrent
    private func loadGNDLightmapImage(from file: File) async throws -> CGImage {
        let gndData = try file.contents()
        let gnd = try GND(data: gndData)

        guard let image = gnd.lightmapImage() else {
            throw FileError.imageGenerationFailed
        }

        return image
    }
}

struct GNDFileShadowmapView: View {
    var file: File

    var body: some View {
        AsyncContentView {
            try await loadGNDShadowmapImage(from: file)
        } content: { image in
            Image(decorative: image, scale: 1)
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }

    @concurrent
    private func loadGNDShadowmapImage(from file: File) async throws -> CGImage {
        let gndData = try file.contents()
        let gnd = try GND(data: gndData)

        guard let image = gnd.shadowmapImage() else {
            throw FileError.imageGenerationFailed
        }

        return image
    }
}

#Preview {
    AsyncContentView {
        try await File.previewGND()
    } content: { file in
        GNDFilePreviewView(file: file, resourceManager: .previewing)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
