//
//  EffectResourceSwitcher.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Switches a looping STR effect into its closing STR effect upon trigger (`ef_unk_2472`, `ef_unk_2473`).
@MainActor
public final class EffectResourceSwitcher: ParticleEffect {
    public private(set) var sourceName: String = ""
    public private(set) var targetName: String = ""
    public private(set) var isSwitching: Bool = false

    private var activeEmitter: STRParticle?
    private var pendingTargetSpawn: Bool = false

    public func setNames(source: String, target: String) {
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

    public func startSwitch() {
        guard let activeEmitter else {
            return
        }
        isSwitching = true
        activeEmitter.isLooping = false
        activeEmitter.holdLastFrame = true
        pendingTargetSpawn = true
    }

    public func setDelay(_ milliseconds: Int) {
        activeEmitter?.delayMilliseconds = milliseconds
    }

    public override func close() {
        activeEmitter = nil
        isSwitching = false
        pendingTargetSpawn = false
    }

    public override func evaluateIsAlive() -> Bool {
        guard let activeEmitter else {
            return false
        }
        return retained || activeEmitter.life >= 0
    }

    public override func onProcess(context: EffectTickContext) {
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

    public override func collectSTRPayloads(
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
