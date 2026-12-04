//
//  CylinderEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import simd

/// Rotating 21-segment tapered cast cylinder (`ef_niflheim_cast_cylinder`).
final class CylinderEffect: ParticleEffect {
    private var segments: [Particle] = []

    override func open(context: EffectTickContext) {
        segments.removeAll()
        for col in 0..<21 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = col
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.angleY = 0.0
            if effectID == .ef_niflheim_cast_cylinder {
                particle.setTexture("effect\\nipelheim\\nipelheim_cast\\nip_cast.tga")
                particle.scale = 4.5
                particle.animationParameter = 25.0
                particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            }
            segments.append(particle)
        }
    }

    override func close() {
        segments.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        let pitchRadians = Float(70.0) / 180.0 * EffectSpace.clientPi
        let stepAngle: Float = 0.29919925

        for particle in segments {
            particle.position = position
            let radius = particle.scale
            let height = particle.animationParameter
            let baseAngle = particle.angleY
            let start = Float(particle.columnIndex) * stepAngle + baseAngle
            let end = start + stepAngle

            let frontBottom = SIMD3<Float>(cosf(start) * radius, 0.0, sinf(start) * radius)
            let frontTop = SIMD3<Float>(
                frontBottom.x + cosf(pitchRadians) * height * cosf(start),
                -sinf(pitchRadians) * height,
                frontBottom.z + cosf(pitchRadians) * height * sinf(start)
            )
            let backBottom = SIMD3<Float>(cosf(end) * radius, 0.0, sinf(end) * radius)
            let backTop = SIMD3<Float>(
                backBottom.x + cosf(pitchRadians) * height * cosf(end),
                -sinf(pitchRadians) * height,
                backBottom.z + cosf(pitchRadians) * height * sinf(end)
            )

            particle.localVertices = (frontTop, backTop, frontBottom, backBottom)
            particle.angleY = baseAngle + 0.052359872
        }
    }

    override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for particle in segments {
            let col = particle.columnIndex
            particle.collect(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(col) / 21.0,
                uvRight: Float(col + 1) / 21.0
            )
        }
    }
}
