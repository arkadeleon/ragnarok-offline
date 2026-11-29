//
//  SprArrowEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// ACT/SPR missile projectile with job-selectable bullet sprite (`ef_unk_2404`).
@MainActor
public final class SprArrowEffect: ParticleEffect {
    public var delayFrames: Float = 0.0

    private var spriteParticle: SpriteParticle?
    private var launched: Bool = false
    private var isActiveState: Bool = true
    private var startPosition: SIMD3<Float> = .zero
    private var velocity: SIMD3<Float> = .zero
    private var offset = SIMD3<Float>(0, -10.0, 0)
    private var travelSpeedScale: Float = 1.0
    private var heading: Float = 0.0
    private var elapsedTicks: Int = 0

    public func setBulletSprite(name: String) {
        guard let spriteParticle else {
            return
        }
        guard !name.isEmpty else {
            isActiveState = false
            return
        }
        spriteParticle.setSprite(K2L("몬스터\\\(name).spr"))
        spriteParticle.setAction(K2L("몬스터\\\(name).act"))
    }

    public override func open(context: EffectTickContext) {
        let particle = SpriteParticle(position: position, renderOptions: 0x101)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.loopMode = .manual
        particle.setSprite(K2L("몬스터\\skel_archer_arrow.spr"))
        particle.setAction(K2L("몬스터\\skel_archer_arrow.act"))
        spriteParticle = particle

        startPosition = position
        launched = false
        isActiveState = true
        travelSpeedScale = 1.0
        elapsedTicks = 0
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

        let ticks = Float(elapsedTicks) * (1000.0 / 60.0 / 24.0)
        elapsedTicks += 1
        guard ticks >= delayFrames else {
            return
        }

        if !launched {
            launched = true
            syncSourcePosition(world: context.world)

            let delta = sourcePosition - spriteParticle.position
            velocity = delta * 0.125
            let length = simd_length(delta)
            if length > 0 && length < 40.0 {
                travelSpeedScale = 40.0 / length
                velocity *= travelSpeedScale
            }

            var angle: Float = 0.0
            if delta.x != 0 || delta.z != 0 {
                angle = atan2f(-delta.x, -delta.z) / EffectSpace.clientPi * 180.0
                if angle < 0 {
                    angle += 360.0
                }
            }
            heading = angle

            if length > 0 {
                spriteParticle.position += (delta / length) * 2.5
            }
        }

        spriteParticle.elapsedFrames += 1
        let time = ticks - delayFrames
        if frame > 8,
           let spriteAsset = context.assets?.spriteAsset(
               spritePath: spriteParticle.spritePath,
               actionPath: spriteParticle.actionPath
           ) {
            let lastFrame = max(0, spriteAsset.frameCount(forAction: 0) - 1)
            spriteParticle.frame = min(spriteParticle.frame + 1, lastFrame)
        }

        spriteParticle.angle = heading - context.world.cameraYawDegrees
        spriteParticle.position = startPosition + velocity * time + offset

        if time > 8.0 / travelSpeedScale {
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
