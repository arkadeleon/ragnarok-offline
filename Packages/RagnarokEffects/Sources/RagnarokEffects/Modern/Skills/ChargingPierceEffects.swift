//
//  ChargingPierceEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Up to 10 floating charge orbs displayed above the caster (`ef_new_chargingpierce`).
@MainActor
public final class ChargingPierceEffect: ParticleEffect {
    private static let slotOffsets: [SIMD3<Float>] = [
        SIMD3<Float>(-5.0, -2.5, 0.0),
        SIMD3<Float>(-2.5, -2.5, 0.0),
        SIMD3<Float>(0.0, -2.5, 0.0),
        SIMD3<Float>(2.5, -2.5, 0.0),
        SIMD3<Float>(5.0, -2.5, 0.0),
        SIMD3<Float>(-5.0, 0.0, 0.0),
        SIMD3<Float>(-2.5, 0.0, 0.0),
        SIMD3<Float>(0.0, 0.0, 0.0),
        SIMD3<Float>(2.5, 0.0, 0.0),
        SIMD3<Float>(5.0, 0.0, 0.0),
    ]

    private var sparks: [Particle?] = Array(repeating: nil, count: 10)
    private var emitters: [STRParticle?] = Array(repeating: nil, count: 10)

    public var activeCount: Int {
        (0..<10).reduce(0) { count, index in
            count + ((sparks[index] != nil || emitters[index] != nil) ? 1 : 0)
        }
    }

    public func setCount(_ count: Int) {
        guard count >= 0, count <= 10 else {
            return
        }
        if activeCount > count {
            close()
        }
        for index in activeCount..<count {
            guard sparks[index] == nil, emitters[index] == nil else {
                continue
            }
            let emitter = STRParticle(position: position)
            emitter.load("new_chargingpierce\\new_chargingpierce_cast\\new_chargingpierce_cast.str")
            emitter.renderMode = .screen
            emitters[index] = emitter
        }
    }

    public override func open(context: EffectTickContext) {
        retained = true
        sparks = Array(repeating: nil, count: 10)
        emitters = Array(repeating: nil, count: 10)
        if effectLevel > 0 {
            setCount(min(effectLevel, 10))
        }
    }

    public override func close() {
        sparks = Array(repeating: nil, count: 10)
        emitters = Array(repeating: nil, count: 10)
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let yaw = context.world.cameraYawDegrees
        let pitch = context.world.cameraPitchDegrees
        let yawRadians = yaw / 180.0 * EffectSpace.clientPi
        let pitchRadians = -pitch / 180.0 * EffectSpace.clientPi
        let billboard = EffectSpace.rotationY(radians: yawRadians) * EffectSpace.rotationX(radians: pitchRadians)

        for index in 0..<10 {
            let offset = Self.slotOffsets[index]

            if let spark = sparks[index] {
                let local = SIMD3<Float>(offset.x, -10.0 + offset.y, offset.z)
                let rotated = EffectSpace.transformVector(local, by: billboard)
                let moved = position + rotated
                let scaling = ParticleMath.makeScaleMatrix(spark.scale, spark.scale, 1.0)
                let translation = ParticleMath.makeTranslationMatrix(moved)
                spark.transform = translation * billboard * scaling
            }

            if let emitter = emitters[index] {
                if emitter.life >= 0 {
                    let viewOffset = SIMD3<Float>(offset.x, -13.0 + offset.y, offset.z)
                    emitter.position = position + ParticleMath.viewOffsetToEffectOffset(
                        viewOffset,
                        cameraYawDegrees: yaw,
                        cameraPitchDegrees: pitch
                    )
                    emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
                }

                if emitter.life < 0 {
                    emitters[index] = nil
                    if sparks[index] == nil {
                        let spark = Particle(position: position)
                        spark.effectID = effectID
                        spark.columnIndex = 1
                        spark.rowIndex = 0
                        spark.groupIndex = 1
                        spark.setTexture("effect\\new_chargingpierce\\cha_orb.bmp")
                        spark.scale = 1.5
                        sparks[index] = spark
                    }
                }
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
        for spark in sparks {
            spark?.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: true,
                uvTop: 1.0,
                uvBottom: 0.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        emitters.compactMap { emitter in
            emitter?.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}

/// Fourth-job Dragon Knight charging pierce floating STR counters (`ef_dk_chargingpierce`).
@MainActor
public final class ChargingPierceNewEffect: ParticleEffect {
    private static let slotOffsets: [SIMD3<Float>] = [
        SIMD3<Float>(-7.5, -23.45, 0.0),
        SIMD3<Float>(-3.75, -23.45, 0.0),
        SIMD3<Float>(0.0, -23.45, 0.0),
        SIMD3<Float>(3.75, -23.45, 0.0),
        SIMD3<Float>(7.5, -23.45, 0.0),
        SIMD3<Float>(-7.5, -20.0, 0.0),
        SIMD3<Float>(-3.75, -20.0, 0.0),
        SIMD3<Float>(0.0, -20.0, 0.0),
        SIMD3<Float>(3.75, -20.0, 0.0),
        SIMD3<Float>(7.5, -20.0, 0.0),
    ]

    private var emitters: [STRParticle] = []

    public func setCount(_ count: Int) {
        guard count >= 0, count <= 10 else {
            return
        }
        if emitters.count > count {
            close()
        }
        for index in emitters.count..<count {
            let offset = Self.slotOffsets[index]
            let emitter = STRParticle(position: position)
            emitter.load("DRAGON_KNIGHT\\DK_CHARGINGPIERCE\\chargingpierce_cast2\\chargingpierce_cast2.str")
            emitter.offset = offset
            emitter.holdLastFrame = true
            emitter.scale = 0.75
            emitter.renderMode = .screen
            emitters.append(emitter)
        }
    }

    public override func open(context: EffectTickContext) {
        retained = true
        if effectLevel > 0 {
            setCount(min(effectLevel, 10))
        }
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let yaw = context.world.cameraYawDegrees
        let pitch = context.world.cameraPitchDegrees

        for emitter in emitters {
            emitter.position = position + ParticleMath.viewOffsetToEffectOffset(
                emitter.offset,
                cameraYawDegrees: yaw,
                cameraPitchDegrees: pitch
            )
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        emitters.compactMap { emitter in
            emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}
