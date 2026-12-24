//
//  RSMRenderer.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2020/7/15.
//

import Foundation
import Metal
import RagnarokCore
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokWorld
import simd

public class RSMFilePreviewRenderer: Renderer {
    public let device: any MTLDevice
    public let configuration: RenderConfiguration

    let modelRenderer: RSMModelRenderer
    let modelResource: RSMModelRenderResource
    let modelBoundingBox: RSMModelBoundingBox
    let fog: Fog
    private var frameTimer: FrameTimer = .default

    public let camera: Camera

    public init(
        device: any MTLDevice,
        configuration: RenderConfiguration,
        asset: RSMModelRenderAsset,
        instance: RSMModelInstance
    ) throws {
        self.device = device
        self.configuration = configuration

        modelRenderer = try RSMModelRenderer(device: device, configuration: configuration)
        let geometry = RSMModelGeometry(device: device, asset: asset)
        modelResource = RSMModelRenderResource(device: device, geometry: geometry, instances: [instance], light: .preview)
        modelBoundingBox = asset.boundingBox
        fog = Fog()

        camera = Camera()
    }

    public func makeCamera(atTime time: TimeInterval, viewport: MTLViewport) -> RenderCamera {
        camera.update(size: viewport.size)

        return RenderCamera(
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix
        )
    }

    public func render(frame: RenderFrame) {
        let ticks = frameTimer.advance(atTime: frame.time)
        for _ in 0..<ticks {
            modelResource.tick()
        }

        let renderPassDescriptor = frame.renderPassDescriptor
        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        renderPassDescriptor.colorAttachments[0].storeAction = .store
        renderPassDescriptor.depthAttachment.clearDepth = configuration.clearDepth

        let scale = 2 / modelBoundingBox.range.max()

        var modelMatrix = matrix_identity_float4x4
        modelMatrix = matrix_scale(modelMatrix, [scale, scale, scale])
        modelMatrix = matrix_rotate(modelMatrix, radians(15), [1, 0, 0])
        modelMatrix = matrix_rotate(modelMatrix, Float(radians(frame.time.truncatingRemainder(dividingBy: 8) * 360 / 8)), [0, 1, 0])

        guard let renderCommandEncoder = frame.commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }

        for view in frame.views {
            renderCommandEncoder.setViewport(view.viewport)

            modelRenderer.render(
                resources: [modelResource],
                fog: fog,
                modelMatrix: modelMatrix,
                camera: view.camera,
                renderCommandEncoder: renderCommandEncoder
            )
        }

        renderCommandEncoder.endEncoding()
    }
}
