//
//  StormCannonEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Traveling dual-layer STR storm cannon blast that fades out after passing its destination (`ef_storm_cannon`).
final class StormCannonEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var moveDirection: SIMD3<Float> = .zero
    private var originPosition: SIMD3<Float> = .zero
    private var travelDistance: Float = 0.0
    private var alphaValue: Int = 255
    private let speed: Float = 1.7

    override func open(context: EffectTickContext) {
        let (origin, destination) = directionalEndpoints()
        position = origin

        let bottom = STRParticle(position: origin)
        bottom.load("stormcannon\\stormcannon_bottom\\stormcannon_bottom.str")
        bottom.isLooping = true
        bottom.renderMode = .screen

        let cannon = STRParticle(position: origin)
        cannon.load("stormcannon\\stormcannon\\stormcannon.str")
        cannon.isLooping = true
        cannon.renderMode = .screen

        emitters = [bottom, cannon]

        let delta = destination - origin
        travelDistance = simd_length(delta)
        moveDirection = travelDistance > 0 ? (delta / travelDistance) : .zero
        originPosition = origin
        alphaValue = 255

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\AG_STORM_CANNON.wav"))
    }

    override func close() {
        emitters.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        alphaValue > 0
    }

    override func onProcess(context: EffectTickContext) {
        position += moveDirection * speed

        let travelled = simd_distance(position, originPosition)
        if travelled > travelDistance {
            alphaValue = max(alphaValue - 10, 0)
        }

        let normalizedAlpha = Float(alphaValue) / 255.0
        for emitter in emitters {
            emitter.transform.alpha = normalizedAlpha
            emitter.position = [position.x - 1.5, position.y - 17.0, position.z]
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        emitters.compactMap { emitter in
            emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}
