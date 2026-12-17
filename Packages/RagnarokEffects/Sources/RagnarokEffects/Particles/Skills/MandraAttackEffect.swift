//
//  MandraAttackEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/12/17.
//

import Foundation
import simd

/// Target-anchored ACT/SPR attack effect used by Mandragora, Hydra, and similar stationary monsters.
final class MandraAttackEffect: ParticleEffect {
    nonisolated static let supportedJobIDs: Set<Int> = [
        1020,  // JT_MANDRAGORA
        1068,  // JT_HYDRA
        1704,  // JT_THA_ODIUM
        1709,  // JT_G_THA_ODIUM
        1781,  // JT_DROSERA
        1884,  // JT_MAVKA
        1886,  // JT_G_MAVKA
        1957,  // JT_ENTWEIHEN
        1958,  // JT_G_ENTWEIHEN_R
        1959,  // JT_G_ENTWEIHEN_H
        1960,  // JT_G_ENTWEIHEN_M
        1961,  // JT_G_ENTWEIHEN_S
        1988,  // JT_NEPENTHES
        3732,  // JT_JP_ABYSS_BOSS_1
        3791,  // JT_JP_E_MONSTER_73
        20491, // JT_AB_MOB_137
        20850, // JT_SUMMON_CREEPER
        21947, // JT_DEDSERA
        22361, // JT_EP21_YORTUS_B
        22364, // JT_EP21_B_YORTUS_B
        22395, // JT_MEDJED
        22396, // JT_CP_MEDJED
        22401, // JT_HEKA
        22402, // JT_CP_HEKA
        22404, // JT_GUIDE_OF_DEAD
        22408, // JT_E_SMART_ANDRE
        22413, // JT_EP21_YORTUS_B_H
        22422, // JT_EP21_B_YORTUS_B_H
        22450, // JT_CH1_FIRE_FLOWER
        22482, // JT_CH1_SHADIEST
        22483, // JT_CP_CH1_SHADIEST
    ]

    var startFrame: Float = 0.0
    var sourceJobID: Int = 0

    private var spriteParticle: SpriteParticle?
    private var elapsedTicks: Int = 0
    private var isVisible: Bool = false
    private var isMotionFinished: Bool = false

    override func open(context: EffectTickContext) {
        elapsedTicks = 0
        isVisible = false
        isMotionFinished = false

        var spawnPosition = targetPosition
        if let targetObjectID, let state = context.world.targetState(for: targetObjectID) {
            spawnPosition = state.effectPosition
        }

        let spriteName = attackSpriteName(forJobID: sourceJobID)
        let particle = SpriteParticle(position: spawnPosition, renderOptions: 0x101)
        particle.effectID = effectID
        particle.loopMode = .manual
        particle.setSprite("몬스터\\\(spriteName).spr")
        particle.setAction("몬스터\\\(spriteName).act")
        spriteParticle = particle
    }

    override func close() {
        spriteParticle = nil
    }

    override func evaluateIsAlive() -> Bool {
        !isMotionFinished
    }

    override func onProcess(context: EffectTickContext) {
        guard let spriteParticle else {
            isMotionFinished = true
            return
        }

        let currentFrame = Float(elapsedTicks) * (1000.0 / 60.0 / 24.0)
        elapsedTicks += 1

        if startFrame > currentFrame {
            isVisible = false
            return
        }

        isVisible = true

        guard !isMotionFinished else {
            return
        }

        guard let spriteAsset = context.assets?.spriteAsset(
            spritePath: spriteParticle.spritePath,
            actionPath: spriteParticle.actionPath
        ) else {
            if currentFrame - startFrame > 60.0 {
                isMotionFinished = true
            }
            return
        }

        let frameCount = spriteAsset.frameCount(forAction: 0)
        guard frameCount > 0 else {
            isMotionFinished = true
            return
        }

        let speed: Float = sourceJobID == 1068 // JT_HYDRA
            ? 2.0
            : max(spriteAsset.animationSpeed(forAction: 0), 0.001)
        let elapsed = (currentFrame - startFrame) / speed
        spriteParticle.frame = max(0, Int(elapsed)) % frameCount

        if elapsed / Float(frameCount) >= 1.0 {
            isMotionFinished = true
            spriteParticle.frame = frameCount - 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        guard isVisible, let spriteParticle else {
            return
        }
        spriteParticle.collect(into: &collector, context: context)
    }

    private func attackSpriteName(forJobID jobID: Int) -> String {
        switch jobID {
        case 1068: // JT_HYDRA
            "hydra_atk"
        case 1704, 1709: // JT_THA_ODIUM, JT_G_THA_ODIUM
            "tha_odium_ef"
        case 1781, 21947: // JT_DROSERA, JT_DEDSERA
            "drosera_bullet"
        case 1884, 1886: // JT_MAVKA, JT_G_MAVKA
            "MAVKA_BULLET"
        case 1957, 1958, 1959, 1960, 1961: // JT_ENTWEIHEN, JT_G_ENTWEIHEN_*
            "ENTWEIHEN_BULLET"
        case 1988: // JT_NEPENTHES
            "NEPENTHES_BULLET"
        case 3732, 20491: // JT_JP_ABYSS_BOSS_1, JT_AB_MOB_137
            "JP_ABYSS_BOSS_1_atk"
        case 3791: // JT_JP_E_MONSTER_73
            "jp_2017evt_atk"
        case 20850: // JT_SUMMON_CREEPER
            "summon_creeper_bullet"
        case 22361, 22413: // JT_EP21_YORTUS_B, JT_EP21_YORTUS_B_H
            "EP21_YORTUS_Bullet"
        case 22364, 22422: // JT_EP21_B_YORTUS_B, JT_EP21_B_YORTUS_B_H
            "EP21_B_YORTUS_Bullet"
        case 22401, 22402: // JT_HEKA, JT_CP_HEKA
            "mg_corruption_root_h_bullet"
        case 22395, 22396: // JT_MEDJED, JT_CP_MEDJED
            "MEDJED_bullet"
        case 22404: // JT_GUIDE_OF_DEAD
            "GUIDE_OF_DEAD_bullet"
        case 22408: // JT_E_SMART_ANDRE
            "E_SMART_ANDRE_Bullet"
        case 22482, 22483: // JT_CH1_SHADIEST, JT_CP_CH1_SHADIEST
            "CH1_SHADIEST_bullet"
        case 22450: // JT_CH1_FIRE_FLOWER
            "CH1_FIRE_FLOWER_bullet"
        default: // JT_MANDRAGORA
            "mandragora_atk"
        }
    }
}
