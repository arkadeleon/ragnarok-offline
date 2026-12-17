//
//  SaintCastingEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import simd

/// Dual-layer pulsing 3D ribbon casting circle with per-effect color, blend, and lifetime themes.
final class SaintCastingEffect: ParticleEffect {
    private struct RingSegment {
        let particle: Particle
        var angle: Float
        var angleParameter: Int
        var speedParameter: Float
        var phaseParameter: Int
    }

    private var segments: [RingSegment] = []
    private var lastPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)

    override func open(context: EffectTickContext) {
        segments.removeAll()

        switch effectID {
        case .ef_beginspell, .ef_beginspell6, .ef_couplecasting, .ef_bluecasting, .ef_darkcasting, .ef_homuncasting, .ef_greencasting:
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\EF_BeginSpell.wav"))
        default:
            break
        }

        switch effectID {
        case .ef_beginspell:
            addRing(texture: "effect\\ring_yellow.tga", alpha: 0)
            addRing(texture: "effect\\ring_yellow.tga", alpha: 0)
        case .ef_aurablade:
            addRing(texture: "effect\\ring_white.tga", alpha: 0)
            addRing(texture: "effect\\ring_yellow.tga", alpha: 0)
        case .ef_bluecasting:
            addRing(texture: "effect\\ring_blue.tga", alpha: 0)
            addRing(texture: "effect\\ring_blue.tga", alpha: 0)
        case .ef_couplecasting, .ef_homuncasting:
            addRing(texture: "effect\\ring_red.tga", alpha: 45)
            addRing(texture: "effect\\ring_red.tga", alpha: 25)
        case .ef_darkcasting, .ef_darkcasting2:
            addRing(texture: "effect\\ring_black.tga", alpha: 0)
            addRing(texture: "effect\\ring_black.tga", alpha: 0)
        case .ef_beginspell6, .ef_greencasting:
            addRing(texture: "effect\\ring_white.tga", alpha: 0)
            addRing(texture: "effect\\ring_white.tga", alpha: 0)
        default:
            break
        }

        switch effectID {
        case .ef_beginspell, .ef_beginspell6:
            effectLifetime = 56
        case .ef_couplecasting:
            effectLifetime = 1000
        case .ef_aurablade, .ef_darkcasting, .ef_homuncasting, .ef_darkcasting2, .ef_greencasting:
            effectLifetime = 60
        default:
            break
        }
    }

    override func close() {
        segments.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        for index in segments.indices {
            segments[index].particle.position = position
            updateSegment(at: index)
            segments[index].particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for segment in segments where segment.particle.columnIndex > 0 {
            let particle = segment.particle
            if effectID == .ef_darkcasting || effectID == .ef_darkcasting2 {
                particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            }

            let column = particle.columnIndex
            particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(column - 1) / 21.0,
                uvRight: Float(column) / 21.0,
                depthTest: true
            )
        }
    }

    private func addRing(texture: String, alpha: Int) {
        for ring in 0..<4 {
            for segment in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.columnIndex = segment
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.setTexture(texture)
                particle.alpha = UInt8(clamping: alpha)
                particle.scale = 4.1
                particle.animationParameter = 0.0

                let baseAngle = Float(((ring + 2) * 90) % 360)
                var speedParameter: Float = 0.0

                switch effectID {
                case .ef_couplecasting:
                    particle.alpha = UInt8(clamping: Int(particle.alpha) + (3 - ring) * 45)
                    speedParameter = 20.0 - Float(ring)
                case .ef_aurablade:
                    particle.alpha = 0
                    particle.elapsedFrames = -5 * ring
                    speedParameter = 15.0 - Float(ring)
                case .ef_beginspell, .ef_beginspell6, .ef_bluecasting, .ef_darkcasting, .ef_homuncasting, .ef_darkcasting2, .ef_greencasting:
                    particle.alpha = 0
                    particle.elapsedFrames = -5 * ring
                    speedParameter = 20.0 - Float(ring)
                default:
                    break
                }

                applyRingColor(to: particle)

                segments.append(
                    RingSegment(
                        particle: particle,
                        angle: baseAngle,
                        angleParameter: 360,
                        speedParameter: speedParameter,
                        phaseParameter: 80
                    )
                )
            }
        }
    }

    private func applyRingColor(to particle: Particle) {
        switch effectID {
        case .ef_beginspell:
            particle.setColor(255, 255, 170)
        case .ef_couplecasting, .ef_homuncasting:
            particle.setColor(255, 89, 182)
        case .ef_bluecasting:
            particle.setColor(100, 100, 255)
        case .ef_darkcasting, .ef_darkcasting2:
            particle.setColor(50, 50, 50)
        case .ef_greencasting:
            particle.setColor(100, 255, 100)
        default:
            break
        }
    }

    private func updateSegment(at index: Int) {
        let particle = segments[index].particle
        guard particle.elapsedFrames > 0 else {
            return
        }

        var tilt = segments[index].phaseParameter - 1
        var scale = particle.scale + 0.07
        var alpha = Int(particle.alpha)
        if tilt < 10 {
            tilt = 10
            alpha = 0
        }

        if scale >= 4.0 {
            alpha -= 3
            if alpha <= 0 {
                alpha = 0
                if effectLifetime - 30 > particle.elapsedFrames {
                    tilt = effectID == .ef_aurablade ? 64 : 74
                    scale = 3.37
                }
            }
        } else if effectID == .ef_aurablade {
            alpha += 5
        } else {
            alpha += 10
        }

        particle.scale = scale
        segments[index].phaseParameter = tilt
        particle.alpha = UInt8(clamping: alpha)

        let ring = particle.rowIndex
        let wave = ring < 2
            ? (ring * 90 + particle.elapsedFrames) % 360
            : ((ring * 45 + particle.elapsedFrames) * 2) % 360
        let segment = particle.columnIndex
        let speed = segments[index].speedParameter
        let radius = speed * EffectSpace.sine(degrees: segment * 9) * 0.3 * EffectSpace.sine(degrees: wave) + speed

        let step = Int(Float(segments[index].angleParameter) / 20.0)
        let angleIndex = Int(Float(step * segment) + segments[index].angle) % 360
        let cosine = EffectSpace.cosine(degrees: angleIndex)
        let sine = EffectSpace.sine(degrees: angleIndex)
        let spread = radius * EffectSpace.cosine(degrees: tilt)
        let height = radius * EffectSpace.sine(degrees: tilt)

        let inner: SIMD3<Float> = [
            cosine * particle.scale,
            0.0,
            sine * particle.scale,
        ]
        let outer: SIMD3<Float> = [
            inner.x + spread * cosine,
            inner.y - height,
            inner.z + spread * sine,
        ]

        particle.localVertices.3 = inner
        particle.localVertices.1 = outer
        if segment != 0 {
            particle.localVertices.0 = lastPoints.1
            particle.localVertices.2 = lastPoints.0
        }

        lastPoints = (inner, outer)
    }
}
