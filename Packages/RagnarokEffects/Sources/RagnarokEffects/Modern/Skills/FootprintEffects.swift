//
//  FootprintEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Ground-conforming alternating left/right textured footprint trail (`ef_unk_2411`).
@MainActor
public final class FootprintEffect: ParticleEffect {
    private struct FootprintState {
        let particle: Particle
        var alphaValue: Float
        let fadePerTick: Float
    }

    public var leftTexturePath: String = ""
    public var rightTexturePath: String = ""
    public var stepDistance: Double = 50.0

    private var footprints: [FootprintState] = []
    private var leftFoot: Bool = true
    private var lastPosition: SIMD3<Float> = .zero
    private var lastGroundHeight: Float = -1000.0

    public override func open(context: EffectTickContext) {
        if scaleParameter == 0 {
            scaleParameter = 5.0
        }
        if baseAlpha == 0 {
            baseAlpha = 250
        }
        if spawnRequest.duration == nil {
            effectLifetime = 10
        }
        lastPosition = position
        lastGroundHeight = 0.0
    }

    public override func close() {
        footprints.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let delta = position - lastPosition
        let distanceSquared = Double(simd_length_squared(delta))
        if distanceSquared > stepDistance {
            if let spawned = spawnFootprint(world: context.world) {
                footprints.append(spawned)
            }
        }

        var index = 0
        while index < footprints.count {
            let particle = footprints[index].particle
            let isAlive = particle.life == 0 || Float(particle.elapsedFrames) < particle.life * 60.0
            if isAlive {
                let nextAlpha = max(footprints[index].alphaValue - footprints[index].fadePerTick, 0.0)
                footprints[index].alphaValue = nextAlpha
                particle.alpha = UInt8(clamping: Int(nextAlpha))
                particle.elapsedFrames += 1
                index += 1
            } else {
                footprints.remove(at: index)
            }
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for footprint in footprints {
            footprint.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: true,
                depthTest: true
            )
        }
    }

    private func spawnFootprint(world: any EffectWorldContext) -> FootprintState? {
        let texture = leftFoot ? leftTexturePath : rightTexturePath
        guard !texture.isEmpty else {
            return nil
        }

        let particle = Particle(position: position)
        let startAlpha = Float(baseAlpha)
        let lifetimeSeconds = max(1, effectLifetime)
        particle.alpha = UInt8(clamping: Int(startAlpha))
        particle.life = Float(lifetimeSeconds)
        particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
        particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        particle.setTexture(texture)

        let delta = position - lastPosition
        let headingRadians = atan2f(delta.x, delta.z)
        let halfPi = EffectSpace.clientPi * 0.5
        let scale = scaleParameter
        let transform = ParticleMath.makeTranslationMatrix(position)
            * EffectSpace.rotationY(radians: headingRadians)
            * EffectSpace.rotationX(radians: halfPi)
            * ParticleMath.makeScaleMatrix(scale, scale, 0.0)

        let sourceVertices = [
            particle.localVertices.0,
            particle.localVertices.1,
            particle.localVertices.2,
            particle.localVertices.3,
        ]
        var placedVertices = [SIMD3<Float>](repeating: .zero, count: 4)
        for index in 0..<4 {
            var point = EffectSpace.transformPoint(
                SIMD3<Float>(sourceVertices[index].x, sourceVertices[index].y, 0.0),
                by: transform
            )
            point.y = world.terrainHeight(atEffectX: point.x, effectZ: point.z) - 2.0
            if lastGroundHeight != -1000.0 && point.y - lastGroundHeight > 5.0 {
                point.y = lastGroundHeight
            }
            lastGroundHeight = point.y
            placedVertices[index] = point
        }

        particle.localVertices = (
            placedVertices[0],
            placedVertices[1],
            placedVertices[2],
            placedVertices[3]
        )
        particle.transform = matrix_identity_float4x4

        leftFoot.toggle()
        lastPosition = position

        let fadePerTick = startAlpha / Float(lifetimeSeconds * 60)
        return FootprintState(
            particle: particle,
            alphaValue: startAlpha,
            fadePerTick: fadePerTick
        )
    }
}

