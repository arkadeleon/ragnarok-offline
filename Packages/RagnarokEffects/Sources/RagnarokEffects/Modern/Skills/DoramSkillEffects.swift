//
//  DoramSkillEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Grid of looping Nyanggrass STR tufts scaled by skill level (`ef_su_lope`).
@MainActor
public final class NyanggrassEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var gridSize: Int = 0

    public override func open(context: EffectTickContext) {
        emitters.removeAll()
        switch effectLevel {
        case 1, 2:
            gridSize = 5
        case 3, 4:
            gridSize = 7
        case 5:
            gridSize = 9
        default:
            gridSize = 0
        }

        let half = gridSize / 2
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let pos = SIMD3<Float>(
                    position.x + Float((col - half) * 5),
                    position.y,
                    position.z + Float((row - half) * 5)
                )
                let emitter = STRParticle(position: pos)
                emitter.isLooping = true
                emitter.renderMode = .screen
                emitter.load("su_nyanggrass\\su_nyanggrass.str")
                emitters.append(emitter)
            }
        }
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for emitter in emitters {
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

/// Rising green smoke clouds and sparkling powder sprites (`ef_su_cn_powdering`).
@MainActor
public final class PowderingEffect: ParticleEffect {
    private struct SmokeItem {
        let particle: Particle
        var state: Int = 0
        var targetAlpha: Int = 50
        var durationSteps: Int = 30
        var growthRate: Float = 0.1
    }

    private struct SpriteItem {
        let particle: SpriteParticle
        var state: Int = 0
        var velocity: SIMD3<Float> = .zero
    }

    private var gridSize: Int = 0
    private var smokeItems: [SmokeItem] = []
    private var spriteItems: [SpriteItem] = []

    public override func open(context: EffectTickContext) {
        smokeItems.removeAll()
        spriteItems.removeAll()

        switch effectLevel {
        case 1, 2:
            gridSize = 3
        case 3, 4:
            gridSize = 5
        case 5:
            gridSize = 7
        default:
            gridSize = 0
        }

        let total = gridSize * gridSize
        let span = gridSize * 5
        let halfSpan = span / 2

        for index in 0..<total {
            let smoke = Particle(position: position)
            smoke.effectID = effectID
            smoke.groupIndex = 1
            smoke.columnIndex = index
            smoke.rowIndex = 0
            smoke.setTexture("smoke2.bmp")
            let ox = span > 0 ? Float(Int.random(in: 0..<span) - halfSpan + 1) : 1.0
            let oz = span > 0 ? Float(Int.random(in: 0..<span) - halfSpan + 1) : 1.0
            smoke.offset = SIMD3<Float>(ox, 0, oz)
            var item = SmokeItem(particle: smoke)
            resetSmoke(&item)
            smokeItems.append(item)
        }

        let sprPath = K2L("이팩트\\particle2.spr")
        let actPath = K2L("이팩트\\particle2.act")
        for index in 0..<total {
            let sprite = SpriteParticle(position: position)
            sprite.effectID = effectID
            sprite.groupIndex = 1
            sprite.columnIndex = index
            sprite.rowIndex = 0
            sprite.setSprite(sprPath)
            sprite.setAction(actPath)
            var item = SpriteItem(particle: sprite)
            resetSprite(&item)
            spriteItems.append(item)
        }

        if effectID == .ef_su_cn_powdering {
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\su_cn_powdering.wav"))
        }
    }

    public override func close() {
        smokeItems.removeAll()
        spriteItems.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        smokeItems.contains { $0.state != 2 } || spriteItems.contains { $0.state != 2 }
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)

        for index in smokeItems.indices where smokeItems[index].state != 2 {
            let particle = smokeItems[index].particle
            let targetAlpha = smokeItems[index].targetAlpha
            let step = max(1, targetAlpha / max(1, smokeItems[index].durationSteps))
            var alpha = Int(particle.alpha)

            if smokeItems[index].state == 0 {
                alpha += step
                if alpha >= targetAlpha {
                    alpha = targetAlpha
                    smokeItems[index].state = 1
                }
            } else if smokeItems[index].state == 1 {
                alpha -= step
                if alpha < 0 {
                    if !actorExists {
                        alpha = 0
                        smokeItems[index].state = 2
                    } else {
                        resetSmoke(&smokeItems[index])
                        continue
                    }
                }
            }

            particle.alpha = UInt8(max(0, min(255, alpha)))
            particle.scale += smokeItems[index].growthRate
            let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            particle.transform = rotX * scaleMatrix
            particle.position = SIMD3<Float>(position.x, position.y - 10.0, position.z) + particle.offset
            particle.elapsedFrames += 1
        }

        for index in spriteItems.indices where spriteItems[index].state != 2 {
            let particle = spriteItems[index].particle
            var alpha = Int(particle.alpha)

            if spriteItems[index].state == 0 {
                alpha += Int.random(in: 0..<30)
                if alpha >= 255 {
                    alpha = 254
                    spriteItems[index].state = 1
                }
            } else if spriteItems[index].state == 1 {
                alpha -= Int.random(in: 0..<30)
                if alpha < 0 {
                    if !actorExists {
                        alpha = 0
                        spriteItems[index].state = 2
                    } else {
                        resetSprite(&spriteItems[index])
                        continue
                    }
                }
            }

            particle.alpha = UInt8(max(0, min(255, alpha)))
            spriteItems[index].velocity.y += Float(Int.random(in: 0..<10)) * 0.01
            particle.position = position + spriteItems[index].velocity
            particle.elapsedFrames += 1
            particle.advanceFrame(assets: context.assets)
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for item in smokeItems where item.state != 2 && item.particle.alpha > 0 {
            item.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
        for item in spriteItems where item.state != 2 && item.particle.alpha > 0 {
            item.particle.render(into: &collector, assets: assets)
        }
    }

    private func resetSmoke(_ item: inout SmokeItem) {
        let particle = item.particle
        particle.scale = 0.0
        particle.alpha = 0
        let durationSteps = Int.random(in: 0..<21) + 30
        let r1 = Int.random(in: 0..<50)
        item.durationSteps = durationSteps
        item.growthRate = (Float(r1 + 1) * 0.1 + 6.0) / Float(durationSteps * 2)
        item.targetAlpha = Int.random(in: 0..<100) + 50
        item.state = 0
        let r4 = UInt8(Int.random(in: 0..<100))
        let r5 = UInt8(Int.random(in: 0..<50))
        particle.setColor(115 - r5, 255, 150 - r4)
    }

    private func resetSprite(_ item: inout SpriteItem) {
        let span = gridSize * 5
        let halfSpan = span / 2
        let ox = span > 0 ? Float(Int.random(in: 0..<span) - halfSpan + 1) : 1.0
        let oy = Float(Int.random(in: 0..<7) + 7)
        let oz = span > 0 ? Float(Int.random(in: 0..<span) - halfSpan + 1) : 1.0
        item.velocity = SIMD3<Float>(ox, -oy, oz)
        item.state = 0
        item.particle.alpha = 0
        item.particle.scale = 0.5 - Float(Int.random(in: 0..<3) + 1) * 0.1
    }
}

/// Three bobbing and orbiting Doram sprite marbles (`ef_spritemable`).
@MainActor
public final class SpriteMableEffect: ParticleEffect {
    private struct Marble {
        let particle: SpriteParticle
        var yaw: Float
        var bob: Float
    }

    private var marbles: [Marble] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999
        marbles.removeAll()

        let paths: [(String, String)] = [
            (K2L("이팩트\\su_spritemable\\su_spritemable_green.spr"), K2L("이팩트\\su_spritemable\\su_spritemable_green.act")),
            (K2L("이팩트\\su_spritemable\\su_spritemable_red.spr"), K2L("이팩트\\su_spritemable\\su_spritemable_red.act")),
            (K2L("이팩트\\su_spritemable\\su_spritemable_blue.spr"), K2L("이팩트\\su_spritemable\\su_spritemable_blue.act")),
        ]

        for (index, pair) in paths.enumerated() {
            let particle = SpriteParticle(position: position, renderOptions: 1)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.scale = 0.3
            particle.alpha = 200
            particle.loopMode = .manual
            particle.setSprite(pair.0)
            particle.setAction(pair.1)
            marbles.append(Marble(particle: particle, yaw: Float(index) * 2.0943947, bob: 0.0))
        }
    }

    public override func close() {
        marbles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let cameraYaw = context.world.cameraYawDegrees
        for index in marbles.indices {
            marbles[index].yaw += 0.02
            marbles[index].bob += 0.05

            let yaw = marbles[index].yaw
            let bob = marbles[index].bob
            let particle = marbles[index].particle
            particle.position = SIMD3<Float>(
                position.x + sinf(yaw) * 6.0,
                position.y + sinf(bob) * 3.0 - 6.0,
                position.z + cosf(yaw) * 6.0
            )

            var angle = Int(Float(Int(yaw / EffectSpace.clientPi * 180.0) % 360) - cameraYaw)
            if angle < 0 {
                angle += 360
            }
            let frameIndex = (angle - 75) / 30
            particle.frame = frameIndex < 0 ? frameIndex + 12 : frameIndex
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
        for marble in marbles {
            marble.particle.render(into: &collector, assets: assets)
        }
    }
}

/// Orbiting 8-direction tuna sprite shield (`ef_tunaparty`).
@MainActor
public final class TunaPartyEffect: ParticleEffect {
    private var particle: SpriteParticle?
    private var phase: Float = 0.0

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999
        phase = 0.0

        let sprite = SpriteParticle(position: position, renderOptions: 0x101)
        sprite.effectID = effectID
        sprite.columnIndex = 1
        sprite.rowIndex = 0
        sprite.groupIndex = 1
        sprite.setSprite(K2L("이팩트\\su_tunaparty\\su_tunaparty.spr"))
        sprite.setAction(K2L("이팩트\\su_tunaparty\\su_tunaparty.act"))
        sprite.loopMode = .manual
        particle = sprite
    }

    public override func close() {
        particle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }
        phase += 0.05
        particle.position = SIMD3<Float>(
            position.x + sinf(phase) * 10.0,
            position.y - 10.0,
            position.z + cosf(phase) * 10.0
        )

        var angle = phase / EffectSpace.clientPi * 180.0
        if angle > 360.0 {
            angle -= Float(Int(angle / 360.0) * 360)
        }
        angle -= context.world.cameraYawDegrees
        if angle < 0.0 {
            angle += 360.0
        }
        var direction = Int((Double(angle) - 157.5) / 45.0)
        if direction < 0 {
            direction += 8
        }
        particle.frame = direction
        particle.elapsedFrames += 1
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        particle?.render(into: &collector, assets: assets)
    }
}

/// Snaring root-twist sprite attached to an actor (`ef_su_sv_roottwist`).
@MainActor
public final class RootTwistEffect: ParticleEffect {
    private var particle: SpriteParticle?

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999

        let sprite = SpriteParticle(position: position, renderOptions: 0x301)
        sprite.effectID = effectID
        sprite.columnIndex = 0
        sprite.rowIndex = 0
        sprite.groupIndex = 1
        sprite.setSprite(K2L("이팩트\\su_sv_roottwist\\su_sv_roottwist.spr"))
        sprite.setAction(K2L("이팩트\\su_sv_roottwist\\su_sv_roottwist.act"))
        sprite.frameDelay = 8.0
        sprite.depthOffset = 0.00015
        particle = sprite

        if effectID == .ef_su_sv_roottwist {
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\su_roottwist.wav"))
        }
    }

    public override func close() {
        particle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }
        particle.elapsedFrames += 1
        particle.position = SIMD3<Float>(position.x, position.y + 3.0, position.z)
        particle.advanceFrame(assets: context.assets)
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        particle?.render(into: &collector, assets: assets)
    }
}
