//
//  RainbowEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Seven-band arching rainbow 3D ribbon oriented to the initial camera yaw.
final class RainbowEffect: ParticleEffect {
    private struct BandSegment {
        let particle: Particle
        var angle: Float
        var angleParameter: Int
        var phaseParameter: Int
    }

    private var bands: [BandSegment] = []
    private var previousPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)

    override func open(context: EffectTickContext) {
        bands.removeAll()
        createBands(cameraYawDegrees: context.world.cameraYawDegrees)
        effectLifetime = 300
    }

    override func close() {
        bands.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        let counterYaw = EffectSpace.rotationY(
            radians: context.world.cameraYawDegrees / -180.0 * EffectSpace.clientPi
        )

        for index in bands.indices {
            bands[index].particle.position = position
            updateBand(at: index, counterYaw: counterYaw)
            bands[index].particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for segment in bands where segment.particle.columnIndex > 0 {
            let column = segment.particle.columnIndex
            segment.particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: Float(column - 1) / 21.0,
                uvBottom: Float(column) / 21.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        }
    }

    private func createBands(cameraYawDegrees: Float) {
        let phase = ((360 - Int(cameraYawDegrees)) % 360 + 360) % 360
        for row in 0..<7 {
            for column in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.groupIndex = 1
                particle.columnIndex = column
                particle.rowIndex = row
                particle.setTexture("effect\\alpha_center.tga")
                particle.alpha = 0
                particle.scale = 50.0

                bands.append(
                    BandSegment(
                        particle: particle,
                        angle: 0.0,
                        angleParameter: 180,
                        phaseParameter: phase
                    )
                )
            }
        }
    }

    private func updateBand(at index: Int, counterYaw: simd_float4x4) {
        let particle = bands[index].particle

        var alpha = Int(particle.alpha)
        if particle.elapsedFrames <= 180 {
            alpha += 1
        } else if particle.elapsedFrames <= 360 {
            alpha -= 1
        }
        alpha = max(0, min(alpha, 250))
        particle.alpha = UInt8(alpha)

        bands[index].angle += 1.0
        particle.transform = counterYaw

        let band = particle.rowIndex
        let step = Int(Float(bands[index].angleParameter) / 20.0)
        let angleIndex = Int(Float(step * particle.columnIndex) + bands[index].angle) % 360
        let cosAngle = EffectSpace.cosine(degrees: angleIndex)
        let sinAngle = EffectSpace.sine(degrees: angleIndex)
        let cosPhase = EffectSpace.cosine(degrees: bands[index].phaseParameter)
        let sinPhase = EffectSpace.sine(degrees: bands[index].phaseParameter)

        let outerRatio = 1.0 - Float(band) * 0.05
        let outerFlat = particle.scale * cosAngle * outerRatio
        let outerRise = particle.scale * sinAngle * outerRatio
        let outerPoint: SIMD3<Float> = [
            cosPhase * outerFlat,
            outerRise * 2.0,
            sinPhase * outerFlat,
        ]

        let innerRatio = 1.0 - Float(band + 1) * 0.05
        let innerFlat = particle.scale * cosAngle * innerRatio
        let innerRise = particle.scale * sinAngle * innerRatio
        let innerPoint: SIMD3<Float> = [
            cosPhase * innerFlat,
            innerRise * 2.0,
            sinPhase * innerFlat,
        ]

        if particle.columnIndex != 0 {
            particle.localVertices = (
                innerPoint,
                outerPoint,
                previousPoints.0,
                previousPoints.1
            )
        }

        previousPoints = (innerPoint, outerPoint)

        switch band {
        case 0:
            particle.setColor(255, 0, 0)
        case 1:
            particle.setColor(255, 126, 0)
        case 2:
            particle.setColor(255, 255, 0)
        case 3:
            particle.setColor(0, 255, 0)
        case 4:
            particle.setColor(0, 0, 255)
        case 5:
            particle.setColor(115, 50, 200)
        case 6:
            particle.setColor(255, 0, 255)
        default:
            break
        }
    }
}
