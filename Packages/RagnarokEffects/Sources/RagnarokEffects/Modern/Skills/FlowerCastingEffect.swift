//
//  FlowerCastingEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Layered blooming blue ring casting aura.
@MainActor
public final class FlowerCastingEffect: ParticleEffect {
    private var rings: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 400
        rings.removeAll()
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: K2L("effect\\T_안락한마법.wav")))

        for index in 0..<4 {
            let ring = Particle(position: position)
            ring.setTexture("effect\\ring_blue.tga")
            ring.scale = 4.0 + Float(index) * 3.0
            ring.alpha = 180
            ring.angleY = Float(index * 90)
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
        for ring in rings {
            ring.position = position
            ring.angleY = (ring.angleY + 3.0).truncatingRemainder(dividingBy: 360.0)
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
