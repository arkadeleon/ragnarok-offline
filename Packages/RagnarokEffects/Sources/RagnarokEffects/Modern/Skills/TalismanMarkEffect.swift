//
//  TalismanMarkEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Orbiting four-guardian Soul Ascetic talisman STR marks (`ef_unk_2355`).
@MainActor
public final class TalismanMarkEffect: ParticleEffect {
    private enum Phase {
        case start
        case loop
        case end
    }

    private struct MarkEntry {
        var emitter: STRParticle
        let symbolIndex: Int
        var angleDegrees: Int
        var phase: Phase
    }

    private let startPaths = [
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\blue_dragon_start.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\white_tiger_start.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\red_phoenix_start.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\black_tortoise_start.str",
    ]

    private let loopPaths = [
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\blue_dragon_loop.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\white_tiger_loop.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\red_phoenix_loop.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\black_tortoise_loop.str",
    ]

    private let endPaths = [
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\blue_dragon_end.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\white_tiger_end.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\red_phoenix_end.str",
        "SOUL_ASCETIC\\EFST_T_XXXX_GOD\\black_tortoise_end.str",
    ]

    private var entries: [MarkEntry] = []

    public override func open(context: EffectTickContext) {
        retained = true
        entries.removeAll()

        let count = effectLevel > 0 ? min(effectLevel, 4) : 0
        for index in 0..<count {
            let emitter = STRParticle(position: position)
            emitter.load(startPaths[index])
            emitter.renderMode = .screen
            let initialAngle = (index / 2 + (index % 2) * 2) * 90
            entries.append(
                MarkEntry(
                    emitter: emitter,
                    symbolIndex: index,
                    angleDegrees: initialAngle,
                    phase: .start
                )
            )
        }
    }

    public override func close() {
        entries.removeAll()
    }

    public func playEnd() {
        for index in entries.indices {
            let symbolIndex = entries[index].symbolIndex
            let emitter = STRParticle(position: position)
            emitter.load(endPaths[symbolIndex])
            emitter.renderMode = .screen
            entries[index].emitter = emitter
            entries[index].phase = .end
        }
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists && !entries.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        var nextEntries: [MarkEntry] = []
        nextEntries.reserveCapacity(entries.count)

        for var entry in entries {
            switch entry.phase {
            case .start:
                if entry.emitter.life < 0 {
                    let loopEmitter = STRParticle(position: position)
                    loopEmitter.load(loopPaths[entry.symbolIndex])
                    loopEmitter.isLooping = true
                    loopEmitter.renderMode = .screen
                    entry.emitter = loopEmitter
                    entry.phase = .loop
                }
            case .loop:
                entry.angleDegrees = (entry.angleDegrees + 1) % 360
            case .end:
                if entry.emitter.life < 0 {
                    continue
                }
            }

            let radians = Float(entry.angleDegrees) / 180.0 * EffectSpace.clientPi
            let viewOffset = SIMD3<Float>(cosf(radians) * 8.5, sinf(radians) * 8.5 - 20.0, 0.0)
            let worldOffset = ParticleMath.viewOffsetToEffectOffset(
                viewOffset,
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            entry.emitter.position = position + worldOffset
            entry.emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
            nextEntries.append(entry)
        }

        entries = nextEntries
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        entries.compactMap { entry in
            entry.emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}
