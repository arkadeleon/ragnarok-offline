//
//  MappillarEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rising ambient map light pillar rings.
@MainActor
public final class MappillarEffect: ParticleEffect {
    private var rings: [Particle] = []

    public override func open(context: EffectTickContext) {
        rings.removeAll()
        for index in 0..<5 {
            let ring = Particle(position: position)
            ring.setTexture("effect\\ring_blue.tga")
            ring.scale = 5.0
            ring.height = Float(index) * 8.0
            ring.alpha = 180
            rings.append(ring)
        }
    }

    public override func close() {
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
        for ring in rings {
            ring.height = (ring.height + 0.4).truncatingRemainder(dividingBy: 40.0)
            ring.position = SIMD3<Float>(position.x, position.y - ring.height, position.z)
            ring.transform = rotX * ParticleMath.makeScaleMatrix(ring.scale, ring.scale, 1.0)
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
