//
//  StormKickEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import simd

/// Stacked rotating whirlwind quads and dual-layer cloud ribbons (`ef_stormkick`...`ef_stormkick8`).
final class StormKickEffect: ParticleEffect {
    private struct StormDisc {
        let particle: Particle
        let layer: Int
        var angle: Float
    }

    private struct CloudSegment {
        let particle: Particle
        let height: Float
        let tilt: Int
        let ribbonWidth: Float
        var angle: Float
        var spread: Int
    }

    private var lastPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
    private var storms: [StormDisc] = []
    private var clouds: [CloudSegment] = []
    private var actorYaw: Float?

    override func open(context: EffectTickContext) {
        lastPoints = (.zero, .zero)
        storms.removeAll()
        clouds.removeAll()
        actorYaw = ownerObjectID.flatMap { context.world.targetState(for: $0)?.facingAngle }

        switch effectID {
        case .ef_stormkick6:
            createStorms(layer: 0)
            createStorms(layer: 1)
            createClouds(layer: 0)
            createClouds(layer: 1)
        case .ef_stormkick, .ef_stormkick1, .ef_stormkick2, .ef_stormkick3, .ef_stormkick7:
            createStorms(layer: 0)
            createClouds(layer: 0)
            createClouds(layer: 1)
        case .ef_stormkick8:
            createClouds(layer: 0)
            createClouds(layer: 1)
        default:
            break
        }

        switch effectID {
        case .ef_stormkick, .ef_stormkick1, .ef_stormkick2, .ef_stormkick3, .ef_stormkick6:
            effectLifetime = 100
        case .ef_stormkick7:
            effectLifetime = 1000
        case .ef_stormkick8:
            effectLifetime = 60
        default:
            break
        }

        switch effectID {
        case .ef_stormkick:
            events.append(ParticleEffectEvent(kind: .sound, frame: 5, text: "effect\\T_회오리차기.wav"))
        case .ef_stormkick2:
            events.append(ParticleEffectEvent(kind: .sound, frame: 5, text: "ice_titan_attack.wav"))
        case .ef_stormkick6:
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\REVERBERATION.wav"))
        default:
            break
        }
    }

