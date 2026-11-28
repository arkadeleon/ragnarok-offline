//
//  ArrowEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Classic ACT/SPR arrow and monster bullet projectile flying from origin to target.
@MainActor
public final class ArrowEffect: ParticleEffect {
    public var startFrame: Float = 0.0
    public var targetPosition: SIMD3<Float> = .zero

    private var spriteParticle: SpriteParticle?
    private var startPosition: SIMD3<Float> = .zero
    private var velocity: SIMD3<Float> = .zero
    private var speedScale: Float = 1.0
    private var heading: Float = 0.0
    private var launched: Bool = false
    private var isActiveState: Bool = true
    private var elapsedTicks: Int = 0
    private var frameCount: Int = 0

    public func setBulletSprite(name: String) {
        guard let spriteParticle, !name.isEmpty else {
            return
        }
        spriteParticle.setSprite(K2L("몬스터\\\(name).spr"))
        spriteParticle.setAction(K2L("몬스터\\\(name).act"))
    }

    public override func open(context: EffectTickContext) {
        startPosition = SIMD3<Float>(position.x, position.y - 10.0, position.z)
        targetPosition = sourcePosition
        launched = false
        isActiveState = true
        speedScale = 1.0
        elapsedTicks = 0
        frameCount = 0

        let particle = SpriteParticle(position: startPosition, renderOptions: 0x101)
        particle.effectID = effectID
        particle.loopMode = .manual
        particle.setSprite(K2L("몬스터\\skel_archer_arrow.spr"))
        particle.setAction(K2L("몬스터\\skel_archer_arrow.act"))
        spriteParticle = particle
    }

    public override func close() {
        spriteParticle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        isActiveState
    }

    public override func onProcess(context: EffectTickContext) {
        guard let spriteParticle else {
            return
        }

        let currentFrame = Float(elapsedTicks) * (1000.0 / 60.0 / 24.0)
        elapsedTicks += 1
        guard currentFrame >= startFrame else {
            return
        }

        if !launched {
            launched = true
            var target = targetPosition
            if let targetObjectID, let state = context.world.targetState(for: targetObjectID) {
                target = state.effectPosition
            }
            target.y -= 10.0

            let delta = target - startPosition
            velocity = delta * 0.125
            let distance = simd_length(delta)
            if distance > 0 && distance < 40.0 {
                speedScale = 40.0 / distance
                velocity *= speedScale
            }

            if delta.x != 0 || delta.z != 0 {
                var angle = atan2f(-delta.x, -delta.z) / EffectSpace.clientPi * 180.0
                if angle < 0 {
                    angle += 360.0
                }
                heading = angle
            }

            if distance > 0 {
                startPosition += (delta / distance) * 2.5
            }
        }

        let elapsed = currentFrame - startFrame
        frameCount += 1
        if frameCount > 8,
           let spriteAsset = context.assets?.spriteAsset(
               spritePath: spriteParticle.spritePath,
               actionPath: spriteParticle.actionPath
           ) {
            let lastFrame = max(0, spriteAsset.frameCount(forAction: 0) - 1)
            spriteParticle.frame = min(spriteParticle.frame + 1, lastFrame)
        }

        spriteParticle.angle = heading - context.world.cameraYawDegrees
        spriteParticle.position = startPosition + velocity * elapsed

        if elapsed > 8.0 / speedScale {
            isActiveState = false
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard launched, let spriteParticle else {
            return
        }
        spriteParticle.render(into: &collector, assets: assets)
    }
}
