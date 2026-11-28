//
//  SaintCastingEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Multi-ring saint casting circle with selectable color theme.
@MainActor
public final class SaintCastingEffect: ParticleEffect {
    private var rings: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 56
        rings.removeAll()
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\EF_BeginSpell.wav"))

        let textures = ["effect\\ring_blue.tga", "effect\\ring_red.tga", "effect\\ring_black.tga"]
        for index in 0..<3 {
            let ring = Particle(position: position)
            ring.setTexture(textures[index])
            ring.scale = 5.0 + Float(index) * 2.5
            ring.alpha = 200
            if index == 2 {
                ring.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            }
            rings.append(ring)
        }
    }

    public override func close() {
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
        for (index, ring) in rings.enumerated() {
            ring.position = SIMD3<Float>(position.x, position.y - Float(index) * 2.0, position.z)
            ring.angleY = (ring.angleY + 4.0).truncatingRemainder(dividingBy: 360.0)
            let rotY = EffectSpace.rotationY(radians: ring.angleY / 180.0 * EffectSpace.clientPi)
            ring.transform = rotY * rotX * ParticleMath.makeScaleMatrix(ring.scale, ring.scale, 1.0)
            ring.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for ring in rings {
            ring.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}
