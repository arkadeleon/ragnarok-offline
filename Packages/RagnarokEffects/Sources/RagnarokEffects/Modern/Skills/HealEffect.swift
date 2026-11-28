//
//  HealEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Rising light columns, flare cones, and drifting cross sparks for heal and spirit-absorption effects.
@MainActor
public final class HealEffect: ParticleEffect {
    private enum Variant {
        case heal
        case heal2
        case heal3
        case heal4Ring
        case heal4Down
        case absorbSpirits
        case purple
        case cyan
        case yellow
    }

    private struct RibbonSegmentState {
        let particle: Particle
        let baseAngle: Float
        let speedParameter: Float
        let tilt: Int
        var alphaValue: Int
    }

    private struct SparkState {
        let particle: Particle
        var angleParameter: Int
        let riseSpeed: Float
        var alphaValue: Int
    }

    private var columns: [RibbonSegmentState] = []
    private var cones: [RibbonSegmentState] = []
    private var sparks: [SparkState] = []

    private var spawnTick: Int = 0
    private var columnLifetime: Int = 60
    private var coneLifetime: Int = 60

    private var columnEdgeBottom: SIMD3<Float> = .zero
    private var columnEdgeTop: SIMD3<Float> = .zero
    private var coneEdgeBottom: SIMD3<Float> = .zero
    private var coneEdgeTop: SIMD3<Float> = .zero

