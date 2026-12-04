//
//  WorldRenderer.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2026/7/14.
//

import Foundation
import Metal
import RagnarokRendering
import simd

public final class WorldRenderer {
    public enum RenderPayload {
        case ground(resource: GroundRenderResource, fog: Fog)
        case models(resources: [RSMModelRenderResource], fog: Fog)
        case water(resource: WaterRenderResource, fog: Fog)
    }

    public let device: any MTLDevice

    private let groundRenderer: GroundRenderer
    private let waterRenderer: WaterRenderer
    private let modelRenderer: RSMModelRenderer

    public init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device

        groundRenderer = try GroundRenderer(device: device, configuration: configuration)
        waterRenderer = try WaterRenderer(device: device, configuration: configuration)
        modelRenderer = try RSMModelRenderer(device: device, configuration: configuration)
    }

    public func render(
        payload: WorldRenderer.RenderPayload,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        switch payload {
        case .ground(let resource, let fog):
            groundRenderer.render(
                resource: resource,
                fog: fog,
                modelMatrix: modelMatrix,
                camera: camera,
                renderCommandEncoder: renderCommandEncoder
            )
        case .models(let resources, let fog):
            modelRenderer.render(
                resources: resources,
                fog: fog,
                modelMatrix: modelMatrix,
                camera: camera,
                renderCommandEncoder: renderCommandEncoder
            )
        case .water(let resource, let fog):
            waterRenderer.render(
                resource: resource,
                fog: fog,
                modelMatrix: modelMatrix,
                camera: camera,
                renderCommandEncoder: renderCommandEncoder
            )
        }
    }

    public func renderWaterDepth(
        resource: WaterRenderResource,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        waterRenderer.renderDepth(
            resource: resource,
            modelMatrix: modelMatrix,
            camera: camera,
            renderCommandEncoder: renderCommandEncoder
        )
    }

    public func renderWater(
        resource: WaterRenderResource,
        fog: Fog,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        waterRenderer.render(
            resource: resource,
            fog: fog,
            modelMatrix: modelMatrix,
            camera: camera,
            renderCommandEncoder: renderCommandEncoder
        )
    }
}

extension RenderQueue {
    public func submit(
        world resource: WorldRenderResource,
        fog: Fog,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        includeWater: Bool = true,
        transform: (WorldRenderer.RenderPayload) -> Payload
    ) {
        submit(
            bucket: .opaque,
            modelMatrix: modelMatrix,
            payload: transform(.ground(resource: resource.groundResource, fog: fog))
        )

        submit(
            bucket: .opaque,
            modelMatrix: modelMatrix,
            payload: transform(.models(resources: resource.modelResources, fog: fog))
        )

        if includeWater, resource.hasWater {
            submit(
                bucket: .translucent,
                worldCenter: resource.waterResource.worldCenter,
                modelMatrix: modelMatrix,
                payload: transform(.water(resource: resource.waterResource, fog: fog))
            )
        }
    }
}

extension RenderQueue where Payload == WorldRenderer.RenderPayload {
    public func submit(
        world resource: WorldRenderResource,
        fog: Fog,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        includeWater: Bool = true
    ) {
        submit(world: resource, fog: fog, modelMatrix: modelMatrix, includeWater: includeWater) { $0 }
    }
}
