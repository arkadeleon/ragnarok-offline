//
//  PowderingEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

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
