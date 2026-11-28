//
//  SphereWindEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import Metal
import RagnarokRendering
import simd

/// Spherical multi-band swirling wind ribbons around an actor.
@MainActor
public final class SphereWindEffect: ParticleEffect {
    private var bands: [SphereWindBand] = []
    private var texturePath: String = "effect\\blue_ivy.bmp"
    private var tintColor: (UInt8, UInt8, UInt8) = (100, 100, 255)

    public override func open(context: EffectTickContext) {
        bands.removeAll()
        if effectID.rawValue == 394 {
            texturePath = "effect\\fire_ivy.bmp"
            tintColor = (255, 100, 100)
        } else {
            texturePath = "effect\\blue_ivy.bmp"
            tintColor = (100, 100, 255)
        }

        let startAngles = [0, 9, 18, 27, 36]
        for startAngle in startAngles {
            for ringIndex in 0..<4 {
                let band = SphereWindBand(
                    angleDegrees: Float((startAngle + ringIndex * 90) % 360),
                    tiltDegrees: Float(ringIndex * 45 + startAngle),
                    scale: 14.0,
                    yOffset: -14.0,
                    ribbonRadius: Float(Int.random(in: 0..<11)) * 0.2 + 4.0,
                    spreadDegrees: Float(Int.random(in: 0..<91) + 180),
                    spinSpeed: Float(Int.random(in: 0..<4) + 3),
                    alpha: 100,
                    elapsedFrames: 0
                )
                bands.append(band)
            }
        }
    }

    public override func close() {
        bands.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for index in bands.indices {
            bands[index].angleDegrees = (bands[index].angleDegrees + bands[index].spinSpeed).truncatingRemainder(dividingBy: 360.0)
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        let texture = assets?.texture(atPath: texturePath)
        if assets != nil && texture == nil {
            return
        }
        for band in bands {
            band.render(
                at: position,
                texture: texture,
                tint: tintColor,
                into: &collector,
                world: world
            )
        }
    }
}

/// Expanding pink spherical wind ribbon burst with fade-in and fade-out.
@MainActor
public final class SphereWind2Effect: ParticleEffect {
    private var bands: [SphereWindBand] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 200
        bands.removeAll()
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\EF_Blessing.wav"))

        let startAngles = [0, 9, 18, 27, 36]
        for startAngle in startAngles {
            for ringIndex in 0..<4 {
                let band = SphereWindBand(
                    angleDegrees: Float((startAngle + ringIndex * 90) % 360),
                    tiltDegrees: Float(ringIndex * 45 + startAngle),
                    scale: 5.0,
                    yOffset: -10.0,
                    ribbonRadius: Float(Int.random(in: 0..<11)) * 0.2 + 2.0,
                    spreadDegrees: Float(Int.random(in: 0..<91) + 180),
                    spinSpeed: Float(Int.random(in: 0..<4) + 3),
                    alpha: 0,
                    elapsedFrames: -Int.random(in: 0..<20)
                )
                bands.append(band)
            }
        }
    }

    public override func close() {
        bands.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for index in bands.indices {
            bands[index].elapsedFrames += 1
            guard bands[index].elapsedFrames >= 0 else {
                continue
            }
            bands[index].scale *= 1.01
            bands[index].angleDegrees = (bands[index].angleDegrees + 1.0).truncatingRemainder(dividingBy: 360.0)
            if bands[index].elapsedFrames <= 25 {
                bands[index].alpha = min(bands[index].alpha + 2, 255)
            } else if bands[index].elapsedFrames > 70 {
                bands[index].alpha = max(bands[index].alpha - 2, 0)
            }
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        let texture = assets?.texture(atPath: "effect\\fire_ivy.bmp")
        if assets != nil && texture == nil {
            return
        }
        for band in bands where band.elapsedFrames >= 0 && band.alpha > 0 {
            band.render(
                at: position,
                texture: texture,
                tint: (255, 89, 182),
                into: &collector,
                world: world
            )
        }
    }
}

private struct SphereWindBand {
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
