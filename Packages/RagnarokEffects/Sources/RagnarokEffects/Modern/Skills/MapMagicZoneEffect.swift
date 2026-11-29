//
//  MapMagicZoneEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rotating magic circle ground zone with pulsing petals and spiraling ribbons.
public final class MapMagicZoneEffect: ParticleEffect {
    private struct ZoneParticle {
        let particle: Particle
        var angle: Float = 0
        var angleParameter: Int = 0
        var speedParameter: Float = 0
        var phaseParameter: Int = 0
    }

    private var spinners: [ZoneParticle] = []
    private var petals: [ZoneParticle] = []
    private var ribbon: [ZoneParticle] = []
    private var previousPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)

    public override func open(context: EffectTickContext) {
        spinners.removeAll()
        petals.removeAll()
        ribbon.removeAll()
        previousPoints = (.zero, .zero)

        addSpinner(kind: 0)
        addSpinner(kind: 1)
        addPetals()
        addRibbon()
    }

    public override func close() {
        spinners.removeAll()
        petals.removeAll()
        ribbon.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let translation = ParticleMath.makeTranslationMatrix(position)

        for index in spinners.indices {
            spinners[index].particle.position = position
            spinners[index].particle.elapsedFrames += 1
            spinners[index].particle.transform = translation
            updateSpinner(at: index)
        }

        for index in petals.indices {
            petals[index].particle.position = position
            petals[index].particle.elapsedFrames += 1
            petals[index].particle.transform = translation
            updatePetal(at: index)
        }

        for index in ribbon.indices {
            ribbon[index].particle.position = position
            ribbon[index].particle.elapsedFrames += 1
            ribbon[index].particle.transform = translation
            updateRibbon(at: index)
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for item in spinners {
            item.particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            item.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: true,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        }

        for item in petals {
            item.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: true,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        }

        for item in ribbon where item.particle.columnIndex > 0 {
            let segment = item.particle.columnIndex
            item.particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            item.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: true,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(segment - 1) / 21.0,
                uvRight: Float(segment) / 21.0,
                depthTest: true
            )
        }
    }

    private func addSpinner(kind: Int) {
        let particle = Particle(position: position)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1

        var angle: Float = 0
        if kind == 0 {
            particle.setTexture("effect\\mjin2.tga")
            angle = 0.0
            particle.alpha = 200
            particle.animationParameter = -0.5
        } else if kind == 1 {
            particle.setTexture("effect\\mjin.tga")
            angle = 45.0
            particle.alpha = 50
            particle.animationParameter = -0.4
        }
        particle.scale = 30.0

        spinners.append(ZoneParticle(particle: particle, angle: angle, phaseParameter: 0))
    }

    private func addPetals() {
        for index in 0..<2 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.groupIndex = 1
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.setTexture("effect\\pikapika2.bmp")
            particle.scale = 46.0
            particle.alpha = 25
            particle.animationParameter = -1.0

            petals.append(ZoneParticle(particle: particle, angle: 0.0, phaseParameter: index * 180))
        }
    }

    private func addRibbon() {
        for row in 0..<3 {
            for segment in 0...21 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\ring_blue.tga")
                particle.effectID = effectID
                particle.groupIndex = 3
                particle.columnIndex = segment
                particle.rowIndex = row
                particle.alpha = 50
                particle.scale = Float(row) * 0.2 + 12.9
                particle.animationParameter = 0.0

                ribbon.append(
                    ZoneParticle(
                        particle: particle,
                        angle: Float(row * 90),
                        angleParameter: 315,
                        speedParameter: 15.0 - Float(row + row),
                        phaseParameter: 55 - row * 5
                    )
                )
            }
        }
    }

    private func updateSpinner(at index: Int) {
        let angle = Int(spinners[index].angle + 1.0)
        spinners[index].angle = Float(angle % 360)

        let scale = spinners[index].particle.scale
        let phase = spinners[index].phaseParameter
        let y = spinners[index].particle.animationParameter
        let radius = (EffectSpace.sine(degrees: phase) + 1.0) * (scale * 0.1) + scale * 0.8

        var corners = (SIMD3<Float>.zero, SIMD3<Float>.zero, SIMD3<Float>.zero, SIMD3<Float>.zero)
        corners.0 = cornerPoint(angle: (angle + 0) % 360, radius: radius, y: y)
        corners.1 = cornerPoint(angle: (angle + 90) % 360, radius: radius, y: y)
        corners.2 = cornerPoint(angle: (angle + 180) % 360, radius: radius, y: y)
        corners.3 = cornerPoint(angle: (angle + 270) % 360, radius: radius, y: y)

        spinners[index].particle.localVertices = (corners.0, corners.1, corners.3, corners.2)
    }

    private func updatePetal(at index: Int) {
        let angle = petals[index].particle.columnIndex * 23
        petals[index].phaseParameter = (petals[index].phaseParameter + 3) % 360

        let scale = petals[index].particle.scale
        let phase = petals[index].phaseParameter
        let y = petals[index].particle.animationParameter
        let radius = (EffectSpace.sine(degrees: phase) + 1.0) * (scale * 0.1) + scale * 0.8

        var corners = (SIMD3<Float>.zero, SIMD3<Float>.zero, SIMD3<Float>.zero, SIMD3<Float>.zero)
        corners.0 = cornerPoint(angle: (angle + 0) % 360, radius: radius, y: y)
        corners.1 = cornerPoint(angle: (angle + 90) % 360, radius: radius, y: y)
        corners.2 = cornerPoint(angle: (angle + 180) % 360, radius: radius, y: y)
        corners.3 = cornerPoint(angle: (angle + 270) % 360, radius: radius, y: y)

        petals[index].particle.localVertices = (corners.0, corners.1, corners.3, corners.2)
    }

    private func updateRibbon(at index: Int) {
        let row = ribbon[index].particle.rowIndex
        let nextAngle = Int(Float(row) + ribbon[index].angle + 3.0) % 360
        ribbon[index].angle = Float(nextAngle)

        let segment = ribbon[index].particle.columnIndex
        let wave = EffectSpace.sine(degrees: segment * 9) * ribbon[index].speedParameter
        let step = Int(Float(ribbon[index].angleParameter) / 20.0)
        let angle = Int(Float(step * segment) + ribbon[index].angle) % 360
        let phase = ribbon[index].phaseParameter
        let flat = wave * EffectSpace.cosine(degrees: phase)
        let rise = wave * EffectSpace.sine(degrees: phase)
        let offsetX = flat * EffectSpace.cosine(degrees: angle)
        let offsetZ = flat * EffectSpace.sine(degrees: angle)

        let scale = ribbon[index].particle.scale
        let innerX = scale * EffectSpace.cosine(degrees: angle)
        let innerZ = scale * EffectSpace.sine(degrees: angle)
        let outerPoint = SIMD3<Float>(innerX + offsetX, -rise, innerZ + offsetZ)
        let innerPoint = SIMD3<Float>(innerX, 0.0, innerZ)

        var vertices = ribbon[index].particle.localVertices
        vertices.1 = outerPoint
        vertices.3 = innerPoint
        if segment != 0 {
            vertices.0 = previousPoints.1
            vertices.2 = previousPoints.0
        }
        ribbon[index].particle.localVertices = vertices

        previousPoints = (innerPoint, outerPoint)
    }

    private func cornerPoint(angle: Int, radius: Float, y: Float) -> SIMD3<Float> {
        SIMD3<Float>(
            radius * EffectSpace.cosine(degrees: angle),
            y,
            radius * EffectSpace.sine(degrees: angle)
        )
    }
}
