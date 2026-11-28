//
//  DropItemEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Looping colored STR beacon marking dropped items on the ground.
@MainActor
public final class DropItemEffect: ParticleEffect {
    private var emitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        let (mainPath, bottomPath, soundName) = assetConfiguration(for: effectID)

        let mainEmitter = STRParticle(position: position)
        mainEmitter.load(mainPath)
        mainEmitter.isLooping = true
        mainEmitter.renderMode = .screen

        let bottomEmitter = STRParticle(position: position)
        bottomEmitter.load(bottomPath)
        bottomEmitter.isLooping = true
        bottomEmitter.renderMode = .screen

        emitters = [mainEmitter, bottomEmitter]
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "wav\\effect\\\(soundName)"))
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for emitter in emitters {
            emitter.position = position
            emitter.process(assets: context.assets)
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

    private func assetConfiguration(for effectID: EffectID) -> (main: String, bottom: String, sound: String) {
        switch effectID {
        case .ef_dropitem_blue:
            return (
                "new_dropitem\\dropitem_blue\\dropitem_blue\\dropitem_blue.str",
                "new_dropitem\\dropitem_blue\\dropitem_blue_bottom\\dropitem_blue_bottom.str",
                "drop_blue.wav"
            )
        case .ef_dropitem_green:
            return (
                "new_dropitem\\dropitem_green\\dropitem_green\\dropitem_green.str",
                "new_dropitem\\dropitem_green\\dropitem_green_bottom\\dropitem_green_bottom.str",
                "drop_green.wav"
            )
        case .ef_dropitem_red:
            return (
                "new_dropitem\\dropitem_red\\dropitem_red\\dropitem_red.str",
                "new_dropitem\\dropitem_red\\dropitem_red_bottom\\dropitem_red_bottom.str",
                "drop_red.wav"
            )
        case .ef_dropitem_purple:
            return (
                "new_dropitem\\dropitem_purple\\dropitem_purple\\dropitem_purple.str",
                "new_dropitem\\dropitem_purple\\dropitem_purple_bottom\\dropitem_purple_bottom.str",
                "drop_purple.wav"
            )
        case .ef_dropitem_yellow:
            return (
                "new_dropitem\\dropitem_yellow\\dropitem_yellow\\dropitem_yellow.str",
                "new_dropitem\\dropitem_yellow\\dropitem_yellow_bottom\\dropitem_yellow_bottom.str",
                "drop_yellow.wav"
            )
        default:
            return (
                "new_dropitem\\dropitem_pink\\dropitem_pink\\dropitem_pink.str",
                "new_dropitem\\dropitem_pink\\dropitem_pink_bottom\\dropitem_pink_bottom.str",
                "drop_pink.wav"
            )
        }
    }
}
