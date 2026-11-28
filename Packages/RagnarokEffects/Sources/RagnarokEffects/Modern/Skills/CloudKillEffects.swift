//
//  CloudKillEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Rising toxic cloud sprite grid (`ef_cloud_kill`).
@MainActor
public final class CloudKillEffect: ParticleEffect {
    private var particles: [SpriteParticle] = []
    private var hasScheduledFadeOut: Bool = false

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999
        particles.removeAll()
        hasScheduledFadeOut = false
    }

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        if !actorExists && !hasScheduledFadeOut {
            hasScheduledFadeOut = true
            emissionStopped = true
            effectLifetime = frame + 50
        }

        let spritePath = K2L("이팩트\\particle3.spr")
        let actionPath = K2L("이팩트\\particle3.act")

        if !emissionStopped {
            if frame % 5 == 0 {
                let center = SpriteParticle(position: position)
                center.setSprite(spritePath)
                center.setAction(actionPath)
                center.life = 10.0 / 60.0
                center.alpha = 220
                particles.append(center)
            }

            if frame % 9 == 0 {
                var offsetZ: Float = -10.0
                while offsetZ <= 10.0 {
                    var offsetX: Float = -10.0
                    while offsetX <= 10.0 {
                        let cellPos = SIMD3<Float>(
                            position.x + offsetX + Float.random(in: -1.5...1.5),
                            position.y,
                            position.z + offsetZ + Float.random(in: -1.5...1.5)
                        )
                        let puff = SpriteParticle(position: cellPos)
                        puff.setSprite(spritePath)
                        puff.setAction(actionPath)
                        puff.life = 40.0 / 60.0
                        puff.alpha = 180
                        particles.append(puff)
                        offsetX += 4.0
                    }
                    offsetZ += 4.0
                }
            }
        }

        for particle in particles {
            particle.elapsedFrames += 1
            particle.position.y -= 0.15
            particle.alpha = UInt8(max(Int(particle.alpha) - 4, 0))
            particle.advanceFrame(assets: context.assets)
        }
        particles.removeAll { !$0.isActive }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for particle in particles where particle.alpha > 0 {
            particle.render(into: &collector, assets: assets)
        }
    }
}

/// Multi-layered toxic cloud field with ground circle, clouds, smoke, mist, and lightning (`ef_new_cloud_kill`).
@MainActor
public final class NewCloudKillEffect: ParticleEffect {
    private struct AtlasQuad {
        var offset: SIMD3<Float>
        var velocity: SIMD3<Float>
        var scale: Float
        var alpha: Int
        var uvLeft: Float
        var uvRight: Float
        var uvTop: Float
        var uvBottom: Float
        var elapsedFrames: Int
        var maxFrames: Int
    }

    private var circleAlpha: Int = 0
    private var circleCycleFrame: Int = 0
    private var clouds: [AtlasQuad] = []
    private var smokes: [AtlasQuad] = []
    private var mists: [AtlasQuad] = []
    private var lightningCell: Int = 0
    private var lightningAlpha: Int = 0
    private var lightningOffset: SIMD3<Float> = .zero

    public override func open(context: EffectTickContext) {
        circleAlpha = 0
        circleCycleFrame = 0
        resetCloudLayer()
        resetSmokeLayer()
        resetMistLayer()
        lightningCell = 0
        lightningAlpha = 0
        lightningOffset = .zero
    }

    public override func close() {
        clouds.removeAll()
        smokes.removeAll()
        mists.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        circleCycleFrame = (circleCycleFrame + 1) % 300
        if circleCycleFrame < 60 {
            circleAlpha = min(255, circleCycleFrame * 4)
        } else if circleCycleFrame > 240 {
            circleAlpha = max(0, (300 - circleCycleFrame) * 4)
        } else {
            circleAlpha = 255
        }

        if frame > 0 && frame % 300 == 0 {
            resetCloudLayer()
        }

        updateLayer(&clouds, driftY: -0.05)
        updateLayer(&smokes, driftY: -0.12)
        updateLayer(&mists, driftY: -0.04)

        if frame % 18 == 0 {
            lightningCell = Int.random(in: 0..<4)
            lightningAlpha = 220
            let spot = ParticleMath.randomDiscPoint(center: .zero, radius: 18.0)
            lightningOffset = SIMD3<Float>(spot.x, -8.0, spot.z)
        } else {
            lightningAlpha = max(0, lightningAlpha - 25)
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        let circleTexture = assets?.texture(atPath: "effect\\new_cloud_kill\\ef_cloud_circle.tga")
        let cloudTexture = assets?.texture(atPath: "effect\\new_cloud_kill\\ef_cloud_kill.tga")
        let lightningTexture = assets?.texture(atPath: "effect\\new_cloud_kill\\ef_comm_lightning_cloud.tga")

        if circleAlpha > 0 {
            let circle = Particle(position: position)
            circle.setTexture("effect\\new_cloud_kill\\ef_cloud_circle.tga")
            circle.alpha = UInt8(circleAlpha)
            circle.destinationBlend = EffectBlendFactor.one.rawValue
            let yawRadians = -(world.cameraYawDegrees / 180.0 * EffectSpace.clientPi)
            let rotY = EffectSpace.rotationY(radians: yawRadians)
            let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
            let scaleMatrix = ParticleMath.makeScaleMatrix(24.0, 24.0, 1.0)
            let offsetMatrix = ParticleMath.makeTranslationMatrix(SIMD3<Float>(0, -0.5, 0))
            circle.transform = offsetMatrix * rotY * rotX * scaleMatrix
            if circleTexture != nil {
                circle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
            }
        }

        if cloudTexture != nil {
            renderAtlasLayer(clouds, texturePath: "effect\\new_cloud_kill\\ef_cloud_kill.tga", dstBlend: EffectBlendFactor.one.rawValue, into: &collector, world: world, assets: assets)
            renderAtlasLayer(smokes, texturePath: "effect\\new_cloud_kill\\ef_cloud_kill.tga", dstBlend: EffectBlendFactor.one.rawValue, into: &collector, world: world, assets: assets)
            renderAtlasLayer(mists, texturePath: "effect\\new_cloud_kill\\ef_cloud_kill.tga", dstBlend: EffectBlendFactor.one.rawValue, into: &collector, world: world, assets: assets)
        }

        if lightningAlpha > 0 && lightningTexture != nil {
            let col = lightningCell % 2
            let row = lightningCell / 2
            let bolt = Particle(position: position + lightningOffset)
            bolt.setTexture("effect\\new_cloud_kill\\ef_comm_lightning_cloud.tga")
            bolt.alpha = UInt8(lightningAlpha)
            bolt.destinationBlend = EffectBlendFactor.one.rawValue
            bolt.transform = ParticleMath.makeScaleMatrix(7.0, 7.0, 1.0)
            bolt.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: Float(row) * 0.5,
                uvBottom: Float(row + 1) * 0.5,
                uvLeft: Float(col) * 0.5,
                uvRight: Float(col + 1) * 0.5
            )
        }
    }

