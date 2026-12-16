//
//  RSMFilePreviewView.swift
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
import simd
import SwiftUI

struct RSMFilePreviewView: View {
    var file: File
    var resourceManager: ResourceManager

    private enum ViewMode {
        case model
        case tree
    }

    @State private var viewMode: ViewMode = .model

    var body: some View {
        Group {
            switch viewMode {
            case .model:
                RSMFileModelView(file: file, resourceManager: resourceManager)
            case .tree:
                FileJSONViewer(file: file)
            }
        }
        .toolbar {
            Menu {
                Picker("View Mode", selection: $viewMode) {
                    Label("Model", systemImage: "cube")
                        .tag(ViewMode.model)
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

struct RSMFileModelView: View {
    var file: File
    var resourceManager: ResourceManager

    private let progress = Progress()

    var body: some View {
        RealityView { content in
            if let entity = try? await loadModelEntity() {
                content.add(entity)
            }
        } placeholder: {
            ProgressView(progress)
                .progressViewStyle(.circular)
        }
    }

    private func loadModelEntity() async throws -> Entity {
        let rsm = try await loadRSM(from: file)

        let instance = RSMModelInstance(
            position: .zero,
            rotation: .zero,
            scale: [0.25, 0.25, 0.25] / 5,
            worldTransform: matrix_rotate(matrix_identity_float4x4, radians(-180), [1, 0, 0])
        )

        var textureNames: Set<String> = []
        for node in rsm.nodes {
            textureNames.formUnion(node.textures)
        }

        progress.totalUnitCount = Int64(textureNames.count)
        progress.completedUnitCount = 0

        let textureImages = await resourceManager.textureImages(forNames: textureNames) { _, _ in
            progress.completedUnitCount += 1
        }

        let modelAsset = RSMModelRenderAsset(
            name: file.name,
            rsm: rsm,
            instance: instance,
            textureImages: textureImages
        )
        let modelEntity = try await Entity(from: modelAsset)
        modelEntity.orientation = simd_quatf(angle: radians(-180), axis: [1, 0, 0])
        modelEntity.scale *= instance.scale
        return modelEntity
    }

    @concurrent
    private func loadRSM(from file: File) async throws -> RSM {
        let data = try file.contents()
        return try RSM(data: data)
    }
}

#else

import Metal

struct RSMFileModelView: View {
    var file: File
    var resourceManager: ResourceManager

    private let progress = Progress()

    @State private var magnification: CGFloat = 1

    var body: some View {
        AsyncContentView {
            try await loadRSMRenderer()
        } content: { renderer in
            MetalViewContainer(renderer: renderer)
                .gesture(
                    MagnifyGesture()
                        .onChanged { value in
                            renderer.camera.update(magnification: magnification * value.magnification, dragTranslation: .zero)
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

    private func loadRSMRenderer() async throws -> RSMFilePreviewRenderer {
        let rsm = try await loadRSM(from: file)

        let instance = RSMModelInstance(
            position: .zero,
            rotation: .zero,
            scale: [0.25, 0.25, 0.25],
            worldTransform: matrix_rotate(matrix_identity_float4x4, radians(-180), [1, 0, 0])
        )

        var textureNames: Set<String> = []
        for node in rsm.nodes {
            textureNames.formUnion(node.textures)
        }

        progress.totalUnitCount = Int64(textureNames.count)
        progress.completedUnitCount = 0

        let textureImages = await resourceManager.textureImages(forNames: textureNames) { _, _ in
            progress.completedUnitCount += 1
        }

        let modelAsset = RSMModelRenderAsset(
            name: file.name,
            rsm: rsm,
            instance: instance,
            textureImages: textureImages
        )

        let device = MTLCreateSystemDefaultDevice()!
        let renderer = try RSMFilePreviewRenderer(device: device, configuration: .default, asset: modelAsset)
        return renderer
    }

    @concurrent
    private func loadRSM(from file: File) async throws -> RSM {
        let data = try file.contents()
        return try RSM(data: data)
    }
}

#endif

#Preview {
    AsyncContentView {
        try await File.previewRSM()
    } content: { file in
        RSMFilePreviewView(file: file, resourceManager: .previewing)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
