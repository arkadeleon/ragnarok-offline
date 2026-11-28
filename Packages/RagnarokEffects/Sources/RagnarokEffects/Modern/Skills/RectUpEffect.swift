//
//  RectUpEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// 3x3 grid of rising, pulsing square light-wall columns (Power of Gaia).
@MainActor
public final class RectUpEffect: ParticleEffect {
    private struct CornerState {
        let particle: Particle
        var cornerAngle: Int
        var heightPhase: Int
        var colorPhase: Int
        var baseBlue: Int
        var maxHeight: Float
    }

    private var corners: [CornerState] = []
    private var particleLifetime: Int = 1880

    public override func open(context: EffectTickContext) {
        if effectID == .ef_power_of_gaia {
            events.append(
                ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\EF_FireWall.wav")
            )
        }

        guard effectID == .ef_power_of_gaia else {
            return
        }

        particleLifetime = 1880
        for z in stride(from: -5, to: 10, by: 5) {
            for x in stride(from: -5, to: 10, by: 5) {
                var columnIndex = 0
                for angle in stride(from: 45, through: 405, by: 90) {
                    let particle = Particle(position: position)
                    particle.offset = SIMD3<Float>(Float(x), 0, Float(z))
                    particle.effectID = effectID
                    particle.columnIndex = columnIndex
                    particle.rowIndex = 0
                    particle.groupIndex = 1
                    particle.animationParameter = 0
                    particle.alpha = 120
                    particle.scale = 3.5
                    particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                    particle.destinationBlend = EffectBlendFactor.one.rawValue
                    particle.setTexture("effect\\ring_yellow.tga")

                    corners.append(
                        CornerState(
                            particle: particle,
                            cornerAngle: angle,
                            heightPhase: Int.random(in: 0..<360),
                            colorPhase: 0,
                            baseBlue: Int.random(in: 0..<50) + 100,
                            maxHeight: 16.0
                        )
                    )
                    columnIndex += 1
                }
            }
        }
    }

    public override func close() {
        corners.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let cancelYaw = EffectSpace.rotationY(
            radians: -context.world.cameraYawDegrees / 180.0 * EffectSpace.clientPi
        )

        var previousEdge: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)

        for index in corners.indices {
            let particle = corners[index].particle
            particle.position = position + particle.offset

            let nextHeightPhase = corners[index].heightPhase + 1
            corners[index].heightPhase = nextHeightPhase < 360 ? nextHeightPhase : 0

            if particle.elapsedFrames > particleLifetime {
                particle.alpha = UInt8(clamping: Int(particle.alpha) - 2)
            }

            let sinHeight = EffectSpace.sine(degrees: corners[index].heightPhase)
            var height = corners[index].maxHeight * sinHeight * 0.35 + corners[index].maxHeight * 0.65
            if particle.elapsedFrames < 90 {
                height *= EffectSpace.sine(degrees: particle.elapsedFrames)
            }
            particle.animationParameter = height

            if effectID == .ef_power_of_gaia {
                let nextColorPhase = corners[index].colorPhase + 1
                corners[index].colorPhase = nextColorPhase < 360 ? nextColorPhase : 0
                let blueValue = Int(
                    EffectSpace.sine(degrees: corners[index].colorPhase) * 100.0
                        + Float(corners[index].baseBlue)
                )
                particle.setColor(255, 255, UInt8(clamping: blueValue))
            }

            particle.transform = cancelYaw

            let angle = corners[index].cornerAngle % 360
            let cornerX = particle.scale * EffectSpace.cosine(degrees: angle)
            let cornerZ = particle.scale * EffectSpace.sine(degrees: angle)
            let bottom = SIMD3<Float>(cornerX, 0, cornerZ)
            let top = SIMD3<Float>(cornerX, -height, cornerZ)

            if particle.columnIndex != 0 {
                particle.localVertices = (
                    previousEdge.1,
                    top,
                    previousEdge.0,
                    bottom
                )
            } else {
                particle.localVertices.1 = top
                particle.localVertices.3 = bottom
            }

            previousEdge = (bottom, top)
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
        for corner in corners where corner.particle.columnIndex != 0 {
            corner.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }
    }
}
