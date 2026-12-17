//
//  ThrowItemEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokRendering
import simd

/// Arced spinning item projectiles with multi-segment trails (`ef_throwitem` .. `ef_kaihou`).
final class ThrowItemEffect: ParticleEffect {
    private struct ProjectileParticleState {
        let particle: Particle
        var angle: Float
        var speedParameter: Float
        var headingDegrees: Int
        var distance: Float
        var alphaValue: Int
    }

    var charmCount: Int = 1
    var charmType: Int = 0

    private var projectiles: [ProjectileParticleState] = []
    private var launchPosition: SIMD3<Float> = .zero
    private var destinationPosition: SIMD3<Float> = .zero
    private var travelFrames: Int = 1
    private var launchDelay: Int = 0
    private var projectileCount: Int = 1
    private var trailCount: Int = 4
    private var heightDelta: Float = 0.0
    private var arcHeight: Float = 0.0
    private var trailOffset: SIMD3<Float> = .zero
    private var trailRotation: Float = 0.0
    private var trailAlpha: Int = 255
    private var actorYaw: Float?

    override func open(context: EffectTickContext) {
        actorYaw = ownerObjectID.flatMap { context.world.targetState(for: $0)?.facingAngle }
        let (origin, destination) = directionalEndpoints()
        launchPosition = origin
        destinationPosition = destination
        switch effectID {
        case .ef_throw_happokunai:
            projectileCount = 8
        case .ef_throw_multiple_coin:
            projectileCount = 10
        case .ef_kaihou:
            projectileCount = max(1, charmCount)
            trailCount = 1
        default:
            projectileCount = 1
            trailCount = 4
        }

        switch effectID {
        case .ef_throwitem7, .ef_throwitem8, .ef_throwitem9, .ef_throwitem10:
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\닌자_던지기.wav"))
        case .ef_throwitem:
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "_heal_effect.wav"))
        case .ef_throwitem11:
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\G스포어익스플로젼.wav"))
        default:
            break
        }

        for row in 0..<projectileCount {
            for column in 0..<trailCount {
                let particle = Particle(position: launchPosition)
                particle.effectID = effectID
                particle.columnIndex = column
                particle.rowIndex = row
                particle.groupIndex = 1

                var state = ProjectileParticleState(
                    particle: particle,
                    angle: 0.0,
                    speedParameter: 2.0,
                    headingDegrees: 0,
                    distance: 0.0,
                    alphaValue: 255
                )

                configureParticle(&state)
                initTrajectory(&state)
                projectiles.append(state)
            }
        }
    }

    override func close() {
        projectiles.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)

        for index in projectiles.indices {
            let particle = projectiles[index].particle
            particle.position = position

            if launchDelay <= frame {
                var rotation = projectiles[index].angle
                if particle.columnIndex == 0 {
                    rotation = Float(Int(rotation + 45.0) % 360)
                } else {
                    trailAlpha -= (particle.columnIndex != 1 ? 25 : 150)
                    projectiles[index].alphaValue = max(0, trailAlpha)
                    particle.alpha = UInt8(clamping: projectiles[index].alphaValue)
                    particle.offset = trailOffset
                    rotation = trailRotation
                }

                let denom = max(1, travelFrames)
                let progress = Float(frame) / Float(denom)
                var height: Float = 0.0

                if progress > 1.05 {
                    let nextAlpha = max(projectiles[index].alphaValue - 20, 0)
                    projectiles[index].alphaValue = nextAlpha
                    particle.alpha = UInt8(clamping: nextAlpha)
                } else {
                    let speed = projectiles[index].speedParameter
                    let dist = projectiles[index].distance
                    let verticalRatio = dist > 0 ? (speed / dist) : 0.0
                    let heading = projectiles[index].headingDegrees
                    particle.offset += [
                        speed * EffectSpace.cosine(degrees: heading),
                        verticalRatio * heightDelta,
                        speed * EffectSpace.sine(degrees: heading)
                    ]
                    let arcDegrees = Int(progress * 180.0)
                    height = EffectSpace.sine(degrees: arcDegrees) * arcHeight
                }

                projectiles[index].angle = rotation
                trailOffset = particle.offset
                trailRotation = rotation
                trailAlpha = projectiles[index].alphaValue

                if projectiles[index].alphaValue > 0 {
                    let rotY = EffectSpace.rotationY(radians: rotation / 180.0 * EffectSpace.clientPi)
                    let scaling = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
                    var renderOffset = particle.offset
                    renderOffset.y -= height
                    let translation = EffectSpace.makeTranslationMatrix(renderOffset)
                    particle.transform = translation * rotY * rotX * scaling

                    if effectID == .ef_throw_happokunai,
                       particle.rowIndex == 0,
                       particle.columnIndex == 0,
                       let ownerObjectID,
                       let state = context.world.targetState(for: ownerObjectID) {
                        let nextYaw = Float(Int((actorYaw ?? state.facingAngle) + 45.0) % 360)
                        actorYaw = nextYaw
                        context.world.applyTargetModifier(.facingYaw(degrees: nextYaw, durationTicks: 2), to: ownerObjectID)
                    }
                }
            }

            particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for projectile in projectiles where projectile.alphaValue > 0 {
            projectile.particle.collect(into: &collector, context: context, usesTransformDirectly: true, depthTest: true)
        }
    }

    private func configureParticle(_ state: inout ProjectileParticleState) {
        let particle = state.particle
        let potionKind = effectArgument == -1 ? 1 : effectArgument

        switch effectID {
        case .ef_throwitem:
            effectLifetime = 300
            arcHeight = 30.0
            initTrajectory(&state)
            particle.setTexture("유저인터페이스\\item\\빈병.bmp")
            particle.scale = 1.5
            particle.setColor(135, 255, 135)
            state.angle = 0.0
            state.speedParameter = max(0.1, state.distance / 25.0)
            particle.alpha = 255
            state.alphaValue = 255
            particle.offset = [launchPosition.x, launchPosition.y - 8.0, launchPosition.z]
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue

        case .ef_throwitem2:
            particle.setTexture("유저인터페이스\\item\\빈포션병.bmp")
            initPotionParticle(&state, kind: potionKind)

        case .ef_throwitem3:
            effectLifetime = 300
            arcHeight = 10.0
            particle.setTexture("유저인터페이스\\item\\돌.bmp")
            particle.scale = 1.0
            particle.setColor(255, 255, 255)
            state.angle = 0.0
            state.speedParameter = 2.0
            particle.alpha = 255
            state.alphaValue = 255
            particle.offset = [launchPosition.x, launchPosition.y - 8.0, launchPosition.z]
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue

        case .ef_throwitem4:
            launchDelay = 5
            particle.setTexture("유저인터페이스\\item\\화염병.bmp")
            initFlameParticle(&state)

        case .ef_throwitem5:
            particle.setTexture("유저인터페이스\\item\\버서크포션.bmp")
            initPotionParticle(&state, kind: potionKind)

        case .ef_throwitem6:
            particle.setTexture("유저인터페이스\\item\\베넘나이프.bmp")
            initSpinParticle(&state)

        case .ef_throwitem7:
            particle.setTexture("유저인터페이스\\item\\수리검.bmp")
            initSpinParticle(&state)

        case .ef_throwitem8:
            particle.setTexture("유저인터페이스\\item\\쿠나이_독.bmp")
            initSpinParticle(&state)

        case .ef_throwitem9:
            particle.setTexture("유저인터페이스\\item\\풍마_열화.bmp")
            initSpinParticle(&state)

        case .ef_throwitem10:
            particle.setTexture("effect\\coin_a.bmp")
            initSpinParticle(&state)

        case .ef_throwitem11:
            particle.setTexture("유저인터페이스\\item\\폭탄버섯포자.bmp")
            initPotionParticle(&state, kind: potionKind)

        case .ef_throwitem4_1:
            launchDelay = 10
            particle.setTexture("유저인터페이스\\item\\염산병.bmp")
            initFlameParticle(&state)

        case .ef_throw_bakuretsu, .ef_throw_happokunai:
            effectLifetime = 200
            arcHeight = 1.0
            particle.setTexture("유저인터페이스\\item\\쿠나이_독.bmp")
            particle.scale = 3.0
            particle.setColor(255, 200, 255)
            state.angle = 330.0
            state.speedParameter = 1.5
            particle.alpha = 255
            state.alphaValue = 255
            particle.offset = [launchPosition.x, launchPosition.y - 8.0, launchPosition.z]
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            if targetObjectID == nil && spawnRequest.targetWorldPosition == nil && destinationPosition == launchPosition {
                destinationPosition = [launchPosition.x - 8.0, launchPosition.y, launchPosition.z]
            }

        case .ef_throw_multiple_coin:
            effectLifetime = 200
            arcHeight = 10.0
            particle.setTexture("effect\\coin_a.bmp")
            particle.scale = 2.5
            particle.setColor(255, 200, 0)
            state.angle = 330.0
            state.speedParameter = 2.0
            particle.alpha = 255
            state.alphaValue = 255
            particle.offset = [launchPosition.x, launchPosition.y - 8.0, launchPosition.z]
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue

        case .ef_kaihou:
            switch charmType {
            case 2:
                particle.setTexture("effect\\WaterOrb.bmp")
            case 3:
                particle.setTexture("effect\\StoneOrb.bmp")
            case 1:
                particle.setTexture("effect\\FireOrb.bmp")
            case 4:
                particle.setTexture("effect\\LightningOrb.bmp")
            default:
                particle.setTexture("effect\\FireOrb.bmp")
            }
            effectLifetime = 200
            particle.scale = 2.0
            state.angle = 330.0
            state.speedParameter = 1.5
            particle.alpha = 255
            state.alphaValue = 255
            particle.offset = [launchPosition.x, launchPosition.y - 15.0, launchPosition.z]

        default:
            initSpinParticle(&state)
        }
    }

    private func initFlameParticle(_ state: inout ProjectileParticleState) {
        let particle = state.particle
        effectLifetime = 300
        arcHeight = 1.0
        initTrajectory(&state)
        particle.scale = 1.5
        particle.setColor(255, 255, 255)
        state.angle = 0.0
        particle.alpha = 255
        state.alphaValue = 255
        state.speedParameter = max(0.1, state.distance / 25.0)
        particle.offset = [launchPosition.x, launchPosition.y - 8.0, launchPosition.z]
        particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
    }

    private func initPotionParticle(_ state: inout ProjectileParticleState, kind: Int) {
        let particle = state.particle
        effectLifetime = 300
        arcHeight = 30.0
        initTrajectory(&state)
        particle.scale = 1.5
        state.angle = 0.0
        particle.alpha = 255
        state.alphaValue = 255
        state.speedParameter = max(0.1, state.distance / 25.0)
        particle.offset = [launchPosition.x, launchPosition.y - 8.0, launchPosition.z]

        if kind != 6 {
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        }

        switch kind {
        case 1: particle.setColor(255, 135, 135)
        case 2: particle.setColor(255, 205, 135)
        case 3: particle.setColor(255, 255, 135)
        case 4: particle.setColor(255, 255, 255)
        case 5: particle.setColor(135, 135, 255)
        case 6: particle.setColor(255, 255, 255)
        default: break
        }
    }

    private func initSpinParticle(_ state: inout ProjectileParticleState) {
        let particle = state.particle
        effectLifetime = 200
        arcHeight = 1.0
        particle.scale = 2.0
        particle.setColor(255, 200, 255)
        state.angle = 330.0
        state.speedParameter = 3.0
        particle.alpha = 255
        state.alphaValue = 255
        particle.offset = [launchPosition.x, launchPosition.y - 8.0, launchPosition.z]
        particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
    }

    private func initTrajectory(_ state: inout ProjectileParticleState) {
        let deltaX = destinationPosition.x - launchPosition.x
        let deltaZ = destinationPosition.z - launchPosition.z
        heightDelta = destinationPosition.y - launchPosition.y

        let heading = Int(EffectSpace.directionAngle(dx: deltaX, dz: deltaZ))
        let offset = effectID == .ef_throw_happokunai
            ? (360 / max(1, projectileCount)) * state.particle.rowIndex
            : 0
        state.headingDegrees = ((heading + offset) % 360 + 360) % 360

        let distance = hypotf(deltaX, deltaZ)
        state.distance = distance

        let speed = max(0.1, state.speedParameter)
        for step in 1..<100 {
            if Float(step) * speed > distance {
                travelFrames = step
                return
            }
        }
        travelFrames = 100
    }
}
