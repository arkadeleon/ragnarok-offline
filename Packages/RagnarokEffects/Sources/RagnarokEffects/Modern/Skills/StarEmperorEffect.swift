//
//  StarEmperorEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Expanding textured sphere burst and ground shockwave ring (`ef_novaexplosing`, `ef_star_emperor`).
@MainActor
public final class StarEmperorEffect: ParticleEffect {
    private struct SphereCell {
        let particle: Particle
        let u0: Float
        let u1: Float
        let v0: Float
        let v1: Float
    }

    private var sphereCells: [SphereCell] = []
    private var rings: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = (effectID == .ef_star_emperor) ? 60 : 30
        sphereCells.removeAll()
        rings.removeAll()

        buildSphere()
        buildRings()

        if effectID == .ef_star_emperor {
            events.append(ParticleEffectEvent(kind: .sound, frame: 1, text: "effect\\wizard_fire_pillar_a.wav"))
            events.append(ParticleEffectEvent(kind: .sound, frame: 31, text: "effect\\wizard_fire_pillar_b.wav"))
        }
    }

    public override func close() {
        sphereCells.removeAll()
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for cell in sphereCells {
            let particle = cell.particle
            let elapsed = particle.elapsedFrames
            let step: Int
            if effectID == .ef_star_emperor {
                let half = effectLifetime / 2
                step = half > elapsed ? (half - elapsed) : (elapsed - half)
            } else {
                step = elapsed + 1
            }

            let acceleration = -(1.15 / Float(effectLifetime))
            let size = acceleration * 0.5 * Float((step + 1) * step / 2) + Float(step) * 1.15
            let scaleMatrix = ParticleMath.makeScaleMatrix(size, size, size)
            let rotY = EffectSpace.rotationY(radians: Float(step) * 3.0 / 180.0 * EffectSpace.clientPi)
            particle.transform = rotY * scaleMatrix

            if effectID == .ef_star_emperor {
                let quarter = max(1, effectLifetime / 4)
                let factor = quarter > step ? step : (effectLifetime - step)
                particle.alpha = UInt8(max(0, min(255, factor * (255 / quarter))))
            } else {
                let half = max(1, effectLifetime / 2)
                let factor = half > elapsed ? step : (effectLifetime - step)
                particle.alpha = UInt8(max(0, min(255, factor * (255 / half))))
            }

            particle.position = position
            particle.elapsedFrames += 1
        }

        let ringRotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
        for particle in rings {
            let elapsed = particle.elapsedFrames
            let col = particle.columnIndex
            let startAngle = 36 * col
            let endAngle = 36 * (col + 1)

            let step: Int
            if effectID == .ef_star_emperor {
                let half = effectLifetime / 2
                step = half > elapsed ? (half - elapsed) : (elapsed - half)
            } else {
                step = elapsed + 1
            }

            let acceleration = -(1.75 / Float(effectLifetime))
            let outer = acceleration * 0.5 * Float((step + 1) * step / 2) + Float(step) * 1.75
            let inner: Float = outer > 12.0 ? (outer - 12.0) : 0.0

            let p0 = SIMD3<Float>(EffectSpace.cosine(degrees: startAngle) * outer, EffectSpace.sine(degrees: startAngle) * outer, 0.0)
            let p1 = SIMD3<Float>(EffectSpace.cosine(degrees: endAngle) * outer, EffectSpace.sine(degrees: endAngle) * outer, 0.0)
            let p2 = SIMD3<Float>(EffectSpace.cosine(degrees: startAngle) * inner, EffectSpace.sine(degrees: startAngle) * inner, 0.0)
            let p3 = SIMD3<Float>(EffectSpace.cosine(degrees: endAngle) * inner, EffectSpace.sine(degrees: endAngle) * inner, 0.0)

            particle.localVertices = (p0, p1, p2, p3)
            particle.transform = ringRotX

            if effectID == .ef_star_emperor {
                let quarter = max(1, effectLifetime / 4)
                let factor = quarter > step ? step : (effectLifetime - step)
                particle.alpha = UInt8(max(0, min(255, factor * (255 / quarter))))
            } else {
                let half = max(1, effectLifetime / 2)
                let factor = half > elapsed ? step : (effectLifetime - step)
                particle.alpha = UInt8(max(0, min(255, factor * (255 / half))))
            }

            particle.position = position
            particle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for cell in sphereCells where cell.particle.alpha > 0 {
            cell.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: cell.v0,
                uvBottom: cell.v1,
                uvLeft: cell.u0,
                uvRight: cell.u1
            )
        }
        for particle in rings where particle.alpha > 0 {
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: 0.0,
                uvRight: 0.25
            )
        }
    }

    private func buildSphere() {
        let basePoint = SIMD3<Float>(0, 0, -1)
        for row in 0..<6 {
            let v0 = min(1.0, max(0.0, Float(row) / 6.0))
            let v1 = min(1.0, max(0.0, Float(row + 1) / 6.0))
            let topPitch = (Float(row) * 30.0 - 90.0) / 180.0 * EffectSpace.clientPi
            let bottomPitch = (Float(row + 1) * 30.0 - 90.0) / 180.0 * EffectSpace.clientPi

            for col in 0..<12 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\star_emperor\\boom.tga")

                let u0 = min(1.0, max(0.0, Float(col) / 12.0))
                let u1 = min(1.0, max(0.0, Float(col + 1) / 12.0))
                let leftYaw = Float(col) * -30.0 / 180.0 * EffectSpace.clientPi
                let rightYaw = Float(col + 1) * -30.0 / 180.0 * EffectSpace.clientPi

                let m0 = EffectSpace.rotationY(radians: leftYaw) * EffectSpace.rotationX(radians: topPitch)
                let m1 = EffectSpace.rotationY(radians: rightYaw) * EffectSpace.rotationX(radians: topPitch)
                let m2 = EffectSpace.rotationY(radians: leftYaw) * EffectSpace.rotationX(radians: bottomPitch)
                let m3 = EffectSpace.rotationY(radians: rightYaw) * EffectSpace.rotationX(radians: bottomPitch)

                particle.localVertices = (
                    EffectSpace.transformPoint(basePoint, by: m0),
                    EffectSpace.transformPoint(basePoint, by: m1),
                    EffectSpace.transformPoint(basePoint, by: m2),
                    EffectSpace.transformPoint(basePoint, by: m3)
                )

                sphereCells.append(SphereCell(particle: particle, u0: u0, u1: u1, v0: v0, v1: v1))
            }
        }
    }

    private func buildRings() {
        for col in 0..<10 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.groupIndex = 1
            particle.columnIndex = col
            particle.rowIndex = 0
            particle.setTexture("effect\\star_emperor\\ring_white.tga")
            rings.append(particle)
        }
    }
}
