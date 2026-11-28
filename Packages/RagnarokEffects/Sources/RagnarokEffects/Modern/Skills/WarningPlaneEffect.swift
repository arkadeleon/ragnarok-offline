//
//  WarningPlaneEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Pulsing red ground telegraph plane used by monster AoE skills.
@MainActor
public final class WarningPlaneEffect: ParticleEffect {
    private struct PlaneState {
        let particle: Particle
        var alphaStep: Int
    }

    private var planes: [PlaneState] = []
    private var expireTick: Int?

    public func addPlane(at effectPosition: SIMD3<Float>, duration: TimeInterval? = nil) {
        let particle = Particle(position: effectPosition)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.scale = 2.5
        particle.alpha = 150
        particle.setColor(255, 0, 0)
        particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
        particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        particle.setTexture("warning_plane.tga")
        planes.append(PlaneState(particle: particle, alphaStep: 2))

        if let duration, duration > 0 {
            let ticks = max(1, Int((duration * EffectManager.tickRate).rounded()))
            let candidateExpire = frame + ticks
            expireTick = max(expireTick ?? 0, candidateExpire)
        }
    }

    public func addPlane(atWorldPosition worldPosition: SIMD3<Float>, duration: TimeInterval? = nil) {
        addPlane(at: EffectSpace.toEffectPosition(worldPosition), duration: duration)
    }

    public override func open(context: EffectTickContext) {
        if planes.isEmpty {
            addPlane(at: position, duration: spawnRequest.duration)
        }
        if expireTick == nil, spawnRequest.duration != nil {
            expireTick = effectLifetime
        }
    }

    public override func close() {
        planes.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        if let expireTick, frame >= expireTick {
            return false
        }
        return actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let cancelYaw = EffectSpace.rotationY(
            radians: -context.world.cameraYawDegrees / 180.0 * EffectSpace.clientPi
        )
        let rotX = EffectSpace.rotationX(radians: 90.0 / 180.0 * EffectSpace.clientPi)

        for index in planes.indices {
            let particle = planes[index].particle
            var nextAlpha = Int(particle.alpha) + planes[index].alphaStep
            if nextAlpha >= 250 {
                nextAlpha = 250
                planes[index].alphaStep = -2
            } else if nextAlpha <= 50 {
                nextAlpha = 50
                planes[index].alphaStep = 2
            }
            particle.alpha = UInt8(clamping: nextAlpha)

            let scale = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            particle.transform = cancelYaw * rotX * scale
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
        for plane in planes {
            plane.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }
    }
}