/// STR-based alternating left/right footprint trail with ground bottom and billboard top layers (`ef_unk_2412`).
@MainActor
public final class FootprintStrEffect: ParticleEffect {
    public var bottomFiles: (left: String, right: String) = ("", "")
    public var topFiles: (left: String, right: String) = ("", "")
    public var bottomScale: Double = 1.0
    public var topScale: Double = 1.0
    public var topHeight: Double = 0.0
    public var stepDistance: Double = 50.0
    public var footGap: Double = 2.0
    public var adjustAngle: Bool = false

    private var bottomEmitters: [STRParticle] = []
    private var topEmitters: [STRParticle] = []
    private var leftFoot: Bool = true
    private var lastPosition: SIMD3<Float> = .zero

    public override func open(context: EffectTickContext) {
        lastPosition = position
    }

    public override func close() {
        bottomEmitters.removeAll()
        topEmitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let delta = position - lastPosition
        let distanceSquared = Double(simd_length_squared(delta))
        if distanceSquared > stepDistance {
            spawnFootprint(world: context.world)
        }

        var bottomIndex = 0
        while bottomIndex < bottomEmitters.count {
            let emitter = bottomEmitters[bottomIndex]
            emitter.process(assets: context.assets)
            if emitter.life >= 0 {
                bottomIndex += 1
            } else {
                bottomEmitters.remove(at: bottomIndex)
            }
        }

        var topIndex = 0
        while topIndex < topEmitters.count {
            let emitter = topEmitters[topIndex]
            emitter.process(assets: context.assets)
            if emitter.life >= 0 {
                topIndex += 1
            } else {
                topEmitters.remove(at: topIndex)
            }
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        payloads.reserveCapacity(bottomEmitters.count + topEmitters.count)

        for emitter in bottomEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }

        for emitter in topEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }

        return payloads
    }

    private func spawnFootprint(world: any EffectWorldContext) {
        let dx = position.x - lastPosition.x
        let dz = position.z - lastPosition.z
        let horizontalLength = sqrtf(dx * dx + dz * dz)
        let direction = horizontalLength > 0
            ? SIMD3<Float>(dx / horizontalLength, 0.0, dz / horizontalLength)
            : SIMD3<Float>(0.0, 0.0, 1.0)

        let lateral = EffectSpace.transformVector(
            direction,
            by: EffectSpace.rotationY(radians: EffectSpace.clientPi * 0.5)
        )
        let side: Float = leftFoot ? 1.0 : -1.0
        let gap = Float(footGap)
        let spawnX = lateral.x * gap * side + position.x
        let spawnZ = lateral.z * gap * side + position.z
        let spawnY = world.terrainHeight(atEffectX: spawnX, effectZ: spawnZ)
        let groundPoint = SIMD3<Float>(spawnX, spawnY, spawnZ)

        let bottomPath = leftFoot ? bottomFiles.left : bottomFiles.right
        if !bottomPath.isEmpty {
            let emitter = STRParticle(position: groundPoint)
            emitter.load(bottomPath)
            emitter.renderMode = .ground
            emitter.scale = Float(bottomScale)
            if adjustAngle {
                let headingDegrees = atan2f(spawnX - lastPosition.x, spawnZ - lastPosition.z) / EffectSpace.clientPi * 180.0
                emitter.angle = headingDegrees - world.cameraYawDegrees
            } else {
                emitter.angle = 0.0
            }
            bottomEmitters.append(emitter)
        }

        let topPath = leftFoot ? topFiles.left : topFiles.right
        if !topPath.isEmpty {
            let topPoint = SIMD3<Float>(spawnX, spawnY - Float(topHeight), spawnZ)
            let emitter = STRParticle(position: topPoint)
            emitter.load(topPath)
            emitter.renderMode = .billboard
            emitter.scale = Float(topScale)
            topEmitters.append(emitter)
        }

        leftFoot.toggle()
        lastPosition = position
    }
}