    public override func open(context: EffectTickContext) {
        effectLifetime = 100
        spawnTick = 0

        switch effectID {
        case .ef_heal, .ef_heal2, .ef_heal3, .ef_heal4:
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "_heal_effect.wav"))
        case .ef_absorbspirits:
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: K2L("effect\\흡기.wav")))
        default:
            break
        }
    }

    public override func close() {
        columns.removeAll()
        cones.removeAll()
        sparks.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        spawnParticles()

        for index in columns.indices {
            let particle = columns[index].particle
            particle.position = position

            let age = particle.elapsedFrames
            var alpha = columns[index].alphaValue
            if columnLifetime < 0 || columnLifetime > age {
                if age < 16 {
                    alpha = min(alpha + 5, 180)
                }
            } else {
                alpha = max(alpha - 2, 0)
            }
            columns[index].alphaValue = alpha
            particle.alpha = UInt8(clamping: alpha)

            let segment = particle.columnIndex
            let waveAngle = ((4 - particle.rowIndex) * age + segment * 34) % 360
            var height = columns[index].speedParameter * 0.25 * EffectSpace.sine(degrees: waveAngle) +
                columns[index].speedParameter * 0.75
            if age <= 90 {
                height *= EffectSpace.sine(degrees: age)
            }
            height = max(height, 0.0)

            let angle = (18 * segment + Int(columns[index].baseAngle)) % 360
            let tilt = columns[index].tilt
            let reach = height * EffectSpace.cosine(degrees: tilt)
            let rise = height * EffectSpace.sine(degrees: tilt)
            let cosine = EffectSpace.cosine(degrees: angle)
            let sine = EffectSpace.sine(degrees: angle)

            let bottom = SIMD3<Float>(particle.scale * cosine, 0.0, particle.scale * sine)
            let top = SIMD3<Float>(
                bottom.x + reach * cosine,
                -rise,
                bottom.z + reach * sine
            )

            var vertices = particle.localVertices
            vertices.3 = bottom
            vertices.1 = top
            if segment != 0 {
                vertices.0 = columnEdgeTop
                vertices.2 = columnEdgeBottom
            }
            particle.localVertices = vertices

            columnEdgeBottom = bottom
            columnEdgeTop = top
            particle.elapsedFrames += 1
        }

        for index in cones.indices {
            let particle = cones[index].particle
            particle.position = position

            let age = particle.elapsedFrames
            var alpha = cones[index].alphaValue
            if coneLifetime < 0 || coneLifetime > age {
                if age < 16 {
                    alpha = min(alpha + 5, 180)
                }
            } else {
                alpha = max(alpha - 2, 0)
            }
            cones[index].alphaValue = alpha
            particle.alpha = UInt8(clamping: alpha)

            let segment = particle.columnIndex
            let waveAngle = ((segment * 17 + age) * 2) % 360
            var height = cones[index].speedParameter * 0.25 * EffectSpace.sine(degrees: waveAngle) +
                cones[index].speedParameter * 0.75
            if age <= 90 {
                height *= EffectSpace.sine(degrees: age)
            }
            height = max(height, 0.0)

            let angle = (18 * segment + Int(cones[index].baseAngle)) % 360
            let tilt = cones[index].tilt
            let reach = height * EffectSpace.cosine(degrees: tilt)
            let rise = height * EffectSpace.sine(degrees: tilt)
            let cosine = EffectSpace.cosine(degrees: angle)
            let sine = EffectSpace.sine(degrees: angle)

            let bottom = SIMD3<Float>(particle.scale * cosine, 0.0, particle.scale * sine)
            let top = SIMD3<Float>(
                bottom.x + reach * cosine,
                -rise,
                bottom.z + reach * sine
            )

            var vertices = particle.localVertices
            vertices.3 = bottom
            vertices.1 = top
            if segment != 0 {
                vertices.0 = coneEdgeTop
                vertices.2 = coneEdgeBottom
            }
            particle.localVertices = vertices

            coneEdgeBottom = bottom
            coneEdgeTop = top
            particle.elapsedFrames += 1
        }

        let cameraYaw = context.world.cameraYawDegrees
        let cameraPitch = context.world.cameraPitchDegrees

        for index in sparks.indices {
            let particle = sparks[index].particle
            particle.position = position

            let angleParam = sparks[index].angleParameter
            sparks[index].angleParameter = angleParam - 5 >= 0 ? angleParam - 5 : angleParam + 355

            let age = particle.elapsedFrames
            var alpha = sparks[index].alphaValue
            if age <= 10 {
                alpha += 15
            } else if effectID != .ef_heal {
                let segment = particle.columnIndex
                if (5 - segment) * 7 == age || 36 - segment * 7 == age {
                    particle.setTexture("effect\\pok3.tga")
                } else {
                    particle.setTexture("effect\\pok1.tga")
                }
            }
            alpha = max(alpha - 3, 0)
            sparks[index].alphaValue = alpha
            particle.alpha = UInt8(clamping: alpha)

            particle.offset.y -= sparks[index].riseSpeed
            updateSparkVertices(
                particle: particle,
                angleParameter: sparks[index].angleParameter,
                cameraYaw: cameraYaw,
                cameraPitch: cameraPitch
            )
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
        for column in columns {
            renderRibbon(column.particle, into: &collector, world: world, assets: assets)
        }

        for cone in cones {
            renderRibbon(cone.particle, into: &collector, world: world, assets: assets)
        }

        for spark in sparks {
            spark.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }
    }

    private func renderRibbon(
        _ particle: Particle,
        into collector: inout EffectPrimitiveBatchCollector,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        let segment = particle.columnIndex
        guard segment > 0 else {
            return
        }
        particle.render(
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

    private func spawnParticles() {
        switch effectID {
        case .ef_heal:
            if spawnTick == 0 {
                addColumn(.heal)
            }
            if spawnTick <= 50 && spawnTick % 6 == 0 {
                addSparks(.heal)
            }
        case .ef_heal2:
            if spawnTick == 0 {
                addColumn(.heal2)
                addCone(.heal2)
            }
            if spawnTick <= 50 && spawnTick % 6 == 0 {
                addSparks(.heal2)
            }
        case .ef_heal3:
            if spawnTick == 0 {
                addColumn(.heal3)
            }
            if spawnTick <= 25 && spawnTick % 6 == 0 {
                addSparks(.heal3)
            }
        case .ef_absorbspirits:
            if spawnTick == 0 {
                addColumn(.absorbSpirits)
                addCone(.absorbSpirits)
            }
        case .ef_heal4:
            if spawnTick == 0 {
                addColumn(.heal4Ring)
                addCone(.heal4Ring)
            }
            if spawnTick == 1 {
                addColumn(.heal4Down)
                addCone(.heal4Down)
            }
            if spawnTick <= 50 && spawnTick % 6 == 0 {
                addSparks(.heal4Ring)
            }
            if spawnTick <= 50 && spawnTick % 9 == 2 {
                addSparks(.heal4Down)
            }
        case .ef_unk_1113:
            if spawnTick == 0 {
                addColumn(.purple)
            }
            if spawnTick <= 50 && spawnTick % 6 == 0 {
                addSparks(.purple)
            }
        case .ef_unk_1143:
            if spawnTick == 0 {
                addColumn(.cyan)
            }
            if spawnTick <= 50 && spawnTick % 6 == 0 {
                addSparks(.cyan)
            }
        case .ef_unk_1144:
            if spawnTick == 0 {
                addColumn(.yellow)
            }
            if spawnTick <= 50 && spawnTick % 6 == 0 {
                addSparks(.yellow)
            }
        default:
            break
        }

        spawnTick += 1
    }

    private func addSparks(_ variant: Variant) {
        for index in 0..<4 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.setTexture("effect\\pok1.tga")
            particle.alpha = 0
            particle.offset = SIMD3<Float>(
                Float(Int.random(in: 0..<13) - 6),
                0.0,
                Float(Int.random(in: 0..<13) - 6)
            )
            particle.setColor(220, 250, 220)

            let riseSpeed: Float
            switch variant {
            case .heal2, .heal3, .purple:
                particle.scale = Float(Int.random(in: 0..<10)) * 0.1 + 2.0
                riseSpeed = Float(Int.random(in: 0..<40)) * 0.01 + 0.4
            case .heal4Ring:
                particle.scale = Float(Int.random(in: 0..<10)) * 0.1 + 2.0
                riseSpeed = Float(Int.random(in: 0..<40)) * 0.01 + 0.6
            case .heal4Down:
                particle.scale = Float(Int.random(in: 0..<40)) * 0.1 + 0.4
                riseSpeed = Float(Int.random(in: 0..<40)) * 0.01 + 0.4
            case .heal:
                particle.scale = Float(Int.random(in: 0..<10)) * 0.1 + 2.0
                riseSpeed = Float(Int.random(in: 0..<40)) * 0.01 + 0.3
            case .cyan:
                particle.scale = Float(Int.random(in: 0..<10)) * 0.1 + 2.0
                riseSpeed = Float(Int.random(in: 0..<40)) * 0.01 + 0.4
                particle.setColor(0, 255, 255)
            case .yellow:
                particle.scale = Float(Int.random(in: 0..<10)) * 0.1 + 2.0
                riseSpeed = Float(Int.random(in: 0..<40)) * 0.01 + 0.4
                particle.setColor(255, 255, 0)
            case .absorbSpirits:
                particle.scale = 2.0
                riseSpeed = 0.4
            }

            sparks.append(SparkState(
                particle: particle,
                angleParameter: 0,
                riseSpeed: riseSpeed,
                alphaValue: 0
            ))
        }
    }

    private func addColumn(_ variant: Variant) {
        let randomHeight = Float(Int.random(in: 0..<20)) + 40.0
        for row in 0..<2 {
            let fixedAngle = Float(row * 180)
            let randomAngle = Float(Int.random(in: 0..<360))

            for segment in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.columnIndex = segment
                particle.rowIndex = row
                particle.groupIndex = 1
                particle.alpha = 0

                let speedParameter: Float
                let baseAngle: Float

                switch variant {
                case .heal2:
                    particle.setTexture("effect\\ring_white.tga")
                    speedParameter = 60.0
                    baseAngle = fixedAngle
                    particle.scale = Float(row) * 0.4 + 4.6
                    particle.setColor(140, 210, 140)
                    columnLifetime = 60
                case .heal4Ring:
                    particle.setTexture("effect\\ring_white.tga")
                    speedParameter = 60.0
                    baseAngle = fixedAngle
                    particle.scale = Float(row) * 0.4 + 4.6
                    particle.setColor(140, 210, 140)
                    columnLifetime = 40
                case .heal4Down:
                    particle.setTexture("effect\\alpha_down.tga")
                    speedParameter = 90.0
                    baseAngle = fixedAngle
                    particle.scale = Float(row) * 0.1 + 4.2
                    particle.setColor(140, 210, 140)
                    columnLifetime = 40
                case .heal3:
                    particle.setTexture("effect\\alpha_down.tga")
                    speedParameter = randomHeight
                    baseAngle = randomAngle
                    particle.scale = Float(Int.random(in: 0..<100)) * 0.005 + 4.5 + Float(row) * 0.2
                    particle.setColor(255, 255, 255)
                    columnLifetime = 30
                case .heal:
                    particle.setTexture("effect\\alpha_down.tga")
                    speedParameter = Float(Int.random(in: 0..<20) * row) + 40.0
                    baseAngle = randomAngle
                    particle.scale = Float(row) * 0.2 + 4.6
                    particle.setColor(140, 210, 140)
                    columnLifetime = 60
                case .absorbSpirits:
                    particle.setTexture("effect\\ring_blue.tga")
                    speedParameter = 60.0
                    baseAngle = fixedAngle
                    particle.scale = Float(row) * 0.4 + 4.6
                    particle.setColor(100, 100, 255)
                    columnLifetime = 40
                case .purple:
                    particle.setTexture("effect\\ring_white.tga")
                    speedParameter = 60.0
                    baseAngle = fixedAngle
                    particle.scale = Float(row) * 0.4 + 4.6
                    particle.setColor(115, 25, 115)
                    columnLifetime = 60
                case .cyan:
                    particle.setTexture("effect\\alpha_down.tga")
                    speedParameter = Float(Int.random(in: 0..<20) * row) + 40.0
                    baseAngle = randomAngle
                    particle.scale = Float(row) * 0.2 + 4.6
                    particle.setColor(0, 255, 255)
                    columnLifetime = 60
                case .yellow:
                    particle.setTexture("effect\\alpha_down.tga")
                    speedParameter = Float(Int.random(in: 0..<20) * row) + 40.0
                    baseAngle = randomAngle
                    particle.scale = Float(row) * 0.2 + 4.6
                    particle.setColor(255, 255, 0)
                    columnLifetime = 60
                }

                columns.append(RibbonSegmentState(
                    particle: particle,
                    baseAngle: baseAngle,
                    speedParameter: speedParameter,
                    tilt: 90,
                    alphaValue: 0
                ))
            }
        }
    }

    private func addCone(_ variant: Variant) {
        var row = 0
        var tilt = 50
        while tilt > 46 {
            let randomAngle = Float(Int.random(in: 0..<360))
            for segment in 0..<21 {
                let particle = Particle(position: position)
                particle.effectID = effectID
                particle.rowIndex = row
                particle.columnIndex = segment
                particle.groupIndex = 1
                particle.alpha = 0

                let speedParameter: Float
                let segmentTilt: Int

                switch variant {
                case .heal2:
                    particle.setTexture("effect\\ring_white.tga")
                    speedParameter = 12.0
                    particle.scale = Float(row) * 0.2 + 5.0
                    segmentTilt = tilt
                    particle.setColor(140, 210, 140)
                    coneLifetime = 60
                case .heal4Ring:
                    particle.setTexture("effect\\ring_white.tga")
                    speedParameter = 18.0
                    particle.scale = Float(row) * 0.2 + 5.0
                    segmentTilt = tilt
                    particle.setColor(140, 210, 140)
                    coneLifetime = 40
                case .heal4Down:
                    particle.setTexture("effect\\alpha_down.tga")
                    speedParameter = 10.0
                    particle.scale = Float(row) * 0.1 + 5.3
                    segmentTilt = tilt - 4
                    particle.setColor(140, 210, 140)
                    coneLifetime = 30
                case .absorbSpirits:
                    particle.setTexture("effect\\ring_blue.tga")
                    speedParameter = 18.0
                    particle.scale = Float(row) * 0.2 + 5.0
                    segmentTilt = tilt
                    particle.setColor(100, 100, 255)
                    coneLifetime = 40
                default:
                    speedParameter = 12.0
                    segmentTilt = tilt
                }

                cones.append(RibbonSegmentState(
                    particle: particle,
                    baseAngle: randomAngle,
                    speedParameter: speedParameter,
                    tilt: segmentTilt,
                    alphaValue: 0
                ))
            }

            row += 1
            tilt -= 2
        }
    }

    private func updateSparkVertices(
        particle: Particle,
        angleParameter: Int,
        cameraYaw: Float,
        cameraPitch: Float
    ) {
        let scale = particle.scale
        var points = [SIMD3<Float>](repeating: .zero, count: 4)
        for index in 0..<4 {
            let cornerAngle = (angleParameter + index * 90) % 360
            points[index] = SIMD3<Float>(
                scale * EffectSpace.cosine(degrees: cornerAngle),
                0.0,
                scale * EffectSpace.sine(degrees: cornerAngle)
            )
        }

        let yaw = ((360 - Int(cameraYaw)) % 360 + 360) % 360
        let pitch = ((450 + Int(cameraPitch)) % 360 + 360) % 360
        let cosPitch = EffectSpace.cosine(degrees: pitch)
        let sinPitch = EffectSpace.sine(degrees: pitch)
        let cosYaw = EffectSpace.cosine(degrees: yaw)
        let sinYaw = EffectSpace.sine(degrees: yaw)

        for index in 0..<4 {
            let y = points[index].y
            let z = points[index].z
            points[index].z = z * cosPitch - y * sinPitch
            points[index].y = y * cosPitch + z * sinPitch
        }

        for index in 0..<4 {
            let x = points[index].x
            let z = points[index].z
            points[index].x = x * cosYaw - z * sinYaw
            points[index].z = z * cosYaw + x * sinYaw
        }

        let base = particle.offset
        particle.localVertices = (
            base + points[3],
            base + points[0],
            base + points[2],
            base + points[1]
        )
    }
}
