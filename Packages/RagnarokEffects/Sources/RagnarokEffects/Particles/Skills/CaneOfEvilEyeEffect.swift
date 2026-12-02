//
//  CaneOfEvilEyeEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Eight surrounding evil-eye STR emitters firing periodic light beams inward (`ef_cane_of_evil_eye`).
final class CaneOfEvilEyeEffect: ParticleEffect {
    private enum Phase {
        case start
        case loop
        case end
    }

    private struct EyeEntry {
        var emitter: STRParticle
        let offset: SIMD3<Float>
        var phase: Phase
    }

    private struct LightEntry {
        var emitter: STRParticle
        let originOffset: SIMD3<Float>
        var phase: Phase
    }

    private var eyes: [EyeEntry] = []
    private var lights: [LightEntry] = []
    private var ticksSinceLastLightSpawn: Int = 0
    private var isFinishing: Bool = false

    override func open(context: EffectTickContext) {
        retained = true
        isFinishing = false
        eyes.removeAll()
        lights.removeAll()
        ticksSinceLastLightSpawn = 0

        let offsets: [SIMD3<Float>] = [
            [-20.0, -12.0, -20.0],
            [0.0, -12.0, -20.0],
            [20.0, -12.0, -20.0],
            [-20.0, -12.0, 0.0],
            [20.0, -12.0, 0.0],
            [-20.0, -12.0, 20.0],
            [0.0, -12.0, 20.0],
            [20.0, -12.0, 20.0],
        ]

        for offset in offsets {
            eyes.append(EyeEntry(emitter: makeEyeEmitter(phase: .start), offset: offset, phase: .start))
        }
        spawnLights()
    }

    override func close() {
        eyes.removeAll()
        lights.removeAll()
    }

    func finish() {
        guard !isFinishing else {
            return
        }
        isFinishing = true

        for index in eyes.indices {
            eyes[index].emitter = makeEyeEmitter(phase: .end)
            eyes[index].phase = .end
        }
        for index in lights.indices where lights[index].phase != .end {
            lights[index].emitter = makeLightEmitter(phase: .end)
            lights[index].phase = .end
        }
    }

    override func evaluateIsAlive() -> Bool {
        (actorExists || isFinishing) && (!eyes.isEmpty || !lights.isEmpty)
    }

    override func onProcess(context: EffectTickContext) {
        var nextEyes: [EyeEntry] = []
        nextEyes.reserveCapacity(eyes.count)
        for var entry in eyes {
            if entry.emitter.life < 0 {
                if entry.phase == .start {
                    entry.emitter = makeEyeEmitter(phase: .loop)
                    entry.phase = .loop
                } else {
                    continue
                }
            }
            entry.emitter.position = position + entry.offset
            entry.emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
            nextEyes.append(entry)
        }
        eyes = nextEyes

        ticksSinceLastLightSpawn += 1
        if ticksSinceLastLightSpawn >= 60 {
            ticksSinceLastLightSpawn = 0
            spawnLights()
        }

        var nextLights: [LightEntry] = []
        nextLights.reserveCapacity(lights.count)
        for var entry in lights {
            if entry.emitter.life < 0 {
                if entry.phase == .start || entry.phase == .loop {
                    entry.emitter = makeLightEmitter(phase: .end)
                    entry.phase = .end
                } else {
                    continue
                }
            }

            let from = position + entry.originOffset
            entry.emitter.transform.angle = ParticleMath.screenAngle(
                from: from,
                to: position,
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            let viewDelta = ParticleMath.effectDeltaToViewSpace(
                position - from,
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            entry.emitter.transform.scale = max(0.1, hypotf(viewDelta.x, viewDelta.y) * 0.04)
            entry.emitter.position = position
            entry.emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
            nextLights.append(entry)
        }
        lights = nextLights
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        for entry in eyes {
            if let payload = entry.emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        for entry in lights {
            if let payload = entry.emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }

    private func spawnLights() {
        for eye in eyes {
            let originOffset = SIMD3<Float>(eye.offset.x, eye.offset.y + 3.5, eye.offset.z)
            lights.append(LightEntry(emitter: makeLightEmitter(phase: .start), originOffset: originOffset, phase: .start))
        }
    }

    private func makeEyeEmitter(phase: Phase) -> STRParticle {
        let emitter = STRParticle(position: position)
        emitter.renderMode = .screen
        switch phase {
        case .start:
            emitter.load("NPC_CANE_OF_EVIL_EYE\\npc_cane_of_evil_eye\\npc_cane_of_evil_eye_start.str")
            emitter.isLooping = false
        case .loop:
            emitter.load("NPC_CANE_OF_EVIL_EYE\\npc_cane_of_evil_eye\\npc_cane_of_evil_eye.str")
            emitter.isLooping = true
        case .end:
            emitter.load("NPC_CANE_OF_EVIL_EYE\\npc_cane_of_evil_eye\\npc_cane_of_evil_eye_end.str")
            emitter.isLooping = false
        }
        return emitter
    }

    private func makeLightEmitter(phase: Phase) -> STRParticle {
        let emitter = STRParticle(position: position)
        emitter.renderMode = .screen
        switch phase {
        case .start:
            emitter.load("NPC_CANE_OF_EVIL_EYE\\npc_cane_of_evil_eye_light\\npc_cane_of_evil_eye_light_03c_start.str")
        case .loop:
            emitter.load("NPC_CANE_OF_EVIL_EYE\\npc_cane_of_evil_eye_light_loop\\npc_cane_of_evil_eye_light_03c_loop.str")
        case .end:
            emitter.load("NPC_CANE_OF_EVIL_EYE\\npc_cane_of_evil_eye_light\\npc_cane_of_evil_eye_light_03c_end.str")
        }
        return emitter
    }
}
