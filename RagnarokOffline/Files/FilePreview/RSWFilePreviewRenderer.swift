//
//  RSWFilePreviewRenderer.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2020/7/15.
//

import Foundation
import Metal
import RagnarokCore
import RagnarokRenderAssets
import RagnarokRendering
import simd

public class RSWFilePreviewRenderer: Renderer {
    public let device: any MTLDevice
    public let configuration: RenderConfiguration

    private let renderQueue = RenderQueue<WorldRenderer.RenderPayload>()
    private let worldRenderer: WorldRenderer
    private let worldResource: WorldRenderResource
    private let groundWidth: Int
    private let groundHeight: Int
    private let fog: Fog
    private var frameTimer: FrameTimer = .default

    public let camera: OrbitalCamera

    public init(
        device: any MTLDevice,
        configuration: RenderConfiguration,
        worldAsset: WorldAsset
    ) throws {
        self.device = device
        self.configuration = configuration

        worldRenderer = try WorldRenderer(device: device, configuration: configuration)
        worldResource = WorldRenderResource(device: device, asset: worldAsset)
        groundWidth = worldAsset.ground.width
        groundHeight = worldAsset.ground.height
        fog = Fog()

        let defaultDistance = -worldAsset.ground.altitude / 5 + 200
        camera = OrbitalCamera(distance: defaultDistance)
        camera.elevation = .pi / 2
        camera.minimumDistance = defaultDistance - 190
        camera.maximumDistance = defaultDistance + 200
        camera.farZ = 500
    }

    public func makeCamera(atTime time: TimeInterval, viewport: MTLViewport) -> RenderCamera {
        camera.update(atTime: time)
        camera.update(size: viewport.size)

        return RenderCamera(
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix,
            azimuth: camera.azimuth,
            elevation: camera.elevation
        )
    }

    public func render(frame: RenderFrame) {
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

        let ticks = frameTimer.advance(atTime: frame.time)
        for _ in 0..<ticks {
            worldResource.tick()
        }

        renderQueue.removeAll()
        worldRenderer.submit(
            resource: worldResource,
            fog: fog,
            modelMatrix: modelMatrix,
            includeWater: true,
            into: renderQueue,
            transform: { $0 }
        )

        for view in frame.views {
            renderCommandEncoder.setViewport(view.viewport)

            renderQueue.sort(camera: view.camera)

            for bucket in RenderPassBucket.allCases {
                for item in renderQueue.items(in: bucket) {
                    worldRenderer.render(
                        payload: item.payload,
                        camera: view.camera,
                        renderCommandEncoder: renderCommandEncoder
                    )
                }
            }
        }

        renderCommandEncoder.endEncoding()
    }
}
