//
//  MapSceneRenderer.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/3/22.
//

import Foundation
import Metal
import RagnarokCore
import RagnarokEffects
import RagnarokRendering
import RagnarokShaders
import RagnarokWorld
import simd

/// Draws the map.
///
/// The renderer owns the Metal objects and nothing else. What to draw arrives in a
/// `RenderQueue<RenderPayload>`, which is collected once per frame so every view of a
/// frame draws the same contents from its own camera.
final class MapSceneRenderer {
    enum RenderPayload {
        case world(WorldRenderer.RenderPayload)
        case sprite(SpriteRenderer.RenderPayload)
        case effect(EffectRenderer.RenderPayload)
        case tileSelector(TileSelectorRenderer.RenderPayload)
        case targetSelector(TargetSelectorRenderer.RenderPayload)
        case bar(BarRenderer.RenderPayload)
        case text(TextRenderer.RenderPayload)
        case combatText(CombatTextRenderer.RenderPayload)
    }

    private struct WaterPass {
        let resource: WaterRenderResource
        let fog: Fog
        let modelMatrix: simd_float4x4
    }

    let device: any MTLDevice
    let configuration: RenderConfiguration

    private let worldRenderer: WorldRenderer
    private let spriteRenderer: SpriteRenderer
    private let textRenderer: TextRenderer
    private let combatTextRenderer: CombatTextRenderer
    private let barRenderer: BarRenderer
    private let effectRenderer: EffectRenderer
    private let tileSelectorRenderer: TileSelectorRenderer
    private let targetSelectorRenderer: TargetSelectorRenderer

    private var waterDepthTexture: (any MTLTexture)?

    init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device
        self.configuration = configuration

