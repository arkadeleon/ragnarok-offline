//
//  GlassWallEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Four-sided oscillating blue glass barrier panels paired with `SafetyWall.str`.
final class GlassWallEffect: ParticleEffect {
    private struct Panel {
        let particle: Particle
        var angle: Float
        var speed: Float
        var height: Float
        var fadeStep: Float
        var fadeFrame: Int
        var maxAlpha: Int
        var oscillationPeriod: Int
    }

    private var panels: [Panel] = []
    private var safetyWallSTR: STRParticle?

    override func open(context: EffectTickContext) {
        effectLifetime = 9999
        panels.removeAll()

        var angle = 180
        if let ownerObjectID,
           let targetState = context.world.targetState(for: ownerObjectID) {
            angle = Int(180.0 - targetState.facingAngle)
            if angle < 0 {
                angle += 360
            }
        }

        let depth: Float = 2.6
        let scale: Float = 3.0

        addPanel(angle: Float(angle + 90), scale: scale, offset: [0.0, 0.0, depth])
        addPanel(angle: Float(angle + 90), scale: scale, offset: [0.0, 0.0, -depth])
        addPanel(angle: Float(angle), scale: depth, offset: [scale, 0.0, 0.0])
        addPanel(angle: Float(angle), scale: depth, offset: [-scale, 0.0, 0.0])

        let str = STRParticle(position: position)
        str.load("SafetyWall.str")
        str.renderMode = .screen
        str.isLooping = false
        safetyWallSTR = str
    }

    override func close() {
        panels.removeAll()
        safetyWallSTR?.stop()
        safetyWallSTR = nil
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        for index in panels.indices {
            let particle = panels[index].particle
            let frame = particle.elapsedFrames
            let previousAlpha = Int(particle.alpha)

            panels[index].height += panels[index].speed
            if frame % panels[index].oscillationPeriod == 0 {
                panels[index].speed *= -1.0
            }

            if frame == panels[index].fadeFrame {
                let remaining = max(1, effectLifetime - frame)
                panels[index].fadeStep = Float(-(previousAlpha / remaining))
            }

            let rawAlpha = Int(Float(previousAlpha) + panels[index].fadeStep)
            let clampedAlpha = min(max(rawAlpha, 0), panels[index].maxAlpha)
            particle.alpha = UInt8(clampedAlpha)

            let translation = EffectSpace.makeTranslationMatrix(particle.position + particle.offset)
            let rotationY = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: Int(panels[index].angle)))
            particle.transform = translation * rotationY

            particle.elapsedFrames += 1
        }

        if let safetyWallSTR {
            safetyWallSTR.position = position
            safetyWallSTR.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for panel in panels {
            let particle = panel.particle
            guard particle.alpha > 0 else {
                continue
            }

            let width = particle.scale
            let top = -panel.height
            particle.localVertices = (
                [0.0, top, width],
                [0.0, top, -width],
                [0.0, 0.0, width],
                [0.0, 0.0, -width]
            )
            particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: true,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        }
    }

    override func collectSTRPayloads(context: EffectRenderContext) -> [STREffectRenderer.RenderPayload] {
        guard let safetyWallSTR,
              let payload = safetyWallSTR.makeRenderPayload(context: context) else {
            return []
        }
        return [payload]
    }

    private func addPanel(angle: Float, scale: Float, offset: SIMD3<Float>) {
        let particle = Particle(position: position)
        particle.setTexture("effect\\ring_blue.tga")
        particle.alpha = 0
        particle.scale = scale
        particle.offset = offset

        panels.append(
            Panel(
                particle: particle,
                angle: angle,
                speed: 0.25,
                height: 40.0,
                fadeStep: 30.0,
                fadeFrame: effectLifetime - 6,
                maxAlpha: 180,
                oscillationPeriod: 50
            )
        )
    }
}
