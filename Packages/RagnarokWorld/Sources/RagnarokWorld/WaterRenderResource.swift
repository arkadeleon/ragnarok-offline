//
//  WaterRenderResource.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2026/3/23.
//

import Metal
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokShaders
import simd

public class WaterRenderResource {
    let vertexCount: Int
    let vertexBuffer: (any MTLBuffer)?
    let worldCenter: SIMD3<Float>

    let textures: [any MTLTexture]

    var waveSpeed: Float
    var waveHeight: Float
    var wavePitch: Float
    var waterLevel: Float
    var waterAnimationSpeed: Float
    var waterOpacity: Float

    var light: WorldLight

    private var currentTick: Int = 0
    private var wavePhase: Float = 0

    public private(set) var waterOffset: Float = -180
    public private(set) var currentTextureIndex: Int = 0

    var currentTexture: (any MTLTexture)? {
        guard !textures.isEmpty else {
            return nil
        }
        return textures[currentTextureIndex]
    }

    public init(
        device: any MTLDevice,
        asset: WaterRenderAsset,
        light: WorldLight,
        textureCache: MetalTextureCache? = nil
    ) {
        let textureCache = textureCache ?? MetalTextureCache(device: device)

        let vertices = asset.mesh.vertices
        vertexCount = vertices.count
        if vertexCount > 0 {
            var minimum = SIMD3<Float>(repeating: .greatestFiniteMagnitude)
            var maximum = SIMD3<Float>(repeating: -.greatestFiniteMagnitude)
            for vertex in vertices {
                minimum = simd_min(minimum, vertex.position)
                maximum = simd_max(maximum, vertex.position)
            }
            worldCenter = (minimum + maximum) / 2
            vertexBuffer = device.makeBuffer(
                bytes: vertices,
                length: vertices.count * MemoryLayout<WaterVertex>.stride,
                options: []
            )
        } else {
            worldCenter = .zero
            vertexBuffer = nil
        }

        let waterType = asset.parameters.type
        textures = asset.textureImages.enumerated().compactMap { index, image in
            textureCache.texture(
                forName: String(format: "water/water%d%02d", waterType, index),
                image: image,
                mipmapped: true
            )
        }

        waveHeight = asset.parameters.waveHeight / 5
        waveSpeed = asset.parameters.waveSpeed
        wavePitch = asset.parameters.wavePitch
        waterLevel = -asset.parameters.level / 5
        waterAnimationSpeed = max(Float(asset.parameters.animationSpeed), 1)
        waterOpacity = asset.parameters.opacity

        self.light = light
    }

    public func tick() {
        guard vertexCount > 0 else {
            return
        }

        currentTick += 1
        wavePhase = (wavePhase + waveSpeed).truncatingRemainder(dividingBy: 360)
        waterOffset = wavePhase - 180

        if !textures.isEmpty {
            currentTextureIndex = Int(Double(currentTick) / Double(waterAnimationSpeed)) % textures.count
        }
    }
}
