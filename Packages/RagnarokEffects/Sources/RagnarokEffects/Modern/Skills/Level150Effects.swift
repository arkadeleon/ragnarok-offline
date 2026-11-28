//
//  Level150Effects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// High-level aura (150 / 160 / 185 / 4th job) with animated bubble ribbons and pulsing ground shocks.
@MainActor
public final class Level150Effect: ParticleEffect {
    private struct BubbleSegmentState {
        let particle: Particle
        let speedParameter: Float
        var tilt: Int
        var alphaValue: Int
    }

    private struct ShockState {
        let particle: Particle
        let baseSize: Float
        var phase: Int
    }

    private var bubbles: [BubbleSegmentState] = []
    private var shocks: [ShockState] = []
    private var lastInnerPoint: SIMD3<Float> = .zero
    private var lastOuterPoint: SIMD3<Float> = .zero

    public var isFourthJobEffect: Bool {
        effectID == .ef_level4th
    }

    public func setDestinationBlend(_ blend: Int32) {
        guard blend != -1 else {
            return
        }
        for bubble in bubbles {
            bubble.particle.destinationBlend = blend
        }
        for shock in shocks {
            shock.particle.destinationBlend = blend
        }
    }

    public func setColor(_ red: UInt8, _ green: UInt8, _ blue: UInt8) {
        for bubble in bubbles {
            bubble.particle.setColor(red, green, blue)
        }
        for shock in shocks {
            shock.particle.setColor(red, green, blue)
        }
    }

    public override func open(context: EffectTickContext) {
        addBubbleRing(alphaOffset: 45)
        addBubbleRing(alphaOffset: 25)
        addShock(kind: 2)
        addShock(kind: 3)
    }

    public override func close() {
        bubbles.removeAll()
        shocks.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let yawDegrees = Int(context.world.cameraYawDegrees)
        let halfPi = EffectSpace.clientPi * 0.5

        for index in bubbles.indices {
            let particle = bubbles[index].particle
            particle.position = position

            var tilt = bubbles[index].tilt - 1
            var scale = particle.scale + 0.07
            var alpha = bubbles[index].alphaValue
            if tilt < 10 {
                tilt = 10
                alpha = 0
            }

            if scale >= 3.5 {
                alpha -= 3
                if alpha <= 0 {
                    tilt = 74
                    scale = 2.87
                }
                alpha = max(0, alpha)
            } else {
                alpha += 10
            }

            bubbles[index].tilt = tilt
            bubbles[index].alphaValue = alpha
            particle.scale = scale
            particle.alpha = UInt8(clamping: alpha)

            let radius = bubbles[index].speedParameter
            let segment = particle.columnIndex
            let denom = radius * EffectSpace.sine(degrees: segment * 9) * 0.15 + radius
            let scaleY = denom != 0 ? (radius * EffectSpace.sine(degrees: tilt) / denom) : 1.0
            particle.transform = ParticleMath.makeScaleMatrix(scale * 0.5, scaleY, scale * 0.5)
            particle.elapsedFrames += 1
        }

        for index in shocks.indices {
            let particle = shocks[index].particle
            particle.position = position

            var phase = shocks[index].phase + 3
            if phase >= 360 {
                phase -= 360
            }
            shocks[index].phase = phase

            let size = shocks[index].baseSize
            let scaleValue = size * 0.1 * EffectSpace.sine(degrees: phase) + 1.0 + size * 0.8
            let segment = particle.columnIndex
            let rotX = EffectSpace.rotationX(radians: halfPi)
            let rotYRadians = (Float(segment * 23) - 160.0 - Float(yawDegrees)) / 180.0 * EffectSpace.clientPi
            let rotY = EffectSpace.rotationY(radians: rotYRadians)
            let scaling = ParticleMath.makeScaleMatrix(scaleValue, scaleValue, 1.0)
            particle.transform = rotY * rotX * scaling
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
        for bubble in bubbles {
            let segment = bubble.particle.columnIndex
            guard segment > 0 else {
                continue
            }
            let frameNumber = bubble.particle.elapsedFrames % 27 + 1
            bubble.particle.setTexture(String(format: "effect\\W_bubble%02d.tga", frameNumber))
            bubble.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(segment) / 21.0,
                uvRight: Float(segment + 1) / 21.0,
                depthTest: true
            )
        }

        for shock in shocks {
            shock.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }
    }

