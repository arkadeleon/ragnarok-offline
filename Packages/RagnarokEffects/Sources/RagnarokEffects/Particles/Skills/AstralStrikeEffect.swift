//
//  AstralStrikeEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Initial astral impact followed by periodic randomized sub-strikes (`ef_astral_strike`).
final class AstralStrikeEffect: ParticleEffect {
    private var initialEmitters: [STRParticle] = []
    private var subEmitters: [STRParticle] = []

    override func open(context: EffectTickContext) {
        initialEmitters.removeAll()
        subEmitters.removeAll()

        let bottom = STRParticle(position: position)
        bottom.load("astralstrike\\astralstrike_bottom\\astralstrike_bottom.str")
        bottom.renderMode = .screen

        let main = STRParticle(position: position)
        main.load("astralstrike\\astralstrike\\astralstrike.str")
        main.renderMode = .screen

        initialEmitters = [bottom, main]
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\AG_ASTRAL_STRIKE1.wav"))
    }

    override func close() {
        initialEmitters.removeAll()
        subEmitters.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        for emitter in initialEmitters {
            emitter.position = position
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        initialEmitters.removeAll { $0.life < 0 }

        if initialEmitters.isEmpty && actorExists {
            let intervals = [11, 11, 11, 9, 9, 9, 7, 7, 7, 5]
            let ranges: [Float] = [5, 5, 5, 7, 7, 7, 9, 9, 9, 11]
            let clampedIndex = max(0, min(max(1, effectLevel) - 1, intervals.count - 1))
            let interval = intervals[clampedIndex]
            let span = ranges[clampedIndex] * EffectSpace.worldToEffectScale

            if frame % interval == 0 {
                let offsetX = Float.random(in: (-span * 0.5)...(span * 0.5))
                let offsetZ = Float.random(in: (-span * 0.5)...(span * 0.5))
                let strikePosition: SIMD3<Float> = [
                    position.x + offsetX,
                    position.y,
                    position.z + offsetZ,
                ]
                let variant = Int.random(in: 1...3)
                let bottomPath = "astralstrike\\astralstrike_sub_\(variant)_bottom\\astralstrike_sub_\(variant)_bottom.str"
                let mainPath = "astralstrike\\astralstrike_sub_\(variant)\\astralstrike_sub_\(variant).str"

                let subBottom = STRParticle(position: strikePosition)
                subBottom.load(bottomPath)
                subBottom.renderMode = .screen

                let subMain = STRParticle(position: strikePosition)
                subMain.load(mainPath)
                subMain.renderMode = .screen

                subEmitters.append(subBottom)
                subEmitters.append(subMain)

                events.append(ParticleEffectEvent(kind: .sound, frame: frame + 1, text: "effect\\AG_ASTRAL_STRIKE2.wav"))
            }
        }

        for emitter in subEmitters {
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        subEmitters.removeAll { $0.life < 0 }
    }

    override func collectSTRPayloads(context: EffectRenderContext) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        for emitter in initialEmitters {
            if let payload = emitter.makeRenderPayload(context: context) {
                payloads.append(payload)
            }
        }
        for emitter in subEmitters {
            if let payload = emitter.makeRenderPayload(context: context) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}