    private func resetCloudLayer() {
        clouds.removeAll()
        clouds.reserveCapacity(100)
        for _ in 0..<100 {
            let spot = ParticleMath.randomDiscPoint(center: .zero, radius: 22.0)
            let col = Int.random(in: 1...2)
            clouds.append(
                AtlasQuad(
                    offset: SIMD3<Float>(spot.x, -Float.random(in: 2.0...10.0), spot.z),
                    velocity: SIMD3<Float>(Float.random(in: -0.05...0.05), 0, Float.random(in: -0.05...0.05)),
                    scale: Float.random(in: 3.5...6.5),
                    alpha: 160,
                    uvLeft: Float(col) * 0.25,
                    uvRight: Float(col + 1) * 0.25,
                    uvTop: 0.5,
                    uvBottom: 0.75,
                    elapsedFrames: 0,
                    maxFrames: 300
                )
            )
        }
    }

    private func resetSmokeLayer() {
        smokes.removeAll()
        smokes.reserveCapacity(30)
        for _ in 0..<30 {
            let spot = ParticleMath.randomDiscPoint(center: .zero, radius: 20.0)
            let col = Int.random(in: 0..<4)
            smokes.append(
                AtlasQuad(
                    offset: SIMD3<Float>(spot.x, -Float.random(in: 1.0...6.0), spot.z),
                    velocity: SIMD3<Float>(Float.random(in: -0.04...0.04), 0, Float.random(in: -0.04...0.04)),
                    scale: Float.random(in: 3.0...5.5),
                    alpha: 140,
                    uvLeft: Float(col) * 0.25,
                    uvRight: Float(col + 1) * 0.25,
                    uvTop: 0.0,
                    uvBottom: 0.25,
                    elapsedFrames: Int.random(in: 0..<120),
                    maxFrames: 180
                )
            )
        }
    }

    private func resetMistLayer() {
        mists.removeAll()
        mists.reserveCapacity(30)
        for _ in 0..<30 {
            let spot = ParticleMath.randomDiscPoint(center: .zero, radius: 22.0)
            mists.append(
                AtlasQuad(
                    offset: SIMD3<Float>(spot.x, -Float.random(in: 1.0...5.0), spot.z),
                    velocity: SIMD3<Float>(Float.random(in: -0.03...0.03), 0, Float.random(in: -0.03...0.03)),
                    scale: Float.random(in: 4.0...7.0),
                    alpha: 120,
                    uvLeft: 0.0,
                    uvRight: 0.25,
                    uvTop: 0.5,
                    uvBottom: 0.75,
                    elapsedFrames: Int.random(in: 0..<150),
                    maxFrames: 240
                )
            )
        }
    }

    private func updateLayer(_ quads: inout [AtlasQuad], driftY: Float) {
        for index in quads.indices {
            quads[index].elapsedFrames += 1
            quads[index].offset += quads[index].velocity
            quads[index].offset.y += driftY
            if quads[index].elapsedFrames >= quads[index].maxFrames {
                let spot = ParticleMath.randomDiscPoint(center: .zero, radius: 20.0)
                quads[index].offset = SIMD3<Float>(spot.x, -Float.random(in: 1.0...6.0), spot.z)
                quads[index].elapsedFrames = 0
            }
        }
    }

    private func renderAtlasLayer(
        _ quads: [AtlasQuad],
        texturePath: String,
        dstBlend: Int32,
        into collector: inout EffectPrimitiveBatchCollector,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for quad in quads where quad.alpha > 0 {
            let particle = Particle(position: position + quad.offset)
            particle.setTexture(texturePath)
            particle.alpha = UInt8(quad.alpha)
            particle.destinationBlend = dstBlend
            particle.transform = ParticleMath.makeScaleMatrix(quad.scale, quad.scale, 1.0)
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: quad.uvTop,
                uvBottom: quad.uvBottom,
                uvLeft: quad.uvLeft,
                uvRight: quad.uvRight
            )
        }
    }
}
