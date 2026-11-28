//
//  MapMagicZoneEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rotating magic circle ground zone with rising sparkles.
@MainActor
public final class MapMagicZoneEffect: ParticleEffect {
    private var circles: [Particle] = []
    private var sparkles: [Particle] = []

    public override func open(context: EffectTickContext) {
        circles.removeAll()
        sparkles.removeAll()

        let textures = ["effect\\mjin.tga", "effect\\mjin2.tga"]
        for (index, path) in textures.enumerated() {
            let circle = Particle(position: position)
            circle.setTexture(path)
            circle.scale = 12.0 + Float(index) * 4.0
            circle.alpha = 180
            circle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            circles.append(circle)
        }

        for _ in 0..<8 {
            let spot = ParticleMath.randomDiscPoint(center: position, radius: 10.0)
            let sparkle = Particle(position: spot)
            sparkle.setTexture("effect\\pikapika2.bmp")
            sparkle.scale = 1.5
            sparkle.alpha = 200
            sparkles.append(sparkle)
        }
    }

    public override func close() {
        circles.removeAll()
        sparkles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
        for (index, circle) in circles.enumerated() {
            circle.position = position
            circle.angleY = (circle.angleY + (index == 0 ? 1.0 : -1.5)).truncatingRemainder(dividingBy: 360.0)
            let rotY = EffectSpace.rotationY(radians: circle.angleY / 180.0 * EffectSpace.clientPi)
            circle.transform = rotY * rotX * ParticleMath.makeScaleMatrix(circle.scale, circle.scale, 1.0)
            circle.elapsedFrames += 1
        }

        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let billRotX = EffectSpace.rotationX(radians: pitchRadians)
        for sparkle in sparkles {
            sparkle.position.y -= 0.25
            if sparkle.position.y < position.y - 20.0 {
                sparkle.position = ParticleMath.randomDiscPoint(center: position, radius: 10.0)
            }
            sparkle.transform = billRotX * ParticleMath.makeScaleMatrix(sparkle.scale, sparkle.scale, 1.0)
            sparkle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for circle in circles {
            circle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
        for sparkle in sparkles {
            sparkle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}
