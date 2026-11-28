//
//  AMachineEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Three-state Meister A-Machine STR controller (`ef_a_machine`).
@MainActor
public final class AMachineEffect: ParticleEffect {
    public private(set) var state: Int = 0
    private var stateEmitters: [Int : STRParticle] = [:]

    public override func open(context: EffectTickContext) {
        retained = true
        state = 0
        stateEmitters.removeAll()

        let attackWaiting = STRParticle(position: position)
        attackWaiting.load("a_machine\\a_machine\\a_machine_attack_waiting.str")
        attackWaiting.renderMode = .screen
        stateEmitters[0] = attackWaiting

        let attack = STRParticle(position: position)
        attack.load("a_machine\\a_machine\\a_machine_attack.str")
        attack.renderMode = .screen
        stateEmitters[1] = attack

        let waiting = STRParticle(position: position)
        waiting.load("a_machine\\a_machine\\a_machine_waiting.str")
        waiting.isLooping = true
        waiting.renderMode = .screen
        stateEmitters[2] = waiting
    }

    public override func close() {
        stateEmitters.removeAll()
    }

    public func playAttack() {
        setState(1)
    }

    public func setState(_ newState: Int) {
        guard let emitter = stateEmitters[newState] else {
            return
        }
        emitter.load(emitter.strPath)
        emitter.isLooping = (newState == 2)
        state = newState
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        guard let emitter = stateEmitters[state] else {
            return
        }

        let viewOffset = ParticleMath.viewOffsetToEffectOffset(
            SIMD3<Float>(0.0, -8.0, 0.0),
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )
        emitter.position = position + viewOffset
        emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

        if emitter.life < 0 {
            setState(2)
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let emitter = stateEmitters[state],
              let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
