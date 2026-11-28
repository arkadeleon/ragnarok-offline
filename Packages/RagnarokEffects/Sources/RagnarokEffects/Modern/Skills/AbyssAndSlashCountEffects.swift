//
//  AbyssAndSlashCountEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Up to five level-driven orbiting shadow-ball STR emitters (`ef_unk_2109`).
@MainActor
public final class FromTheAbyssEffect: ParticleEffect {
    private enum Phase {
        case inactive
        case create
        case loop
        case die
    }

    private struct WaveConfig {
        let scale: Float
        let offset: SIMD3<Float>
    }

    private struct Slot {
        var emitter: STRParticle?
        var phase: Phase = .inactive
    }

    private let waves: [WaveConfig] = [
        WaveConfig(scale: 0.8, offset: SIMD3<Float>(-4.8, -9.1, 0.0)),
        WaveConfig(scale: 0.6, offset: SIMD3<Float>(-3.4, -12.8, 0.0)),
        WaveConfig(scale: 0.5, offset: SIMD3<Float>(-0.7, -14.0, 0.0)),
        WaveConfig(scale: 0.7, offset: SIMD3<Float>(2.7, -14.0, 0.0)),
        WaveConfig(scale: 0.4, offset: SIMD3<Float>(4.3, -10.0, 0.0)),
    ]

    public private(set) var level: Int = 0
    private var slots: [Slot] = Array(repeating: Slot(), count: 5)

    public override func open(context: EffectTickContext) {
        retained = true
        slots = Array(repeating: Slot(), count: 5)
        level = 0
    }

    public override func close() {
        slots = Array(repeating: Slot(), count: 5)
        level = 0
    }

    public func setLevel(_ newLevel: Int) {
        guard (0...waves.count).contains(newLevel) else {
            return
        }

        if newLevel > level {
            for index in level..<newLevel {
                let config = waves[index]
                let emitter = STRParticle(position: position)
                emitter.load("from_the_abyss\\from_the_abyss_shadowball_create\\from_the_abyss_shadowball_create.str")
                emitter.scale = config.scale
                emitter.offset = config.offset
                emitter.renderMode = .screen
                slots[index] = Slot(emitter: emitter, phase: .create)
            }
        } else if newLevel < level {
            for index in stride(from: level - 1, through: newLevel, by: -1) {
                guard let previous = slots[index].emitter else {
                    continue
                }
                let dying = STRParticle(position: position)
                dying.load("from_the_abyss\\from_the_abyss_shadowball_die\\from_the_abyss_shadowball_die.str")
                dying.scale = previous.scale
                dying.offset = previous.offset
                dying.renderMode = .screen
                slots[index] = Slot(emitter: dying, phase: .die)
            }
        }

        level = newLevel
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for index in slots.indices {
            guard let emitter = slots[index].emitter else {
                continue
            }

            let worldOffset = ParticleMath.viewOffsetToEffectOffset(
                emitter.offset,
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            emitter.position = position + worldOffset
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

            switch slots[index].phase {
            case .die:
                if emitter.life < 0 {
                    slots[index] = Slot(emitter: nil, phase: .inactive)
                }
            case .create:
                if emitter.life < 0 {
                    let loopEmitter = STRParticle(position: position + worldOffset)
                    loopEmitter.load("from_the_abyss\\from_the_abyss_shadowball\\from_the_abyss_shadowball.str")
                    loopEmitter.isLooping = true
                    loopEmitter.scale = emitter.scale
                    loopEmitter.offset = emitter.offset
                    loopEmitter.renderMode = .screen
                    slots[index] = Slot(emitter: loopEmitter, phase: .loop)
                }
            case .loop, .inactive:
                break
            }
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        slots.compactMap { slot in
            slot.emitter?.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}

/// Overhead Eternal Slash combo counter STR (`ef_eternal_slash_count`).
@MainActor
public final class EternalSlashCountEffect: ParticleEffect {
    private var emitter: STRParticle?

    public override func open(context: EffectTickContext) {
        emitter = nil
        guard (1...5).contains(effectLevel) else {
            return
        }

        let particle = STRParticle(position: position)
        particle.load(String(format: "eternal_slash\\eternal_slash_count\\eternal_slash_count_%02d.str", effectLevel))
        particle.offset = SIMD3<Float>(0.0, -25.0, 0.0)
        particle.renderMode = .screen
        emitter = particle
    }

    public override func close() {
        emitter = nil
    }

    public override func evaluateIsAlive() -> Bool {
        guard let emitter else {
            return false
        }
        return emitter.life >= 0
    }

    public override func onProcess(context: EffectTickContext) {
        guard let emitter else {
            return
        }
        emitter.position = position + emitter.offset
        emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let emitter,
              let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
