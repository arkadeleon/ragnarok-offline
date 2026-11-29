//
//  FootprintEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Ground-conforming alternating left/right textured footprint trail (`ef_unk_2411`).
@MainActor
public final class FootprintEffect: ParticleEffect {
    private struct FootprintState {
        let particle: Particle
        var alphaValue: Float
        let fadePerTick: Float
    }

    public var leftTexturePath: String = ""
    public var rightTexturePath: String = ""
    public var stepDistance: Double = 50.0

    private var footprints: [FootprintState] = []
    private var leftFoot: Bool = true
    private var lastPosition: SIMD3<Float> = .zero
    private var lastGroundHeight: Float = -1000.0

    public override func open(context: EffectTickContext) {
        if scaleParameter == 0 {
            scaleParameter = 5.0
        }
        if baseAlpha == 0 {
            baseAlpha = 250
        }
        if spawnRequest.duration == nil {
            effectLifetime = 10
        }
        lastPosition = position
        lastGroundHeight = 0.0
    }

    public override func close() {
        footprints.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let delta = position - lastPosition
        let distanceSquared = Double(simd_length_squared(delta))
        if distanceSquared > stepDistance {
            if let spawned = spawnFootprint(world: context.world) {
                footprints.append(spawned)
            }
        }

        var index = 0
        while index < footprints.count {
            let particle = footprints[index].particle
            let isAlive = particle.life == 0 || Float(particle.elapsedFrames) < particle.life * 60.0
            if isAlive {
                let nextAlpha = max(footprints[index].alphaValue - footprints[index].fadePerTick, 0.0)
                footprints[index].alphaValue = nextAlpha
                particle.alpha = UInt8(clamping: Int(nextAlpha))
                particle.elapsedFrames += 1
                index += 1
            } else {
                footprints.remove(at: index)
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
        for footprint in footprints {
            footprint.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: true,
                depthTest: true
            )
        }
    }

    private func spawnFootprint(world: any EffectWorldContext) -> FootprintState? {
        let texture = leftFoot ? leftTexturePath : rightTexturePath
        guard !texture.isEmpty else {
            return nil
        }

        let particle = Particle(position: position)
        let startAlpha = Float(baseAlpha)
        let lifetimeSeconds = max(1, effectLifetime)
        particle.alpha = UInt8(clamping: Int(startAlpha))
        particle.life = Float(lifetimeSeconds)
        particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
        particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        particle.setTexture(texture)

        let delta = position - lastPosition
        let headingRadians = atan2f(delta.x, delta.z)
        let halfPi = EffectSpace.clientPi * 0.5
        let scale = scaleParameter
        let transform = ParticleMath.makeTranslationMatrix(position)
            * EffectSpace.rotationY(radians: headingRadians)
            * EffectSpace.rotationX(radians: halfPi)
            * ParticleMath.makeScaleMatrix(scale, scale, 0.0)

        let sourceVertices = [
            particle.localVertices.0,
            particle.localVertices.1,
            particle.localVertices.2,
            particle.localVertices.3,
        ]
        var placedVertices = [SIMD3<Float>](repeating: .zero, count: 4)
        for index in 0..<4 {
            var point = EffectSpace.transformPoint(
                SIMD3<Float>(sourceVertices[index].x, sourceVertices[index].y, 0.0),
                by: transform
            )
            point.y = world.terrainHeight(atEffectX: point.x, effectZ: point.z) - 2.0
            if lastGroundHeight != -1000.0 && point.y - lastGroundHeight > 5.0 {
                point.y = lastGroundHeight
            }
            lastGroundHeight = point.y
            placedVertices[index] = point
        }

        particle.localVertices = (
            placedVertices[0],
            placedVertices[1],
            placedVertices[2],
            placedVertices[3]
        )
        particle.transform = matrix_identity_float4x4

        leftFoot.toggle()
        lastPosition = position

        let fadePerTick = startAlpha / Float(lifetimeSeconds * 60)
        return FootprintState(
            particle: particle,
            alphaValue: startAlpha,
            fadePerTick: fadePerTick
        )
    }
}
