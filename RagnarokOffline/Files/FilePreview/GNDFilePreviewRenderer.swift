//
//  GNDFilePreviewRenderer.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/5/16.
//

import Foundation
import Metal
import RagnarokCore
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokWorld
import simd

class GNDFilePreviewRenderer: Renderer {
    let device: any MTLDevice
    let configuration: RenderConfiguration

    private let groundRenderer: GroundRenderer
    private let groundResource: GroundRenderResource
    private let groundWidth: Int
    private let groundHeight: Int
    private let fog: Fog

    let camera: OrbitalCamera

    init(device: any MTLDevice, configuration: RenderConfiguration, asset: GroundRenderAsset) throws {
        self.device = device
        self.configuration = configuration

        groundRenderer = try GroundRenderer(device: device, configuration: configuration)
        groundResource = GroundRenderResource(device: device, asset: asset, light: .preview)
        groundWidth = asset.width
        groundHeight = asset.height
        fog = Fog()

        let defaultDistance = -asset.altitude / 5 + 200
        camera = OrbitalCamera(distance: defaultDistance)
        camera.elevation = .pi / 2
        camera.minimumDistance = defaultDistance - 190
        camera.maximumDistance = defaultDistance + 200
        camera.farZ = 500
    }

    func makeCamera(atTime time: TimeInterval, viewport: MTLViewport) -> RenderCamera {
        camera.update(atTime: time)
        camera.update(size: viewport.size)

        return RenderCamera(
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix,
            azimuth: camera.azimuth,
            elevation: camera.elevation
        )
    }

    func render(frame: RenderFrame) {
        let renderPassDescriptor = frame.renderPassDescriptor
        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        renderPassDescriptor.colorAttachments[0].storeAction = .store
        renderPassDescriptor.depthAttachment.clearDepth = configuration.clearDepth

        guard let renderCommandEncoder = frame.commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }

        let modelMatrix = matrix_translate(
            matrix_identity_float4x4,
            [-Float(groundWidth / 2), 0, Float(groundHeight / 2)]
        )

        for view in frame.views {
            renderCommandEncoder.setViewport(view.viewport)

            groundRenderer.render(
                resource: groundResource,
                fog: fog,
                modelMatrix: modelMatrix,
                camera: view.camera,
                renderCommandEncoder: renderCommandEncoder
            )
        }

        renderCommandEncoder.endEncoding()
    }
}
