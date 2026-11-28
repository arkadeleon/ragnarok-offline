//
//  ElectricEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Expanding jagged 3-sided lightning bolt arcs radiating around a point.
@MainActor
public final class ElectricEffect: ParticleEffect {
    private struct BoltArc {
        var baseAngleDegrees: Float
        var elevationDegrees: Float
        var scale: Float
        var alpha: Int
        var elapsedFrames: Int
        var jitterSeed: Int
    }

    private var arcs: [BoltArc] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 300
        arcs.removeAll()
        events.append(ParticleEffectEvent(kind: .sound, frame: 25, text: K2L("effect\\T_전기.wav")))
    }

    public override func close() {
        arcs.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        if frame >= 20 && frame < 24 {
            for _ in 0..<2 {
                for branch in 0..<4 {
                    let arc = BoltArc(
                        baseAngleDegrees: Float(branch * 90 + Int.random(in: 0..<90)),
                        elevationDegrees: Float(Int.random(in: -30...30)),
                        scale: 1.0,
                        alpha: 20,
                        elapsedFrames: 0,
                        jitterSeed: Int.random(in: 0..<1000)
                    )
                    arcs.append(arc)
                }
            }
        }

        for index in arcs.indices {
            arcs[index].elapsedFrames += 1
            arcs[index].scale += 0.4
            if arcs[index].elapsedFrames <= 25 {
                arcs[index].alpha = min(arcs[index].alpha + 5 + Int.random(in: 0..<4), 255)
            }
            if arcs[index].scale > 15.0 {
                arcs[index].alpha = max(arcs[index].alpha - 2, 0)
            }
        }

        arcs.removeAll { $0.alpha <= 0 && $0.elapsedFrames > 25 }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        let texture = assets?.texture(atPath: "effect\\elec1.tga")
        if assets != nil && texture == nil {
            return
        }
        let renderState = EffectPrimitiveRenderState(
            srcBlend: .sourceAlpha,
            dstBlend: .one,
            depthTest: true,
            depthWrite: false
        )

        let cameraYawRadians = -(world.cameraYawDegrees / 180.0 * EffectSpace.clientPi)
        let yawMatrix = EffectSpace.rotationY(radians: cameraYawRadians)
        let segments = 20
        let tubeRadius: Float = 0.6

        for arc in arcs where arc.alpha > 0 {
            let color = SIMD4<Float>(0.6, 0.8, 1.0, Float(arc.alpha) / 255.0)
            let baseRad = arc.baseAngleDegrees / 180.0 * EffectSpace.clientPi
            let elevRad = arc.elevationDegrees / 180.0 * EffectSpace.clientPi

            var points: [SIMD3<Float>] = []
            points.reserveCapacity(segments + 1)
            for step in 0...segments {
                let t = Float(step) / Float(segments)
                let theta = baseRad + t * EffectSpace.clientPi * 0.5
                let jitter = sinf(Float(step * 7 + arc.jitterSeed + frame)) * 0.8
                let r = arc.scale + jitter
                let local = SIMD3<Float>(
                    cosf(theta) * r,
                    -10.0 - sinf(elevRad) * r * t + cosf(Float(step * 5 + arc.jitterSeed)) * 0.5,
                    sinf(theta) * r
                )
                points.append(position + EffectSpace.transformVector(local, by: yawMatrix))
            }

            for seg in 0..<segments {
                let pStart = points[seg]
                let pEnd = points[seg + 1]
                let u0 = Float(seg) / Float(segments)
                let u1 = Float(seg + 1) / Float(segments)

                for side in 0..<3 {
                    let a0 = Float(side) * (2.0 * EffectSpace.clientPi / 3.0)
                    let a1 = Float(side + 1) * (2.0 * EffectSpace.clientPi / 3.0)
                    let n0 = SIMD3<Float>(cosf(a0) * tubeRadius, sinf(a0) * tubeRadius, 0)
                    let n1 = SIMD3<Float>(cosf(a1) * tubeRadius, sinf(a1) * tubeRadius, 0)

                    collector.appendEffectQuad(
                        p0: pStart + n0,
                        p1: pEnd + n0,
                        p2: pEnd + n1,
                        p3: pStart + n1,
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
                        effectCenter: position
                    )
                }
            }
        }
    }
}
