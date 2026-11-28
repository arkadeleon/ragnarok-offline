//
//  FriggSongEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rising translucent green cylindrical ring aura (`ef_wm_frigg_song`).
@MainActor
public final class FriggSongEffect: ParticleEffect {
    private struct RingSegment {
        let particle: Particle
        var speedParameter: Float
    }

    private var segments: [RingSegment] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = EffectID.ef_wm_frigg_song.defaultLifetimeTicks
        segments.removeAll()

        var lastInner = SIMD3<Float>.zero
        var lastOuter = SIMD3<Float>.zero

        for column in 0...21 {
            let particle = Particle(position: position)
            particle.setTexture("effect\\ring_blue.tga")
            particle.effectID = effectID
            particle.columnIndex = column
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.alpha = 50
            particle.setColor(50, 200, 50)
            particle.scale = 2.5
            particle.angleY = 0.0
            particle.elapsedFrames = 0

            let speed: Float = 120.0
            let stepAngle = (360 / 20) * column
            let angle = (column == 20) ? 0 : (stepAngle % 360)
            let tilt = 90
            let cosine = EffectSpace.cosine(degrees: angle)
            let sine = EffectSpace.sine(degrees: angle)
            let spread = speed * EffectSpace.cosine(degrees: tilt)
            let height = speed * EffectSpace.sine(degrees: tilt)

            let inner = SIMD3<Float>(particle.scale * cosine, 0.0, particle.scale * sine)
            let outer = SIMD3<Float>(inner.x + spread * cosine, -height, inner.z + spread * sine)

            if column >= 1 && column <= 20 {
                particle.localVertices = (lastOuter, outer, lastInner, inner)
            }

            lastInner = inner
            lastOuter = outer
            segments.append(RingSegment(particle: particle, speedParameter: speed))
        }

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\wm_frigg_song.wav"))
    }

    public override func close() {
        segments.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for index in segments.indices {
            let particle = segments[index].particle
            particle.position = position

            let age = particle.elapsedFrames
            let angleDegrees = Int(particle.angleY) - age
            let height: Float
            if age < 20 {
                height = 1.0
            } else if age <= 140 {
                height = max(0.0, EffectSpace.sine(degrees: age - 20) * segments[index].speedParameter)
            } else {
                let nextSpeed = max(0.0, segments[index].speedParameter - 0.5 - segments[index].speedParameter * 0.01)
                segments[index].speedParameter = nextSpeed
                height = nextSpeed
            }

            let rotY = EffectSpace.rotationY(radians: Float(angleDegrees) / 180.0 * EffectSpace.clientPi)
            let scaleY = height / 100.0 * 1.1
            let scaleMatrix = ParticleMath.makeScaleMatrix(1.0, scaleY, 1.0)
            particle.transform = scaleMatrix * rotY
            particle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for segment in segments where segment.particle.columnIndex >= 1 && segment.particle.columnIndex <= 20 {
            let texPart = segment.particle.columnIndex
            segment.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(texPart - 1) / 21.0,
                uvRight: Float(texPart) / 21.0
            )
        }
    }
}
