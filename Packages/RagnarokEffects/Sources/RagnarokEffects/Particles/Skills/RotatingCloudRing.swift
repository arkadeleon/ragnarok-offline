//
//  RotatingCloudRing.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Shared 21-segment swirling cloud ribbon ring used by `RotateLineEffect`, `RotateBgEffect`, and `StormKickEffect`.
struct RotatingCloudRing {
    var angleDegrees: Float
    var tiltDegrees: Float
    var spreadDegrees: Float
    var scale: Float
    var height: Float
    var ribbonHeight: Float
    var alpha: Int
    var red: UInt8
    var green: UInt8
    var blue: UInt8
    var destinationBlend: Int32
    var elapsedFrames: Int = 0

    mutating func advance() {
        elapsedFrames += 1
        angleDegrees = Float((Int(angleDegrees) + 5) % 360)
        spreadDegrees = min(spreadDegrees + 3.0, 180.0)
        if elapsedFrames <= 12 {
            alpha = min(alpha + 1, 255)
        } else {
            scale += 0.1
            if elapsedFrames > 50 {
                alpha = max(alpha - 1, 0)
            }
        }
    }

    @MainActor
    func render(
        at origin: SIMD3<Float>,
        into collector: inout EffectPrimitiveBatchCollector,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard alpha > 0 else {
            return
        }

        let texture = assets?.texture(atPath: "effect\\cloud11.tga")
        if assets != nil && texture == nil {
            return
        }
        let renderState = EffectPrimitiveRenderState(
            srcBlend: .sourceAlpha,
            dstBlend: EffectBlendFactor(d3dBlend: destinationBlend),
            depthTest: true,
            depthWrite: false
        )
        let color = SIMD4<Float>(
            Float(red) / 255.0,
            Float(green) / 255.0,
            Float(blue) / 255.0,
            Float(alpha) / 255.0
        )

        let segments = 21
        let stepDegrees = spreadDegrees / Float(segments)
        let tiltRadians = (tiltDegrees - 90.0) / 180.0 * EffectSpace.clientPi
        let tiltMatrix = EffectSpace.rotationX(radians: tiltRadians)
        let halfRibbon = ribbonHeight * 0.5

        for seg in 1...segments {
            let a0 = (angleDegrees + Float(seg - 1) * stepDegrees) / 180.0 * EffectSpace.clientPi
            let a1 = (angleDegrees + Float(seg) * stepDegrees) / 180.0 * EffectSpace.clientPi

            let local0Top = SIMD3<Float>(cosf(a0) * scale, -halfRibbon, sinf(a0) * scale)
            let local1Top = SIMD3<Float>(cosf(a1) * scale, -halfRibbon, sinf(a1) * scale)
            let local1Bot = SIMD3<Float>(cosf(a1) * scale, halfRibbon, sinf(a1) * scale)
            let local0Bot = SIMD3<Float>(cosf(a0) * scale, halfRibbon, sinf(a0) * scale)

            let baseOffset = SIMD3<Float>(origin.x, origin.y - height, origin.z)
            let p0 = baseOffset + EffectSpace.transformVector(local0Top, by: tiltMatrix)
            let p1 = baseOffset + EffectSpace.transformVector(local1Top, by: tiltMatrix)
            let p2 = baseOffset + EffectSpace.transformVector(local1Bot, by: tiltMatrix)
            let p3 = baseOffset + EffectSpace.transformVector(local0Bot, by: tiltMatrix)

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
