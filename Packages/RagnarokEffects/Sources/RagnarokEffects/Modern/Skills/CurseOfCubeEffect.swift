//
//  CurseOfCubeEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Three-phase red/blue Curse of Cube STR controller (`ef_npc_curse_of_red_cube`, `ef_npc_curse_of_blue_cube`).
@MainActor
public final class CurseOfCubeEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var spawnPhase: Int = 0

    public override func open(context: EffectTickContext) {
        retained = true
        emitters.removeAll()
        spawnStart()
        spawnPhase = emitters.isEmpty ? 0 : 1
    }

    public override func close() {
        emitters.removeAll()
    }

    public func restartWithShock() {
        emitters.removeAll()
        spawnShock()
        spawnPhase = 3
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists && !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        let viewOffset = ParticleMath.viewOffsetToEffectOffset(
            SIMD3<Float>(0.0, -10.0, 0.0),
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )
        let shifted = position + viewOffset

        for emitter in emitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        emitters.removeAll { $0.life < 0 }

        if spawnPhase == 1 && emitters.isEmpty {
            spawnLoop()
            if !emitters.isEmpty {
                spawnPhase = 2
            }
        }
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

    private func spawnStart() {
        let prefix = (effectID == .ef_npc_curse_of_blue_cube)
            ? "NPC_CURSE_OF_BLUE_CUBE\\npc_cur_b_cube\\npc_cur_b_cube"
            : "NPC_CURSE_OF_RED_CUBE\\npc_cur_r_cube\\npc_cur_r_cube"

        let bottom = STRParticle(position: position)
        bottom.load("\(prefix)_bottom_start.str")
        bottom.renderMode = .screen

        let cube = STRParticle(position: position)
        cube.load("\(prefix)_start.str")
        cube.renderMode = .screen

        emitters = [bottom, cube]
    }

    private func spawnLoop() {
        let prefix = (effectID == .ef_npc_curse_of_blue_cube)
            ? "NPC_CURSE_OF_BLUE_CUBE\\npc_cur_b_cube\\npc_cur_b_cube"
            : "NPC_CURSE_OF_RED_CUBE\\npc_cur_r_cube\\npc_cur_r_cube"

        let bottom = STRParticle(position: position)
        bottom.load("\(prefix)_bottom_loop.str")
        bottom.isLooping = true
        bottom.renderMode = .screen

        let cube = STRParticle(position: position)
        cube.load("\(prefix)_loop.str")
        cube.isLooping = true
        cube.renderMode = .screen

        emitters = [bottom, cube]
    }

    private func spawnShock() {
        let path = (effectID == .ef_npc_curse_of_blue_cube)
            ? "NPC_CURSE_OF_BLUE_CUBE\\npc_cur_b_shock\\npc_cur_b_shock.str"
            : "NPC_CURSE_OF_RED_CUBE\\npc_cur_r_shock\\npc_cur_r_shock.str"

        let shock = STRParticle(position: position)
        shock.load(path)
        shock.renderMode = .screen
        emitters = [shock]
    }
}
