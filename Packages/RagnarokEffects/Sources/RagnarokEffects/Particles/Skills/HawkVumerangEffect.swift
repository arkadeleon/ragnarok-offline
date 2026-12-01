//
//  HawkVumerangEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Circular orbiting multi-trail hawk boomerang (`ef_hawk_boomerang`).
public final class HawkVumerangEffect: ParticleEffect {
    private let trailCount: Int = 10
    private let angularRange: Double = 6.283184051513672
    private let orbitOffset = SIMD3<Float>(0, -17.0, 0)

    private var emitters: [STRParticle] = []
    private var orbitCenter: SIMD3<Float> = .zero
    private var orbitRadius: Float = 0.0
    private var startAngle: Double = 0.0
    private var elapsedTicks: Int = 0

    public override func open(context: EffectTickContext) {
        elapsedTicks = 0
        let targetPos = position
        let originPos = sourcePosition
        orbitCenter = (originPos + targetPos) * 0.5
        orbitRadius = simd_distance(originPos, targetPos) * 0.5

        if orbitRadius > 0 {
            let ratio = min(max(Double((targetPos.x - orbitCenter.x) / orbitRadius), -1.0), 1.0)
            startAngle = acos(ratio)
            if orbitCenter.z > targetPos.z {
                startAngle = 6.283184 - startAngle
            }
        } else {
            startAngle = 0.0
        }

        let initialDegrees = 360.0 - Float(startAngle) / EffectSpace.clientPi * 180.0
        emitters.removeAll()
        for _ in 0..<trailCount {
            let particle = STRParticle(position: position)
            particle.load("hawkvumerang\\hawkvumerang\\hawkvumerang.str")
            particle.transform.angle = initialDegrees
            particle.isLooping = true
            particle.renderMode = .screen
            emitters.append(particle)
        }

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\WH_HAWKBOOMERANG.wav"))
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        guard !emitters.isEmpty else {
            return
        }

        let particle = emitters.removeLast()
        let elapsedMs = Double(elapsedTicks) * (1000.0 / 60.0)
        let durationMs = max(1.0, Double(effectLifetime * 2))
        var angle = elapsedMs / durationMs * angularRange

        if angle < angularRange {
            angle += startAngle
            if angle > 6.283184 {
                angle -= 6.283184
            }
            particle.transform.angle = 360.0 - Float(angle) / EffectSpace.clientPi * 180.0
            let orbit = orbitCenter + SIMD3<Float>(
                cosf(Float(angle)) * orbitRadius,
                0.0,
                sinf(Float(angle)) * orbitRadius
            )
            particle.position = orbit + orbitOffset
            emitters.insert(particle, at: 0)
        }

        let startIndex = trailCount - emitters.count
        for (offsetIndex, current) in emitters.enumerated() {
            let index = startIndex + offsetIndex
            let alpha = max(0.0, 1.0 - Float(index) / Float(trailCount))
            current.transform.scale = alpha
            current.transform.alpha = alpha
            current.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }

        elapsedTicks += 1
    }

    public override func collectSTRPayloads(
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
