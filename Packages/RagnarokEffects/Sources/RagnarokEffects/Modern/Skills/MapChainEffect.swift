//
//  MapChainEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rotating 3D chain-ring bands with pulsing additive glow overlays.
@MainActor
public final class MapChainEffect: ParticleEffect {
    private struct ChainSegment {
        let particle: Particle
        var angle: Float
        var angleStep: Float
        var tilt: Int
        var halfWidth: Float
        var arcSweep: Int
    }

    private var segments: [ChainSegment] = []
    private var lastCorners: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
    private var needsResetOnOpen: Bool = false

    private static let tiltAngles: [Int] = [25, 50, 95, 120, 165]

    public override func open(context: EffectTickContext) {
        for tilt in Self.tiltAngles {
            createChainBand(tilt: tilt)
        }
        if needsResetOnOpen {
            needsResetOnOpen = false
            resetParticles()
        }
    }

    public override func close() {
        segments.removeAll()
    }

    public override func resetParticles() {
        guard !segments.isEmpty else {
            needsResetOnOpen = true
            return
        }
        for index in segments.indices {
            let particle = segments[index].particle
            particle.position = position
            segments[index].halfWidth = areaSize
            particle.scale = scaleParameter
            particle.alpha = UInt8(clamping: Int(baseAlpha))
            particle.animationParameter = heights[0]
            segments[index].angleStep = heights[1]
            particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
            particle.destinationBlend = EffectBlendFactor.one.rawValue
            particle.localVertices = (
                SIMD3<Float>(-1, 1, 1),
                SIMD3<Float>(1, 1, 1),
                SIMD3<Float>(-1, -1, 1),
                SIMD3<Float>(1, -1, 1)
            )
            particle.elapsedFrames = 0
        }
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let cancelYaw = EffectSpace.rotationY(
            radians: -context.world.cameraYawDegrees / 180.0 * EffectSpace.clientPi
        )

        for index in segments.indices {
            let particle = segments[index].particle
            particle.position = position

            var angle = segments[index].angle + segments[index].angleStep
            if angle >= 360.0 {
                angle -= 360.0
            } else if angle < 0.0 {
                angle += 360.0
            }
            segments[index].angle = angle

            if particle.rowIndex > 5 {
                let delta = particle.elapsedFrames % 600 <= 250 ? 3 : -3
                particle.alpha = UInt8(clamping: Int(particle.alpha) + delta)
            }

            particle.transform = cancelYaw

            let segment = particle.columnIndex
            let degreeIndex = (Int(Float(segments[index].arcSweep) / 20.0) * segment + Int(angle)) % 360
            let tilt = segments[index].tilt

            let sinIndex = EffectSpace.sine(degrees: degreeIndex)
            let cosIndex = EffectSpace.cosine(degrees: degreeIndex)
            let sinTilt = EffectSpace.sine(degrees: tilt)
            let cosTilt = EffectSpace.cosine(degrees: tilt)

            let centerX = (sinTilt * particle.scale) * cosIndex
            let centerY = particle.scale * sinIndex
            let centerZ = (particle.scale * cosTilt) * cosIndex

            let halfWidth = segments[index].halfWidth
            let sideX = halfWidth * cosTilt
            let sideZ = -sinTilt * halfWidth

            let top = SIMD3<Float>(
                centerX - sideX,
                centerY + particle.animationParameter,
                centerZ - sideZ
            )
            let bottom = SIMD3<Float>(
                centerX + sideX,
                centerY + particle.animationParameter,
                centerZ + sideZ
            )

            if segment != 0 {
                particle.localVertices = (
                    lastCorners.1,
                    top,
                    lastCorners.0,
                    bottom
                )
            } else {
                particle.localVertices.1 = top
                particle.localVertices.3 = bottom
            }

            lastCorners = (bottom, top)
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
        for segment in segments where segment.particle.columnIndex > 0 {
            let particle = segment.particle
            if particle.rowIndex < 6 {
                particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            }
            let col = particle.columnIndex
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(col - 1) / 21.0,
                uvRight: Float(col) / 21.0,
                depthTest: true
            )
        }
    }

    private func createChainBand(tilt: Int) {
        let passes: [(startRow: Int, dstBlend: EffectBlendFactor)] = [
            (0, .oneMinusSourceAlpha),
            (6, .one),
        ]

        for pass in passes {
            var row = pass.startRow
            for startAngle in stride(from: 0, to: 360, by: 60) {
                for segment in 0..<21 {
                    let particle = Particle(position: position)
                    particle.effectID = effectID
                    particle.rowIndex = row
                    particle.columnIndex = segment
                    particle.groupIndex = 1
                    particle.scale = 14.0
                    particle.alpha = 255
                    particle.animationParameter = -14.0
                    particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                    particle.destinationBlend = pass.dstBlend.rawValue
                    particle.setTexture("effect\\hero_005.tga")

                    segments.append(
                        ChainSegment(
                            particle: particle,
                            angle: Float(startAngle),
                            angleStep: 1.0,
                            tilt: tilt,
                            halfWidth: 10.0,
                            arcSweep: 60
                        )
                    )
                }
                row += 1
            }
        }
    }
}
