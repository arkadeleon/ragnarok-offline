//
//  SphereWindBand.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import Metal
import RagnarokRendering
import simd

struct SphereWindBand {
    var angleDegrees: Float
    var tiltDegrees: Float
    var scale: Float
    var yOffset: Float
    var ribbonRadius: Float
    var spreadDegrees: Float
    var spinSpeed: Float
    var alpha: Int
    var elapsedFrames: Int

    @MainActor
    func render(
        at origin: SIMD3<Float>,
        texture: (any MTLTexture)?,
        tint: (UInt8, UInt8, UInt8),
        into collector: inout EffectPrimitiveBatchCollector,
        world: any EffectWorldContext
    ) {
        guard alpha > 0 else {
            return
        }

        let renderState = EffectPrimitiveRenderState(
            srcBlend: .sourceAlpha,
            dstBlend: .one,
            depthTest: true,
            depthWrite: false
        )
        let color = SIMD4<Float>(
            Float(tint.0) / 255.0,
            Float(tint.1) / 255.0,
            Float(tint.2) / 255.0,
            Float(alpha) / 255.0
        )

        let cameraYawRadians = -(world.cameraYawDegrees / 180.0 * EffectSpace.clientPi)
        let tiltRadians = tiltDegrees / 180.0 * EffectSpace.clientPi
        let orientation = EffectSpace.rotationY(radians: cameraYawRadians) * EffectSpace.rotationX(radians: tiltRadians)

        let segments = 21
        let stepDegrees = spreadDegrees / Float(segments)
        let halfWidth = ribbonRadius * 0.5
        let center = SIMD3<Float>(origin.x, origin.y + yOffset, origin.z)

        for seg in 1...segments {
            let a0 = (angleDegrees + Float(seg - 1) * stepDegrees) / 180.0 * EffectSpace.clientPi
            let a1 = (angleDegrees + Float(seg) * stepDegrees) / 180.0 * EffectSpace.clientPi

            let local0Top = SIMD3<Float>(cosf(a0) * scale, -halfWidth, sinf(a0) * scale)
            let local1Top = SIMD3<Float>(cosf(a1) * scale, -halfWidth, sinf(a1) * scale)
            let local1Bot = SIMD3<Float>(cosf(a1) * scale, halfWidth, sinf(a1) * scale)
            let local0Bot = SIMD3<Float>(cosf(a0) * scale, halfWidth, sinf(a0) * scale)

            let p0 = center + EffectSpace.transformVector(local0Top, by: orientation)
            let p1 = center + EffectSpace.transformVector(local1Top, by: orientation)
            let p2 = center + EffectSpace.transformVector(local1Bot, by: orientation)
            let p3 = center + EffectSpace.transformVector(local0Bot, by: orientation)

            let u0 = Float(seg - 1) / Float(segments)
            let u1 = Float(seg) / Float(segments)

            collector.appendEffectQuad(
                p0: p0,
                p1: p1,
                p2: p2,
                p3: p3,
                uv0: SIMD2<Float>(u0, 0.0),
                uv1: SIMD2<Float>(u1, 0.0),
                uv2: SIMD2<Float>(u1, 1.0),
                uv3: SIMD2<Float>(u0, 1.0),
                color0: color,
                color1: color,
                color2: color,
                color3: color,
                texture: texture,
                renderState: renderState,
                effectCenter: origin
            )
        }
    }
}
