//
//  CloudEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Drifting ambient map cloud billboard with breathing scale and fade cycle.
@MainActor
public final class CloudEffect: ParticleEffect {
    private var particle: Particle?
    private var driftX: Float = 0
    private var driftZ: Float = 0
    private var baseScale: Float = 40.0
    private var scalePhase: Float = 0
    private var scaleSpeed: Float = 0.02
    private var scaleAmplitude: Float = 0.2
    private var fadeInEnd: Int = 60
    private var fadeOutStart: Int = 300
    private var cycleDuration: Int = 360
    private var driftOffset: SIMD3<Float> = .zero

    private static let cloudTextures: [String] = [
        "effect\\cloud1.tga",
        "effect\\cloud2.tga",
        "effect\\cloud3.tga",
        "effect\\cloud4.tga",
    ]

    public override func open(context: EffectTickContext) {
        let particle = Particle(position: position)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
        particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        particle.setColor(255, 255, 255)
        self.particle = particle
        resetParticles()
    }

    public override func close() {
        particle = nil
    }

    public override func resetParticles() {
        guard let particle else {
            return
        }
        particle.setTexture(Self.cloudTextures[Int.random(in: 0..<Self.cloudTextures.count)])
        particle.alpha = 0
        particle.elapsedFrames = 0
        driftOffset = .zero
        driftX = Float.random(in: -1.0...1.0)
        driftZ = Float.random(in: -1.0...1.0)
        baseScale = Float.random(in: 30.0...55.0)
        scalePhase = Float.random(in: 0..<(2.0 * EffectSpace.clientPi))
        scaleSpeed = Float.random(in: 0.01...0.03)
        scaleAmplitude = Float.random(in: 0.1...0.25)
        fadeInEnd = Int.random(in: 45...90)
        fadeOutStart = Int.random(in: 240...360)
        cycleDuration = fadeOutStart + fadeInEnd
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }

        let elapsed = particle.elapsedFrames
        scalePhase += scaleSpeed
        driftOffset.x += sinf(scalePhase) * driftX * 0.05
        driftOffset.z += cosf(scalePhase) * driftZ * 0.05

        let currentScale = baseScale * scaleAmplitude * sinf(scalePhase) + baseScale
        particle.scale = max(1.0, currentScale)
        particle.position = position + driftOffset

        if elapsed < fadeInEnd {
            let ratio = Float(elapsed) / Float(max(1, fadeInEnd))
            particle.alpha = UInt8(clamping: Int(ratio * 200.0))
        } else if elapsed >= fadeOutStart {
            let remaining = max(0, cycleDuration - elapsed)
            let fadeLength = max(1, cycleDuration - fadeOutStart)
            let ratio = Float(remaining) / Float(fadeLength)
            particle.alpha = UInt8(clamping: Int(ratio * 200.0))
        } else {
            particle.alpha = 200
        }

        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: -pitchRadians)
        let scale = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotX * scale

        particle.elapsedFrames += 1
        if particle.elapsedFrames >= cycleDuration {
            resetParticles()
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard let particle else {
            return
        }
        particle.render(
            into: &collector,
            world: world,
            assets: assets,
            usesTransformDirectly: false,
            depthTest: true
        )
    }
}
