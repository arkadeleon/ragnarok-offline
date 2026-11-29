//
//  MagicFloorEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rotating multi-layer magic circle with rising cloud ribbons.
public final class MagicFloorEffect: ParticleEffect {
    private struct CloudState {
        let particle: Particle
        var angle: Float
        var sweep: Int
        var tilt: Int
        var heightOffset: Float
    }

    private struct FloorState {
        let particle: Particle
        var angle: Float
        var phase: Int
    }

    private var floors: [FloorState] = []
    private var clouds: [CloudState] = []
    private var lastCloudPoints: (SIMD3<Float>, SIMD3<Float>) = (.zero, .zero)
    private var needsResetOnOpen: Bool = false

    private static let floorTextures: [String] = [
        "effect\\hero_011.tga",
        "effect\\hero_001.tga",
        "effect\\hero_021.tga",
        "effect\\hero_002.tga",
        "effect\\hero_031.tga",
        "effect\\hero_003.tga",
    ]

    public override func open(context: EffectTickContext) {
        addFloors()
        addClouds(layer: 0)
        addClouds(layer: 1)
        if needsResetOnOpen {
            needsResetOnOpen = false
            resetParticles()
        }
    }

    public override func close() {
        floors.removeAll()
        clouds.removeAll()
    }

    public override func resetParticles() {
        guard !floors.isEmpty else {
            needsResetOnOpen = true
            return
        }
        for index in floors.indices {
            let particle = floors[index].particle
            particle.position = position
            particle.scale = scaleParameter
            floors[index].angle = Float(baseAngle)
            floors[index].phase = Int(Float(particle.rowIndex) * rotationParameter)
            particle.alpha = UInt8(clamping: Int(baseAlpha))
            particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
            particle.destinationBlend = EffectBlendFactor.destinationAlpha.rawValue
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
        for index in floors.indices {
            floors[index].particle.position = position
            updateFloor(at: index)
            floors[index].particle.elapsedFrames += 1
        }

        for index in clouds.indices {
            clouds[index].particle.position = position
            updateCloud(at: index)
            clouds[index].particle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for floor in floors {
            floor.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                depthTest: true
            )
        }

        for cloud in clouds where cloud.particle.columnIndex > 0 {
            let col = cloud.particle.columnIndex
            cloud.particle.render(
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

    private func addFloors() {
        for (index, texturePath) in Self.floorTextures.enumerated() {
            let particle = Particle(position: position)
            particle.setTexture(texturePath)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.alpha = 255
            particle.scale = 30.0
            particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
            particle.destinationBlend = EffectBlendFactor.one.rawValue
            floors.append(FloorState(particle: particle, angle: 0, phase: 0))
        }
    }

    private func addClouds(layer: Int) {
        for ring in 0..<4 {
            let angle = Float(Int.random(in: 0..<360))
            for segment in 0..<21 {
                let particle = Particle(position: position)
                particle.setTexture("effect\\cloud11.tga")
                particle.effectID = effectID
                particle.columnIndex = segment
                particle.rowIndex = ring
                particle.groupIndex = 1
                particle.alpha = 200
                particle.animationParameter = 1.0
                particle.setColor(255, 100, 100)
                particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                particle.destinationBlend = EffectBlendFactor.one.rawValue

                let heightOffset: Float
                if layer == 0 {
                    heightOffset = 48.0 - Float(ring) * 5.0
                    particle.scale = 11.0
                } else {
                    heightOffset = 28.0 - Float(ring) * 5.0
                    particle.scale = 22.0
                }

                let tilt = Int.random(in: 0..<21) + 80
                clouds.append(
                    CloudState(
                        particle: particle,
                        angle: angle,
                        sweep: 30,
                        tilt: tilt,
                        heightOffset: heightOffset
                    )
                )
            }
        }
    }

    private func updateFloor(at index: Int) {
        let particle = floors[index].particle
        var angle: Int
        switch particle.columnIndex {
        case 0, 1:
            angle = Int(floors[index].angle + 1.0)
        case 2, 3:
            angle = Int(floors[index].angle + 2.0)
        case 4, 5:
            angle = Int(floors[index].angle - 1.0)
        default:
            angle = 0
        }

        if angle >= 360 {
            angle -= 360
        } else if angle < 0 {
            angle += 360
        }

        floors[index].angle = Float(angle)

        let rotZ = EffectSpace.rotationZ(radians: Float(angle) / 180.0 * EffectSpace.clientPi)
        let rotX = EffectSpace.rotationX(radians: 90.0 / 180.0 * EffectSpace.clientPi)
        let scale = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotX * rotZ * scale
    }

    private func updateCloud(at index: Int) {
        let particle = clouds[index].particle
        let direction = Int(clouds[index].angle + 5.0) % 360
        clouds[index].angle = Float(direction)
        let sweep = min(clouds[index].sweep + 3, 180)
        clouds[index].sweep = sweep

        var alpha = Int(particle.alpha)
        let phase = particle.elapsedFrames % 300
        if phase == 0 {
            alpha = 50
        } else if phase > 100 {
            alpha = max(alpha - 1, 0)
        }
        if phase < 12 {
            alpha += 1
        }
        particle.alpha = UInt8(clamping: alpha)

        let segment = particle.columnIndex
        let radius = particle.animationParameter
        let angle = (Int(Float(sweep) / 20.0) * segment + Int(clouds[index].angle)) % 360
        let tilt = clouds[index].tilt
        let spread = radius * EffectSpace.cosine(degrees: tilt)
        let height = radius * EffectSpace.sine(degrees: tilt)
        let cosine = EffectSpace.cosine(degrees: angle)
        let sine = EffectSpace.sine(degrees: angle)
        let offsetX = cosine * spread
        let offsetZ = sine * spread

        let floorRadius = scaleParameter
        let bottom = SIMD3<Float>(
            floorRadius * cosine,
            -clouds[index].heightOffset,
            floorRadius * sine
        )
        let top = SIMD3<Float>(
            bottom.x + offsetX,
            bottom.y - height,
            bottom.z + offsetZ
        )

        if segment != 0 {
            particle.localVertices = (
                lastCloudPoints.1,
                top,
                lastCloudPoints.0,
                bottom
            )
        } else {
            particle.localVertices.1 = top
            particle.localVertices.3 = bottom
        }

        lastCloudPoints = (bottom, top)
    }
}
