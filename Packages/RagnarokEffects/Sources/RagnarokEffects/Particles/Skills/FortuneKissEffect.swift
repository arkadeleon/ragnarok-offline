//
//  FortuneKissEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Oscillating kiss-mark billboard anchored to a dancer skill target.
final class FortuneKissEffect: ParticleEffect {
    private var particle: Particle?
    private var angle: Int = 0
    private var verticalOffset: Float = 0.0
    private var widthOffset: Float = 0.0

    override func open(context: EffectTickContext) {
        let particle = Particle(position: position)
        particle.setTexture("effect\\kiss.bmp")
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.alpha = 255
        particle.scale = 1.0

        let drift = Int.random(in: 0..<5)
        verticalOffset = -5.0 - Float(drift)
        widthOffset = 0.0
        angle = Int.random(in: 0..<359)

        self.particle = particle
    }

    override func close() {
        particle = nil
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }

        particle.position = position

        angle += 1
        if angle > 360 {
            angle = 0
        }

        let cosine = EffectSpace.cosine(degrees: angle)
        verticalOffset -= cosine * 0.05
        widthOffset += cosine * 0.02

        let rotation = EffectSpace.rotationX(radians: EffectSpace.clientPi)
        let scale = EffectSpace.makeScaleMatrix(widthOffset + 10.0, 20.0, 1.0)
        let translation = EffectSpace.makeTranslationMatrix([0.0, verticalOffset, 0.0])
        particle.transform = translation * rotation * scale

        particle.elapsedFrames += 1
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        guard let particle else {
            return
        }

        particle.collect(
            into: &collector,
            context: context,
            usesTransformDirectly: false,
            uvTop: 0.0,
            uvBottom: 1.0,
            uvLeft: 0.0,
            uvRight: 1.0,
            depthTest: true
        )
    }
}