    private func addBubbleRing(alphaOffset: Int) {
        let angleStep = 18 // Int(360.0 / 20.0)
        for ring in 0..<4 {
            let baseAngle = ((ring + 2) * 90) % 360
            let speedParameter = 30.0 - Float(ring)
            let initialAlpha = alphaOffset + (3 - ring) * 45

            for segment in 0...21 {
                let particle = Particle(position: position)
                particle.setTexture(String(format: "effect\\W_bubble%02d.tga", segment + 1))
                particle.effectID = effectID
                particle.rowIndex = ring
                particle.columnIndex = segment
                particle.groupIndex = 4
                particle.alpha = UInt8(clamping: initialAlpha)
                particle.scale = 3.5

                switch effectID {
                case .ef_level150:
                    particle.setColor(100, 100, 255)
                case .ef_level160:
                    particle.setColor(255, 255, 100)
                case .ef_level185:
                    particle.setColor(255, 155, 155)
                case .ef_level4th:
                    particle.setColor(255, 155, 0)
                default:
                    break
                }

                let tilt = 80
                let radius = speedParameter * EffectSpace.sine(degrees: segment * 9) * 0.15 + speedParameter
                let direction = (angleStep * segment + baseAngle) % 360
                let height = radius * EffectSpace.sine(degrees: tilt)
                let cosine = EffectSpace.cosine(degrees: direction)
                let sine = EffectSpace.sine(degrees: direction)
                let spread = radius * EffectSpace.cosine(degrees: tilt)

                let inner = SIMD3<Float>(cosine * particle.scale, 5.0, sine * particle.scale)
                let outer = SIMD3<Float>(
                    inner.x + spread * cosine,
                    5.0 - height,
                    inner.z + spread * sine
                )

                var vertices = particle.localVertices
                vertices.3 = inner
                vertices.1 = outer
                if segment != 0 {
                    vertices.0 = lastOuterPoint
                    vertices.2 = lastInnerPoint
                }
                particle.localVertices = vertices

                lastInnerPoint = inner
                lastOuterPoint = outer

                bubbles.append(BubbleSegmentState(
                    particle: particle,
                    speedParameter: speedParameter,
                    tilt: tilt,
                    alphaValue: initialAlpha
                ))
            }
        }
    }

    private func addShock(kind: Int) {
        for index in 0..<2 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.alpha = 200

            let baseSize: Float
            if kind == 3 {
                particle.setTexture("effect\\cir0002.tga")
                baseSize = 18.0
            } else {
                particle.setTexture("effect\\emp shock.tga")
                baseSize = 11.0
            }

            switch effectID {
            case .ef_level150:
                if kind == 3 {
                    particle.setColor(35, 35, 255)
                } else {
                    particle.setColor(105, 105, 255)
                }
            case .ef_level160:
                if kind == 3 {
                    particle.setColor(255, 255, 35)
                } else {
                    particle.setColor(255, 255, 105)
                }
            case .ef_level185:
                if kind == 3 {
                    particle.setColor(255, 55, 55)
                } else {
                    particle.setColor(255, 155, 155)
                }
            case .ef_level4th:
                particle.setColor(255, 155, 0)
            default:
                break
            }

            shocks.append(ShockState(
                particle: particle,
                baseSize: baseSize,
                phase: index * 180
            ))
        }
    }
}

/// Secondary expanding shock rings accompanying high-level auras (`ef_level150_sub` .. `ef_level4th_sub`).
@MainActor
public final class Level150SubEffect: ParticleEffect {
    private struct RingState {
        let particle: Particle
        var angle: Float
        var size: Float
        let height: Float
        var alphaValue: Int
    }

    private var rings: [RingState] = []

    public func setDestinationBlend(_ blend: Int32) {
        guard blend != -1 else {
            return
        }
        for ring in rings {
            ring.particle.destinationBlend = blend
        }
    }

    public func setColor(_ red: UInt8, _ green: UInt8, _ blue: UInt8) {
        for ring in rings {
            ring.particle.setColor(red, green, blue)
        }
    }

    public override func open(context: EffectTickContext) {
        let palette: [(UInt8, UInt8, UInt8)] = [
            (105, 105, 255), (5, 5, 255), (55, 55, 255), (155, 155, 255),
            (255, 255, 105), (255, 255, 5), (255, 255, 55), (255, 255, 155),
            (255, 105, 105), (255, 5, 5), (255, 55, 55), (255, 155, 155),
        ]

        for ring in 0..<4 {
            for index in 0..<2 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\emp shock.tga")
                particle.alpha = 200
                particle.effectID = effectID
                particle.columnIndex = index
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.elapsedFrames = -20 * ring

                switch effectID {
                case .ef_level150_sub:
                    let c = palette[ring]
                    particle.setColor(c.0, c.1, c.2)
                case .ef_level160_sub:
                    let c = palette[ring + 4]
                    particle.setColor(c.0, c.1, c.2)
                case .ef_level185_sub:
                    let c = palette[ring + 8]
                    particle.setColor(c.0, c.1, c.2)
                case .ef_level4th_sub:
                    particle.setColor(255, 155, 0)
                default:
                    break
                }

                rings.append(RingState(
                    particle: particle,
                    angle: Float(Int.random(in: 0..<360)),
                    size: 10.0,
                    height: 10.0,
                    alphaValue: 200
                ))
            }
        }
    }

    public override func close() {
        rings.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let yawDegrees = Int(context.world.cameraYawDegrees)

        for index in rings.indices {
            let particle = rings[index].particle
            particle.position = position

            if particle.elapsedFrames > 0 {
                var size = rings[index].size * 1.02
                if size > 20.0 {
                    var alpha = rings[index].alphaValue - 3
                    if alpha <= 0 {
                        alpha = 200
                        size = 10.0
                        rings[index].angle = Float(Int.random(in: 0..<360))
                    }
                    rings[index].alphaValue = alpha
                    particle.alpha = UInt8(clamping: alpha)
                }
                rings[index].size = size

                let angleDegrees = Int(rings[index].angle)
                let rotY = EffectSpace.rotationY(
                    radians: (Float(angleDegrees) - Float(yawDegrees)) / 180.0 * EffectSpace.clientPi
                )
                let scaling = ParticleMath.makeScaleMatrix(size * 0.5, size * 0.5, 1.0)
                let translation = ParticleMath.makeTranslationMatrix(SIMD3<Float>(0, -rings[index].height, 0))
                particle.transform = translation * rotY * scaling
            }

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
        for ring in rings where ring.particle.elapsedFrames > 1 {
            ring.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }
    }
}
