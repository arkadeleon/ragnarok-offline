//
//  WindEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Swirling multi-ring ribbon wind effect configurable by map effect scripts.
@MainActor
public final class WindEffect: ParticleEffect {
    private enum FadeState {
        case fadeIn
        case fadeOut
    }

    private struct RibbonSegment {
        let particle: Particle
        var angle: Float
        var angleSpeed: Float
        var fadeState: FadeState
    }

    public var ringCount: UInt16 = 4
    public var maxAlpha: UInt8 = 200
    public var red: UInt8 = 255
    public var green: UInt8 = 100
    public var blue: UInt8 = 100
    public var particleScale: Float = 12.0
    public var width: Float = 0.5
    public var height: Float = 50.0
    public var angleSpeed: Float = 5.0
    public var arcLength: UInt16 = 200
    public var rotation: SIMD3<Float> = .zero
    public var sourceBlend: Int32 = EffectBlendFactor.sourceAlpha.rawValue
    public var destinationBlend: Int32 = EffectBlendFactor.one.rawValue
    public var texturePath: String = "effect\\cloud11.tga"

    private var segments: [RibbonSegment] = []
    private var lastPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)

    public override func open(context: EffectTickContext) {
        initializeSegments()
    }

    public override func close() {
        segments.removeAll()
    }

    public override func resetParticles() {
        close()
        initializeSegments()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let rotX = EffectSpace.rotationX(radians: rotation.x / 180.0 * EffectSpace.clientPi)
        let rotZ = EffectSpace.rotationZ(radians: rotation.z / 180.0 * EffectSpace.clientPi)
        let translate = ParticleMath.makeTranslationMatrix(position)
        let placement = translate * rotZ * rotX

        for index in segments.indices {
            updateSegmentAlpha(at: index)

            var nextAngle = segments[index].angle + segments[index].angleSpeed
            if nextAngle > 360.0 {
                nextAngle -= 360.0
            }
            segments[index].angle = nextAngle

            let radians = nextAngle / 180.0 * EffectSpace.clientPi
            let cosine = cosf(radians)
            let sine = sinf(radians)

            let particle = segments[index].particle
            let scale = particle.scale
            let localBottom = SIMD3<Float>(
                scale * cosine,
                -particle.animationParameter,
                scale * sine
            )
            let localTop = SIMD3<Float>(
                localBottom.x + cosine * width,
                localBottom.y + width,
                localBottom.z + sine * width
            )

            let bottom = EffectSpace.transformPoint(localBottom, by: placement)
            let top = EffectSpace.transformPoint(localTop, by: placement)

            if particle.columnIndex != 0 {
                particle.localVertices = (
                    lastPoints.1,
                    top,
                    lastPoints.0,
                    bottom
                )
            } else {
                particle.localVertices.1 = top
                particle.localVertices.3 = bottom
            }

            lastPoints = (bottom, top)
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
        for segment in segments where segment.particle.columnIndex > 0 {
            let col = segment.particle.columnIndex
            segment.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: true,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(col - 1) / 21.0,
                uvRight: Float(col) / 21.0,
                depthTest: true
            )
        }
    }

    private func initializeSegments() {
        let count = Int(ringCount)
        let step = Float(arcLength) / 20.0
        for ring in 0..<count {
            let startAngle = Float(Int.random(in: 0..<360))
            let initialAlpha: UInt8 = maxAlpha == 0 ? 0 : UInt8(Int.random(in: 0..<Int(maxAlpha)))
            let ringHeight: Float = count > 1
                ? height / Float(count - 1) * Float(ring)
                : 0.0

            for segment in 0..<21 {
                let particle = Particle(position: position)
                particle.alpha = initialAlpha
                particle.setColor(red, green, blue)
                particle.scale = particleScale
                particle.animationParameter = ringHeight
                if sourceBlend != -1 {
                    particle.sourceBlend = sourceBlend
                }
                if destinationBlend != -1 {
                    particle.destinationBlend = destinationBlend
                }
                particle.setTexture(texturePath)
                particle.effectID = effectID
                particle.columnIndex = segment
                particle.rowIndex = ring
                particle.groupIndex = 1

                segments.append(
                    RibbonSegment(
                        particle: particle,
                        angle: Float(segment) * step + startAngle,
                        angleSpeed: angleSpeed,
                        fadeState: .fadeIn
                    )
                )
            }
        }
    }

    private func updateSegmentAlpha(at index: Int) {
        let particle = segments[index].particle
        switch segments[index].fadeState {
        case .fadeIn:
            let next = Int(particle.alpha) + 1
            if next >= Int(maxAlpha) {
                particle.alpha = maxAlpha
                segments[index].fadeState = .fadeOut
            } else {
                particle.alpha = UInt8(clamping: next)
            }
        case .fadeOut:
            let next = Int(particle.alpha) - 1
            if next <= 0 {
                particle.alpha = 0
                segments[index].fadeState = .fadeIn
            } else {
                particle.alpha = UInt8(clamping: next)
            }
        }
    }
}
