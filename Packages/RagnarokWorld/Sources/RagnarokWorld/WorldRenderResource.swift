//
//  WorldRenderResource.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2026/7/14.
//

import Metal
import RagnarokRenderAssets
import RagnarokRendering

public class WorldRenderResource {
    let groundResource: GroundRenderResource
    let waterResource: WaterRenderResource
    let modelResources: [RSMModelRenderResource]

    public var hasWater: Bool {
        waterResource.vertexCount > 0
    }

    public init(
        device: any MTLDevice,
        asset: WorldAsset,
        textureCache: MetalTextureCache? = nil
    ) {
        let textureCache = textureCache ?? MetalTextureCache(device: device)

        groundResource = GroundRenderResource(
            device: device,
            asset: asset.ground,
            light: asset.light,
            textureCache: textureCache
        )
        waterResource = WaterRenderResource(
            device: device,
            asset: asset.water,
            light: asset.light,
            textureCache: textureCache
        )
        modelResources = asset.modelGroups.map { modelGroup in
            let geometry = RSMModelGeometry(
                device: device,
                asset: modelGroup.prototype,
                textureCache: textureCache
            )
            return RSMModelRenderResource(
                device: device,
                geometry: geometry,
                instances: modelGroup.instances,
                light: asset.light
            )
        }
    }

    public func tick() {
        waterResource.tick()
        for modelResource in modelResources {
            modelResource.tick()
        }
    }
}