    override func close() {
        storms.removeAll()
        clouds.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        for index in storms.indices {
            storms[index].particle.position = position
            advanceStorm(at: index)
            storms[index].particle.elapsedFrames += 1
        }

        for index in clouds.indices {
            clouds[index].particle.position = position
            advanceCloud(at: index)
            clouds[index].particle.elapsedFrames += 1
        }

        rotateActor(world: context.world)
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for storm in storms {
            collectStorm(storm, into: &collector, context: context)
        }

        for cloud in clouds {
            let particle = cloud.particle
            let column = particle.columnIndex
            guard column > 0, particle.alpha > 0 else {
                continue
            }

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

    private func createStorms(layer: Int) {
        for index in 0..<10 {
            let particle = Particle(position: position)
            particle.setTexture("effect\\storm2.tga")
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.alpha = 0
            particle.scale = 2.0
            applyStormColor(to: particle, layer: layer)

            let angle = Float(Int.random(in: 0..<360))
            initializeStormVertices(for: particle, angle: angle)

            storms.append(StormDisc(particle: particle, layer: layer, angle: angle))
        }
    }

    private func applyStormColor(to particle: Particle, layer: Int) {
        switch effectID {
        case .ef_stormkick:
            particle.setColor(50, 50, 255)
        case .ef_stormkick1:
            particle.setColor(164, 136, 55)
        case .ef_stormkick2:
            particle.setColor(255, 255, 255)
        case .ef_stormkick3:
            particle.setColor(130, 130, 255)
        case .ef_stormkick6:
            if layer == 0 {
                particle.setColor(255, 255, 255)
            } else if layer == 1 {
                particle.setColor(255, 55, 55)
            }
        case .ef_stormkick7:
            particle.setColor(155, 255, 155)
        case .ef_stormkick8:
            particle.setColor(255, 255, 50)
        default:
            break
        }
    }

    private func initializeStormVertices(for particle: Particle, angle: Float) {
        let segment = particle.columnIndex
        var radius: Float = 40.0
        let height = Float(segment) * 5.0 - 50.0
        if segment > 0 {
            for step in 1...segment {
                radius -= (2.2 - Float(step) * 0.2) * particle.scale
            }
        }

        let baseAngle = (segment * 45 + Int(angle)) % 360
        let y = height - 1.0
        let a0 = (baseAngle + 90) % 360
        let a1 = (baseAngle + 180) % 360
        let a2 = (baseAngle + 270) % 360
        let a3 = baseAngle

        let c0 = SIMD3<Float>(radius * EffectSpace.cosine(degrees: a0), y, radius * EffectSpace.sine(degrees: a0))
        let c1 = SIMD3<Float>(radius * EffectSpace.cosine(degrees: a1), y, radius * EffectSpace.sine(degrees: a1))
        let c2 = SIMD3<Float>(radius * EffectSpace.cosine(degrees: a2), y, radius * EffectSpace.sine(degrees: a2))
        let c3 = SIMD3<Float>(radius * EffectSpace.cosine(degrees: a3), y, radius * EffectSpace.sine(degrees: a3))

        particle.localVertices = (c2, c1, c3, c0)
    }

    private func createClouds(layer: Int) {
        for ring in 0..<4 {
            let startAngle = Float(ring * 90)
            let height: Float
            let scale: Float
            if effectID != .ef_stormkick8 {
                if layer == 0 {
                    height = 48.0 - Float(ring) * 5.0
                    scale = 14.0 - Float(ring) * 2.0
                } else {
                    height = 28.0 - Float(ring) * 5.0
                    scale = 6.0 - Float(ring)
                }
            } else {
                if layer == 0 {
                    height = 28.0 - Float(ring) * 5.0
                    scale = 10.0 - Float(ring) * 2.0
                } else {
                    height = 18.0 - Float(ring) * 5.0
                    scale = 5.0 - Float(ring)
                }
            }

            for column in 0..<21 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\cloud11.tga")
                particle.effectID = effectID
                particle.columnIndex = column
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.alpha = 0
                particle.scale = scale

                let tilt = Int.random(in: 0..<21) + 80
                clouds.append(
                    CloudSegment(
                        particle: particle,
                        height: height,
                        tilt: tilt,
                        ribbonWidth: 1.0,
                        angle: startAngle,
                        spread: 30
                    )
                )
            }
        }
    }

    private func advanceStorm(at index: Int) {
        let particle = storms[index].particle
        var alpha = Int(particle.alpha)
        if particle.elapsedFrames > 60 && effectID != .ef_stormkick7 {
            alpha = max(alpha - 1, 0)
        }
        if particle.elapsedFrames <= 40 {
            alpha += 1
        }
        particle.alpha = UInt8(min(max(alpha, 0), 255))

        let jitter = Int.random(in: 0..<3)
        let turned = Int(storms[index].angle - Float(jitter + 3))
        let nextAngle = Float(turned % 360)
        storms[index].angle = nextAngle
        particle.transform = EffectSpace.rotationY(radians: nextAngle / 180.0 * EffectSpace.clientPi)
    }

    private func advanceCloud(at index: Int) {
        let particle = clouds[index].particle
        let nextRotation = Float(Int(clouds[index].angle + 5.0) % 360)
        let spread = min(clouds[index].spread + 3, 180)
        clouds[index].spread = spread
        clouds[index].angle = nextRotation

        let elapsed = particle.elapsedFrames
        var alpha = Int(particle.alpha)
        if effectID == .ef_stormkick8 {
            if elapsed > 30 {
                alpha = max(alpha - 3, 0)
            } else {
                alpha += 3
            }
        } else if elapsed > 50 {
            alpha = max(alpha - 1, 0)
        } else if elapsed < 12 {
            alpha += 1
        }
        particle.alpha = UInt8(min(max(alpha, 0), 255))

        if elapsed > 12 {
            particle.scale += 0.1
        }

        let column = particle.columnIndex
        let radius = clouds[index].ribbonWidth
        let step = Int(Float(spread) / 20.0)
        let vertexAngle = Int(Float(step * column) + nextRotation) % 360
        let tilt = clouds[index].tilt

        let cosAngle = EffectSpace.cosine(degrees: vertexAngle)
        let sinAngle = EffectSpace.sine(degrees: vertexAngle)
        let cosTilt = EffectSpace.cosine(degrees: tilt)
        let sinTilt = EffectSpace.sine(degrees: tilt)

        let offsetX = radius * cosTilt * cosAngle
        let vertical = radius * sinTilt
        let offsetZ = radius * cosTilt * sinAngle

        let inner = SIMD3<Float>(
            cosAngle * particle.scale,
            -clouds[index].height,
            sinAngle * particle.scale
        )
        let outer = SIMD3<Float>(
            inner.x + offsetX,
            inner.y - vertical,
            inner.z + offsetZ
        )

        var vertices = particle.localVertices
        vertices.3 = inner
        vertices.1 = outer
        if column != 0 {
            vertices.0 = lastPoints.1
            vertices.2 = lastPoints.0
        }
        particle.localVertices = vertices

        lastPoints = (inner, outer)
    }

    private func rotateActor(world: any EffectWorldContext) {
        guard let ownerObjectID,
              let state = world.targetState(for: ownerObjectID) else {
            return
        }

        let delta: Float
        switch effectID {
        case .ef_stormkick, .ef_stormkick8:
            guard frame <= 47 else {
                return
            }
            delta = 30.0
        case .ef_stormkick1:
            guard frame <= 50 else {
                return
            }
            delta = 14.0
        default:
            return
        }

        var nextYaw = (actorYaw ?? state.facingAngle) + delta
        if nextYaw > 360.0 {
            nextYaw -= 360.0
        }
        actorYaw = nextYaw
        world.applyTargetModifier(.facingYaw(degrees: nextYaw, durationTicks: 2), to: ownerObjectID)
    }

    private func collectStorm(
        _ storm: StormDisc,
        into collector: inout EffectPrimitiveBatchCollector,
        context: EffectRenderContext
    ) {
        let particle = storm.particle
        guard particle.alpha > 0 else {
            return
        }

        switch effectID {
        case .ef_stormkick1, .ef_stormkick2, .ef_stormkick3, .ef_stormkick7:
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        case .ef_stormkick6:
            if storm.layer == 0 {
                let savedAlpha = particle.alpha
                let reduced = savedAlpha / 3
                if reduced > 0 {
                    particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
                    particle.alpha = reduced
                    particle.collect(
                        into: &collector,
                        context: context,
                        usesTransformDirectly: false,
                        uvTop: 0.0,
                        uvBottom: 1.0,
                        uvLeft: 0.0,
                        uvRight: 1.0,
                        depthTest: true
                    )
                    particle.alpha = savedAlpha
                }
            } else if storm.layer == 1 {
                particle.destinationBlend = EffectBlendFactor.one.rawValue
                particle.collect(
                    into: &collector,
                    context: context,
                    usesTransformDirectly: false,
                    uvTop: 0.0,
                    uvBottom: 1.0,
                    uvLeft: 0.0,
                    uvRight: 1.0,
                    depthTest: true
                )
            }
        default:
            particle.destinationBlend = EffectBlendFactor.one.rawValue
            particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        }
    }
}
