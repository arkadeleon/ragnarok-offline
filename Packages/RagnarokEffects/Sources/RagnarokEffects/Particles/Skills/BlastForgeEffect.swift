//
//  BlastForgeEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Retained forge field alternating between a looping idle aura and a 1-second blast pair (`ef_blast_forge`).
final class BlastForgeEffect: ParticleEffect {
    private var loopEmitters: [STRParticle] = []
    private var blastEmitters: [STRParticle] = []

    override func open(context: EffectTickContext) {
        retained = true
        loopEmitters.removeAll()
        blastEmitters.removeAll()

        let loopBottom = STRParticle(position: position)
        loopBottom.load("blast_forge\\blast_forge\\blast_forge_5s_bottom.str")
        loopBottom.isLooping = true
        loopBottom.renderMode = .screen

        let loopMain = STRParticle(position: position)
        loopMain.load("blast_forge\\blast_forge\\blast_forge_5s.str")
        loopMain.isLooping = true
        loopMain.renderMode = .screen

        loopEmitters = [loopBottom, loopMain]
        spawnBlastPair()
    }

    override func close() {
        loopEmitters.removeAll()
        blastEmitters.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        if frame > 0 && frame % 60 == 0 {
            spawnBlastPair()
        }

        let viewOffset = ParticleMath.viewOffsetToEffectOffset(
            SIMD3<Float>(0, -8.0, 0),
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )
        let shifted = position + viewOffset

        for emitter in loopEmitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }

        for emitter in blastEmitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        blastEmitters.removeAll { $0.life < 0 }
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        let active = blastEmitters.isEmpty ? loopEmitters : blastEmitters
        return active.compactMap { emitter in
            emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }

    private func spawnBlastPair() {
        let blastBottom = STRParticle(position: position)
        blastBottom.load("blast_forge\\blast_forge\\blast_forge_bottom.str")
        blastBottom.renderMode = .screen

        let blastMain = STRParticle(position: position)
        blastMain.load("blast_forge\\blast_forge\\blast_forge.str")
        blastMain.renderMode = .screen

        blastEmitters = [blastBottom, blastMain]
    }
}
