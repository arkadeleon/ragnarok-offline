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
public final class ArrowEffect: ParticleEffect {
    public var startFrame: Float = 0.0
    public var targetPosition: SIMD3<Float> = .zero
    public var sourceJobID: Int = 0

    private var spriteParticle: SpriteParticle?
    private var startPosition: SIMD3<Float> = .zero
    private var velocity: SIMD3<Float> = .zero
    private var speedScale: Float = 1.0
    private var heading: Float = 0.0
    private var launched: Bool = false
    private var isActiveState: Bool = true
    private var elapsedTicks: Int = 0
    private var frameCount: Int = 0

    public override func open(context: EffectTickContext) {
        startPosition = SIMD3<Float>(position.x, position.y - 10.0, position.z)
        targetPosition = sourcePosition
        launched = false
        isActiveState = true
        speedScale = 1.0
        elapsedTicks = 0
        frameCount = 0

        let bulletName = bulletSpriteName(forJobID: sourceJobID)
        let particle = SpriteParticle(position: startPosition, renderOptions: 0x101)
        particle.effectID = effectID
        particle.loopMode = .manual
        particle.setSprite(K2L("몬스터\\\(bulletName).spr"))
        particle.setAction(K2L("몬스터\\\(bulletName).act"))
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

    private func bulletSpriteName(forJobID jobID: Int) -> String {
        switch jobID {
        case 1500, 1555: // JT_PARASITE, JT_G_PARASITE
            "PARASITE_BULLET"
        case 1410, 1550: // JT_LIVE_PEACH_TREE, JT_G_LIVE_PEACH_TREE
            "PEACH_TREE_BULLET"
        case 1412, 1531: // JT_EVIL_CLOUD_HERMIT, JT_G_EVIL_CLOUD_HERMIT
            "GINSENG_BULLET"
        case 1495, 20274: // JT_STONE_SHOOTER, JT_ILL_STONE_SHOOTER
            "STONE_SHOOTER_BULLET"
        case 1498, 20275, 20279: // JT_WOOTAN_SHOOTER, JT_ILL_WOOTAN_SHOOTER, JT_G_ILL_WOOTAN_SHOOTER
            "WOOTAN_SHOOTER_BULLET"
        case 1664: // JT_POTON_CANON
            "CANON_BULLET"
        case 1665: // JT_POTON_CANON_1
            "CANON_BULLET_1"
        case 1666: // JT_POTON_CANON_2
            "CANON_BULLET_2"
        case 1667: // JT_POTON_CANON_3
            "CANON_BULLET_3"
        case 1688, 2021: // JT_LADY_TANEE, JT_PHYLLA
            "LADY_TANEE_BULLET"
        case 1865: // JT_RAGGED_ZOMBIE
            "RAGGED_ZOMBIE_BULLET"
        case 2364: // JT_PETAL
            "PETAL_BULLET"
        case 2475: // JT_MG_CORRUPTION_ROOT
            "MG_CORRUPTION_ROOT_BULLET"
        case 3882: // JT_E_MD_NYAILO
            "e_nyailo_ammo"
        case 4217, 4218, 4219, 4220, 4221, 4308, 4315: // JT_TRIBE_DORAM, JT_DO_SUMMONER*, JT_SPIRIT_HANDLER*
            "su_soulattack"
        case 20575: // JT_MD_C_CORRUPTION_ROOT
            "mg_corruption_root_bullet"
        case 20851: // JT_SUMMON_HELLTREE
            "SUMMON_HELLTREE_FRUIT"
        case 21520, 21589: // JT_EP19_LIMACINA, JT_G_EP19_LIMACINA
            "EP19_LIMACINA_BULLET"
        case 21970: // JT_EP20_MELIBE_ICESLUG
            "phylla_bullet"
        case 21985, 22001: // JT_EP20_RGAN_WARLOCK, JT_G_EP20_RGAN_WARLOCK
            "canon_bullet_3"
        case 22175, 22176: // JT_MD_PRI_RIGEL_AC, JT_MD_PRI_RIGEL_ACS
            "RIGEL_BULLET"
        default: // JT_RAYDRIC_ARCHER_H, JT_MD_C_RAYDRIC_ARCHER, JT_MD_C_RAY_ARCHER_G, player bows
            "skel_archer_arrow"
        }
    }
}
