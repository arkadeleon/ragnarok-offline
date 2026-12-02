//
//  EffectResourceSwitcher.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Switches a looping STR effect into its closing STR effect upon trigger (`ef_kr_ice_pillar_loop`, `ef_kr_ice_pillar_loop_bottom`).
final class EffectResourceSwitcher: ParticleEffect {
    private(set) var sourceName: String = ""
    private(set) var targetName: String = ""
    private(set) var isSwitching: Bool = false

    private var activeEmitter: STRParticle?
    private var pendingTargetSpawn: Bool = false

    func setNames(source: String, target: String) {
        guard !source.isEmpty, !target.isEmpty else {
            return
        }
        sourceName = source
        targetName = target
        isSwitching = false
        pendingTargetSpawn = false

        let emitter = STRParticle(position: position)
        emitter.load(source)
        emitter.isLooping = true
        emitter.renderMode = .screen
        activeEmitter = emitter
        retained = true
    }

    func startSwitch() {
        guard let activeEmitter else {
            return
        }
        isSwitching = true
        activeEmitter.isLooping = false
        activeEmitter.holdLastFrame = true
        pendingTargetSpawn = true
    }

    func setDelay(_ milliseconds: Int) {
        activeEmitter?.delayMilliseconds = milliseconds
    }

    override func close() {
        activeEmitter = nil
        isSwitching = false
        pendingTargetSpawn = false
    }

    override func evaluateIsAlive() -> Bool {
        guard let activeEmitter else {
            return false
        }
        return retained || activeEmitter.life >= 0
    }

    override func onProcess(context: EffectTickContext) {
        guard let emitter = activeEmitter else {
            return
        }
        emitter.position = position
        emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

        if isSwitching && pendingTargetSpawn && emitter.life < 0 {
            pendingTargetSpawn = false
            isSwitching = false
            retained = false
            sourceName = targetName
            targetName = ""

            if !sourceName.isEmpty {
                let nextEmitter = STRParticle(position: position)
                nextEmitter.load(sourceName)
                nextEmitter.isLooping = false
                nextEmitter.renderMode = .screen
                activeEmitter = nextEmitter
            } else {
                activeEmitter = nil
            }
        }
    }

    override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let activeEmitter,
              let payload = activeEmitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
