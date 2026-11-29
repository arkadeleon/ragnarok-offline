//
//  VolcanoEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Expanding four-ring elemental ground vortex (`ef_volcano`, `ef_deluge`, `ef_violentgale`, `ef_landprotector`, `ef_ganbantein`, `ef_gumgang2`..`9`).
@MainActor
public final class VolcanoEffect: ParticleEffect {
    private struct RingSegmentState {
        let particle: Particle
        var spin: Float
        let speedParameter: Float
        var tilt: Int
        var alphaValue: Int
    }

    private var rings: [RingSegmentState] = []
    private var lastInner: SIMD3<Float> = .zero
    private var lastOuter: SIMD3<Float> = .zero

    public override func open(context: EffectTickContext) {
        switch effectID {
        case .ef_ganbantein, .ef_volcano, .ef_deluge, .ef_violentgale, .ef_landprotector,
             .ef_gumgang2, .ef_gumgang3, .ef_gumgang4, .ef_gumgang5, .ef_gumgang6,
             .ef_gumgang7, .ef_gumgang8, .ef_gumgang9:
            addRings()
        default:
            break
        }
    }

    public override func close() {
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        rings.contains { $0.alphaValue > 0 }
    }

    public override func onProcess(context: EffectTickContext) {
        let (fadeIn, fadeOut) = fadeRates(for: effectID)
        let scaleStep: Float = effectID == .ef_gumgang2 ? 0.1 : 0.3
        let minTilt = effectID == .ef_gumgang2 ? 30 : 40
        let spinStep = effectID == .ef_gumgang2 ? 3 : 5

        for index in rings.indices {
            let particle = rings[index].particle
            particle.position = position

            let scale = particle.scale + scaleStep
            particle.scale = scale

            let tilt = max(minTilt, rings[index].tilt - 1)
            rings[index].tilt = tilt

            let spin = Float(Int(rings[index].spin) + spinStep)
            rings[index].spin = spin

            var alpha = rings[index].alphaValue
            if particle.elapsedFrames > 10 {
                alpha = max(alpha - fadeOut, 0)
            } else {
                alpha += fadeIn
            }
            rings[index].alphaValue = alpha
            particle.alpha = UInt8(clamping: alpha)

            let segment = particle.columnIndex
            let radius = EffectSpace.sine(degrees: segment * 9) * rings[index].speedParameter
            let angle = ((18 * segment + Int(spin)) % 360 + 360) % 360
            let cosine = EffectSpace.cosine(degrees: angle)
            let sine = EffectSpace.sine(degrees: angle)
            let spread = radius * EffectSpace.cosine(degrees: tilt)
            let height = radius * EffectSpace.sine(degrees: tilt)

            let inner = SIMD3<Float>(scale * cosine, 0.0, scale * sine)
            let outer = SIMD3<Float>(
                inner.x + spread * cosine,
                -height,
                inner.z + spread * sine
            )

            var vertices = particle.localVertices
            vertices.3 = inner
            vertices.1 = outer
            if segment != 0 {
                vertices.0 = lastOuter
                vertices.2 = lastInner
            }
            particle.localVertices = vertices

            lastInner = inner
            lastOuter = outer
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
        for ring in rings {
            let segment = ring.particle.columnIndex
            guard segment > 0 else {
                continue
            }
            ring.particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            ring.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(segment - 1) / 21.0,
                uvRight: Float(segment) / 21.0,
                depthTest: true
            )
        }
    }

    private func addRings() {
        let texturePath = ringTexturePath(for: effectID)
        let speedParameter: Float = effectID == .ef_ganbantein ? 15.0 : 25.0
        let initialTilt = effectID == .ef_ganbantein ? 70 : 80

        for row in 0..<4 {
            for segment in 0...21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.columnIndex = segment
                particle.rowIndex = row
                particle.groupIndex = 1
                particle.alpha = 1
                particle.scale = Float(row) + 1.0
                particle.setTexture(texturePath)
                if effectID == .ef_gumgang5 {
                    particle.setColor(0, 0, 255)
                }

                rings.append(RingSegmentState(
                    particle: particle,
                    spin: Float(row * 90),
                    speedParameter: speedParameter,
                    tilt: initialTilt,
                    alphaValue: 1
                ))
            }
        }
    }

    private func ringTexturePath(for effectID: EffectID) -> String {
        switch effectID {
        case .ef_ganbantein, .ef_landprotector, .ef_gumgang6:
            "effect\\ring_white.tga"
        case .ef_volcano, .ef_gumgang7:
            "effect\\ring_red.tga"
        case .ef_deluge, .ef_gumgang5:
            "effect\\ring_blue.tga"
        case .ef_violentgale:
            "effect\\magic_green.tga"
        case .ef_gumgang2, .ef_gumgang3, .ef_gumgang8:
            "effect\\ring_yellow.tga"
        case .ef_gumgang4:
            "effect\\ring_purple.tga"
        case .ef_gumgang9:
            "effect\\ring_brown.tga"
        default:
            "effect\\ring_white.tga"
        }
    }

    private func fadeRates(for effectID: EffectID) -> (fadeIn: Int, fadeOut: Int) {
        switch effectID {
        case .ef_ganbantein:
            (20, 8)
        case .ef_gumgang3, .ef_gumgang4:
            (10, 2)
        case .ef_gumgang5, .ef_gumgang6, .ef_gumgang7, .ef_gumgang8, .ef_gumgang9:
            (20, 5)
        default:
            (20, 2)
        }
    }
}
