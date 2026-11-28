//
//  RandomOptEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Three-layer rotating vertical light pillar marking random-option dropped items.
@MainActor
public final class RandomOptEffect: ParticleEffect {
    private struct PillarSegmentState {
        let particle: Particle
        var angle: Float
    }

    private var segments: [PillarSegmentState] = []
    private var previousBottom: SIMD3<Float> = .zero
    private var previousTop: SIMD3<Float> = .zero

    public func setColor(_ red: UInt8, _ green: UInt8, _ blue: UInt8) {
        for segment in segments {
            segment.particle.setColor(red, green, blue)
        }
    }

    public func setParticleTexture(_ path: String) {
        for segment in segments {
            segment.particle.setTexture(path)
        }
    }

    public override func open(context: EffectTickContext) {
        let angleStep = 18 // Int(360.0 / 20.0)
        var ring = 0
        var baseAngle = 0
        var alpha = 50

        while alpha > 20 {
            let level = Float(ring)
            let tilt = Int(level * 0.5 + 90.0)

            for segmentIndex in 0...21 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\alpha_down.tga")
                particle.effectID = effectID
                particle.rowIndex = ring
                particle.columnIndex = segmentIndex
                particle.groupIndex = 3
                particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
                particle.alpha = UInt8(clamping: alpha)
                particle.setColor(100, 100, 255)

                var speedParameter = 100.0 - level * 10.0
                var scale = level * 0.2 + 0.5

                switch effectID {
                case .ef_dropitem_pink:
                    particle.setColor(255, 200, 255)
                    speedParameter = 120.0 - level * 12.0
                    scale = level * 0.24 + 0.6
                case .ef_unk_1187:
                    particle.setColor(192, 192, 192)
                case .ef_unk_1188:
                    particle.setColor(0, 100, 150)
                case .ef_dropitem_yellow:
                    particle.setColor(255, 255, 128)
                case .ef_dropitem_purple:
                    particle.setColor(128, 0, 255)
                case .ef_unk_1191:
                    particle.setColor(255, 128, 0)
                default:
                    break
                }

                particle.scale = scale

                let height = EffectSpace.sine(degrees: segmentIndex * 9) * speedParameter
                let angle = (angleStep * segmentIndex + baseAngle) % 360
                let spread = height * EffectSpace.cosine(degrees: tilt)
                let lift = height * EffectSpace.sine(degrees: tilt)
                let cosine = EffectSpace.cosine(degrees: angle)
                let sine = EffectSpace.sine(degrees: angle)

                let bottom = SIMD3<Float>(scale * cosine, 0.0, scale * sine)
                let top = SIMD3<Float>(
                    bottom.x + spread * cosine,
                    -lift,
                    bottom.z + spread * sine
                )

                var vertices = particle.localVertices
                vertices.3 = bottom
                vertices.1 = top
                if segmentIndex != 0 {
                    vertices.0 = previousTop
                    vertices.2 = previousBottom
                }
                particle.localVertices = vertices

                previousBottom = bottom
                previousTop = top

                segments.append(PillarSegmentState(
                    particle: particle,
                    angle: Float(baseAngle)
                ))
            }

            ring += 1
            baseAngle += 120
            alpha -= 10
        }
    }

    public override func close() {
        segments.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for index in segments.indices {
            let particle = segments[index].particle
            particle.position = position

            let degrees = Int(Float(particle.rowIndex) + segments[index].angle + 3.0)
            segments[index].angle = Float(degrees)
            particle.transform = EffectSpace.rotationY(radians: Float(degrees) / 180.0 * EffectSpace.clientPi)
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
        for segment in segments {
            let column = segment.particle.columnIndex
            guard column > 0 else {
                continue
            }
            segment.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(column - 1) / 21.0,
                uvRight: Float(column) / 21.0,
                depthTest: true
            )
        }
    }
}
