//
//  FootprintStrEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// STR-based alternating left/right footprint trail with ground bottom and billboard top layers (`ef_unk_2412`).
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
            emitter.transform.scale = Float(bottomScale)
            if adjustAngle {
                let headingDegrees = atan2f(spawnX - lastPosition.x, spawnZ - lastPosition.z) / EffectSpace.clientPi * 180.0
                emitter.transform.angle = headingDegrees - world.cameraYawDegrees
            } else {
                emitter.transform.angle = 0.0
            }
            bottomEmitters.append(emitter)
        }

        let topPath = leftFoot ? topFiles.left : topFiles.right
        if !topPath.isEmpty {
            let topPoint = SIMD3<Float>(spawnX, spawnY - Float(topHeight), spawnZ)
            let emitter = STRParticle(position: topPoint)
            emitter.load(topPath)
            emitter.renderMode = .billboard
            emitter.transform.scale = Float(topScale)
            topEmitters.append(emitter)
        }

        leftFoot.toggle()
        lastPosition = position
    }
}
