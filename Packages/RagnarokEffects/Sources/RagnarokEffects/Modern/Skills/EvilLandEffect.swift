//
//  EvilLandEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Terrain-conforming scrolling demonic ground grid (`ef_evilland`).
@MainActor
public final class EvilLandEffect: ParticleEffect {
    private var gridSize: Int = 1
    private var uvOffsetV: Float = 0.0
    private let baseTexturePath = "effect\\EVILLAND\\demonground.tga"
    private let alphaTexturePath = "effect\\EVILLAND\\demonground_alpha_translucent.tga"

    public override func open(context: EffectTickContext) {
        gridSize = max(1, effectLevel)
        uvOffsetV = 0.0
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        uvOffsetV += 0.001
        if uvOffsetV >= 1.0 {
            uvOffsetV -= 1.0
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        let texture = assets?.texture(atPath: baseTexturePath)
            ?? assets?.texture(atPath: alphaTexturePath)
        if assets != nil && texture == nil {
            return
        }
        let renderState = EffectPrimitiveRenderState(
            srcBlend: .sourceAlpha,
            dstBlend: .oneMinusSourceAlpha,
            depthTest: true,
            depthWrite: false
        )

        let cellSize = EffectSpace.worldToEffectScale
        let halfSpan = Float(gridSize) * cellSize * 0.5
        let invGrid = 1.0 / Float(gridSize)
        let color = SIMD4<Float>(1.0, 1.0, 1.0, 0.85)
        let liftY: Float = -0.5

        for row in 0..<gridSize {
            let z0 = position.z - halfSpan + Float(row) * cellSize
            let z1 = z0 + cellSize
            let v0 = Float(row) * invGrid + uvOffsetV
            let v1 = Float(row + 1) * invGrid + uvOffsetV

            for col in 0..<gridSize {
                let x0 = position.x - halfSpan + Float(col) * cellSize
                let x1 = x0 + cellSize
                let u0 = Float(col) * invGrid
                let u1 = Float(col + 1) * invGrid

                let p0 = SIMD3<Float>(x0, world.terrainHeight(atEffectX: x0, effectZ: z0) + liftY, z0)
                let p1 = SIMD3<Float>(x1, world.terrainHeight(atEffectX: x1, effectZ: z0) + liftY, z0)
                let p2 = SIMD3<Float>(x1, world.terrainHeight(atEffectX: x1, effectZ: z1) + liftY, z1)
                let p3 = SIMD3<Float>(x0, world.terrainHeight(atEffectX: x0, effectZ: z1) + liftY, z1)

                collector.appendEffectQuad(
                    p0: p0,
                    p1: p1,
                    p2: p2,
                    p3: p3,
                    uv0: SIMD2<Float>(u0, v0),
                    uv1: SIMD2<Float>(u1, v0),
                    uv2: SIMD2<Float>(u1, v1),
                    uv3: SIMD2<Float>(u0, v1),
                    color0: color,
                    color1: color,
                    color2: color,
                    color3: color,
                    texture: texture,
                    renderState: renderState,
                    effectCenter: position
                )
            }
        }
    }
}