        worldRenderer = try WorldRenderer(device: device, configuration: configuration)
        spriteRenderer = try SpriteRenderer(device: device, configuration: configuration)
        textRenderer = try TextRenderer(device: device, configuration: configuration)
        combatTextRenderer = try CombatTextRenderer(device: device, configuration: configuration)
        barRenderer = try BarRenderer(device: device, configuration: configuration)
        effectRenderer = try EffectRenderer(device: device, configuration: configuration)
        tileSelectorRenderer = try TileSelectorRenderer(device: device, configuration: configuration)
        targetSelectorRenderer = try TargetSelectorRenderer(device: device, configuration: configuration)
    }

    func render(frame: RenderFrame, queue: RenderQueue<RenderPayload>) {
        let waterPass = findWaterPass(in: queue)
        let activeWaterDepthTexture = renderWaterDepthIfNeeded(frame: frame, waterPass: waterPass)

        let renderPassDescriptor = frame.renderPassDescriptor
        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        renderPassDescriptor.colorAttachments[0].storeAction = .store
        renderPassDescriptor.depthAttachment.loadAction = .clear
        renderPassDescriptor.depthAttachment.storeAction = .dontCare
        renderPassDescriptor.depthAttachment.clearDepth = configuration.clearDepth

        guard let renderCommandEncoder = frame.commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }

        for view in frame.views {
            renderCommandEncoder.setViewport(view.viewport)

            renderQueue(
                queue,
                viewport: view.viewport,
                camera: view.camera,
                waterPass: waterPass,
                waterDepthTexture: activeWaterDepthTexture,
                renderCommandEncoder: renderCommandEncoder
            )
        }

        renderCommandEncoder.endEncoding()
    }

    private func findWaterPass(in queue: RenderQueue<RenderPayload>) -> WaterPass? {
        for item in queue.items(in: .translucent) {
            if case .world(.water(let resource, let fog)) = item.payload {
                return WaterPass(resource: resource, fog: fog, modelMatrix: item.modelMatrix)
            }
        }
        return nil
    }

    private func renderWaterDepthIfNeeded(frame: RenderFrame, waterPass: WaterPass?) -> (any MTLTexture)? {
        let rasterizationRateMap = frame.renderPassDescriptor.rasterizationRateMap
        guard let waterPass,
              let targetDepthTexture = frame.renderPassDescriptor.depthAttachment.texture,
              let depthTexture = ensureWaterDepthTexture(matching: targetDepthTexture, rasterizationRateMap: rasterizationRateMap) else {
            return nil
        }

        // Rasterize water depth in logical screen space (without foveation) so
        // `waterDepthTexture.read(uint2(in.position.xy))` aligns 1:1 with fragment coordinates.
        let waterDepthPassDescriptor = MTLRenderPassDescriptor()
        waterDepthPassDescriptor.depthAttachment.texture = depthTexture
        waterDepthPassDescriptor.depthAttachment.loadAction = .clear
        waterDepthPassDescriptor.depthAttachment.storeAction = .store
        waterDepthPassDescriptor.depthAttachment.clearDepth = configuration.clearDepth

        guard let waterDepthEncoder = frame.commandBuffer.makeRenderCommandEncoder(descriptor: waterDepthPassDescriptor) else {
            return nil
        }

        for view in frame.views {
            waterDepthEncoder.setViewport(view.viewport)
            worldRenderer.renderWaterDepth(
                resource: waterPass.resource,
                modelMatrix: waterPass.modelMatrix,
                camera: view.camera,
                renderCommandEncoder: waterDepthEncoder
            )
        }

        waterDepthEncoder.endEncoding()
        return depthTexture
    }

    private func ensureWaterDepthTexture(
        matching depthTexture: any MTLTexture,
        rasterizationRateMap: (any MTLRasterizationRateMap)?
    ) -> (any MTLTexture)? {
        let width = rasterizationRateMap?.screenSize.width ?? depthTexture.width
        let height = rasterizationRateMap?.screenSize.height ?? depthTexture.height

        if let waterDepthTexture,
           waterDepthTexture.width == width,
           waterDepthTexture.height == height,
           waterDepthTexture.pixelFormat == configuration.depthStencilPixelFormat {
            return waterDepthTexture
        }

        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: configuration.depthStencilPixelFormat,
            width: width,
            height: height,
            mipmapped: false
        )
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private

        waterDepthTexture = device.makeTexture(descriptor: descriptor)
        return waterDepthTexture
    }

    private func renderQueue(
        _ queue: RenderQueue<RenderPayload>,
        viewport: MTLViewport,
        camera: RenderCamera,
        waterPass: WaterPass?,
        waterDepthTexture: (any MTLTexture)?,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        queue.sort(camera: camera)

        flush(
            queue: queue,
            bucket: .opaque,
            viewport: viewport,
            camera: camera,
            renderCommandEncoder: renderCommandEncoder
        )

        flush(
            queue: queue,
            bucket: .groundDecal,
            viewport: viewport,
            camera: camera,
            renderCommandEncoder: renderCommandEncoder
        )

        if let waterDepthTexture, let waterPass {
            // Stage 1: fragments strictly behind the water surface
            flush(
                queue: queue,
                bucket: .translucent,
                viewport: viewport,
                camera: camera,
                waterClipMode: 1,
                waterDepthTexture: waterDepthTexture,
                translucentPass: .behindWater,
                skipsWater: true,
                renderCommandEncoder: renderCommandEncoder
            )

            // Stage 2: water surface
            worldRenderer.renderWater(
                resource: waterPass.resource,
                fog: waterPass.fog,
                modelMatrix: waterPass.modelMatrix,
                camera: camera,
                renderCommandEncoder: renderCommandEncoder
            )

            // Stage 3: fragments in front of (or outside) the water surface, plus effects
            flush(
                queue: queue,
                bucket: .translucent,
                viewport: viewport,
                camera: camera,
                waterClipMode: 2,
                waterDepthTexture: waterDepthTexture,
                translucentPass: .inFrontOfWater,
                skipsWater: true,
                renderCommandEncoder: renderCommandEncoder
            )
        } else {
            flush(
                queue: queue,
                bucket: .translucent,
                viewport: viewport,
                camera: camera,
                renderCommandEncoder: renderCommandEncoder
            )
        }

        flush(
            queue: queue,
            bucket: .overlay,
            viewport: viewport,
            camera: camera,
            renderCommandEncoder: renderCommandEncoder
        )
    }

    private func flush(
        queue: RenderQueue<RenderPayload>,
        bucket: RenderPassBucket,
        viewport: MTLViewport,
        camera: RenderCamera,
        waterClipMode: Int32 = 0,
        waterDepthTexture: (any MTLTexture)? = nil,
        translucentPass: RenderTranslucentPasses? = nil,
        skipsWater: Bool = false,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        for item in queue.items(in: bucket) {
            if let translucentPass, !item.translucentPasses.contains(translucentPass) {
                continue
            }

            switch item.payload {
            case .world(.water) where skipsWater:
                continue
            case .world(let payload):
                worldRenderer.render(
                    payload: payload,
                    modelMatrix: item.modelMatrix,
                    camera: camera,
                    renderCommandEncoder: renderCommandEncoder
                )
            case .sprite(let payload):
                spriteRenderer.render(
                    payload: payload,
                    modelMatrix: item.modelMatrix,
                    viewport: viewport,
                    camera: camera,
                    waterClipMode: waterClipMode,
                    waterDepthTexture: waterDepthTexture,
                    renderCommandEncoder: renderCommandEncoder
                )
            case .effect(let payload):
                effectRenderer.render(
                    payload: payload,
                    modelMatrix: item.modelMatrix,
                    viewport: viewport,
                    camera: camera,
                    renderCommandEncoder: renderCommandEncoder
                )
            case .tileSelector(let payload):
                tileSelectorRenderer.render(
                    payload: payload,
                    modelMatrix: item.modelMatrix,
                    camera: camera,
                    renderCommandEncoder: renderCommandEncoder
                )
            case .targetSelector(let payload):
                targetSelectorRenderer.render(
                    payload: payload,
                    modelMatrix: item.modelMatrix,
                    camera: camera,
                    renderCommandEncoder: renderCommandEncoder
                )
            case .bar(let payload):
                barRenderer.render(
                    payload: payload,
                    modelMatrix: item.modelMatrix,
                    camera: camera,
                    renderCommandEncoder: renderCommandEncoder
                )
            case .text(let payload):
                textRenderer.render(
                    payload: payload,
                    modelMatrix: item.modelMatrix,
                    camera: camera,
                    renderCommandEncoder: renderCommandEncoder
                )
            case .combatText(let payload):
                combatTextRenderer.render(
                    payload: payload,
                    modelMatrix: item.modelMatrix,
                    camera: camera,
                    renderCommandEncoder: renderCommandEncoder
                )
            }
        }
    }
}
