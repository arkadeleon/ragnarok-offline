//
//  NewCloudKillEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Multi-layered toxic cloud field with ground circle, clouds, smoke, mist, and lightning (`ef_new_cloud_kill`).
final class NewCloudKillEffect: ParticleEffect {
    private struct CircleEmitter {
        let particle: Particle
        var angle: Float = 0
        var animationState: Int = 0
    }

    private struct CloudEmitter {
        let particle: Particle
        var frameIndex: Int = 0
        var angle: Float = 0
        var speedParameter: Float = 0
        var animationState: Int = 0
    }

    private struct SmokeEmitter {
        let particle: Particle
        var frameIndex: Int = 0
        var maxAlpha: Int = 0
        var speedParameter: Float = 0
        var animationState: Int = 0
    }

    private struct LightningEmitter {
        let particle: Particle
        var frameIndex: Int = 0
        var angle: Float = 0
        var phaseParameter: Int = 0
        var animationState: Int = 0
    }

    private struct MistEmitter {
        let particle: Particle
        var maxAlpha: Int = 0
        var speedParameter: Float = 0
        var animationState: Int = 0
    }

    private let resetIntervalTicks = 300

    private var circleResetTick: Int = 0
    private var cloudResetTick: Int = 0
    private var circleEmitters: [CircleEmitter] = []
    private var cloudEmitters: [CloudEmitter] = []
    private var smokeEmitters: [SmokeEmitter] = []
    private var lightningEmitters: [LightningEmitter] = []
    private var mistEmitters: [MistEmitter] = []

    override func open(context: EffectTickContext) {
        circleResetTick = context.currentTick
        cloudResetTick = context.currentTick
        circleEmitters.removeAll()
        cloudEmitters.removeAll()
        smokeEmitters.removeAll()
        lightningEmitters.removeAll()
        mistEmitters.removeAll()

        let circleParticle = Particle(position: position)
        circleParticle.effectID = effectID
        circleParticle.columnIndex = 1
        circleParticle.rowIndex = 0
        circleParticle.groupIndex = 1
        circleParticle.setTexture("effect\\new_cloud_kill\\ef_cloud_circle.tga")
        circleParticle.scale = 20.0
        var circleEmitter = CircleEmitter(particle: circleParticle)
        resetCircleParticle(&circleEmitter)
        circleEmitters.append(circleEmitter)

        cloudEmitters.reserveCapacity(100)
        for index in 0..<100 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.setTexture("effect\\new_cloud_kill\\ef_cloud_kill.tga")
            var emitter = CloudEmitter(particle: particle)
            resetCloudParticle(&emitter)
            cloudEmitters.append(emitter)
        }

        smokeEmitters.reserveCapacity(30)
        for index in 0..<30 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.setTexture("effect\\new_cloud_kill\\ef_cloud_kill.tga")
            var emitter = SmokeEmitter(particle: particle)
            resetSmokeParticle(&emitter)
            emitter.particle.elapsedFrames = -Int.random(in: 0..<71)
            smokeEmitters.append(emitter)
        }

        let lightningParticle = Particle(position: position)
        lightningParticle.effectID = effectID
        lightningParticle.columnIndex = 1
        lightningParticle.rowIndex = 0
        lightningParticle.groupIndex = 1
        lightningParticle.setTexture("effect\\new_cloud_kill\\ef_comm_lightning_cloud.tga")
        lightningParticle.alpha = 255
        var lightningEmitter = LightningEmitter(particle: lightningParticle)
        resetLightning(&lightningEmitter)
        lightningEmitter.phaseParameter = 50
        lightningEmitters.append(lightningEmitter)

        mistEmitters.reserveCapacity(30)
        for index in 0..<30 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.setTexture("effect\\new_cloud_kill\\ef_cloud_kill.tga")
            var emitter = MistEmitter(particle: particle)
            resetMistParticle(&emitter)
            emitter.particle.elapsedFrames = -Int.random(in: 0..<80)
            mistEmitters.append(emitter)
        }
    }

    override func close() {
        circleEmitters.removeAll()
        cloudEmitters.removeAll()
        smokeEmitters.removeAll()
        lightningEmitters.removeAll()
        mistEmitters.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        let shouldResetCircle = context.currentTick - circleResetTick > resetIntervalTicks
        for index in circleEmitters.indices {
            if shouldResetCircle {
                resetCircleParticle(&circleEmitters[index])
            }
            updateCircleParticle(&circleEmitters[index])
            circleEmitters[index].particle.elapsedFrames -= 1
        }
        if shouldResetCircle {
            circleResetTick = context.currentTick
        }

        let shouldResetCloud = context.currentTick - cloudResetTick > resetIntervalTicks
        for index in cloudEmitters.indices {
            if shouldResetCloud {
                resetCloudParticle(&cloudEmitters[index])
            }
            updateCloudParticle(&cloudEmitters[index], cameraPitchDegrees: context.world.cameraPitchDegrees)
        }
        if shouldResetCloud {
            cloudResetTick = context.currentTick
        }

        for index in smokeEmitters.indices {
            smokeEmitters[index].particle.elapsedFrames += 1
            if smokeEmitters[index].particle.elapsedFrames > 0 {
                updateSmokeParticle(&smokeEmitters[index], cameraPitchDegrees: context.world.cameraPitchDegrees)
            }
        }

        for index in lightningEmitters.indices {
            updateLightningParticle(
                &lightningEmitters[index],
                cameraPitchDegrees: context.world.cameraPitchDegrees,
                cameraYawDegrees: context.world.cameraYawDegrees
            )
            lightningEmitters[index].particle.elapsedFrames += 1
        }

        for index in mistEmitters.indices {
            mistEmitters[index].particle.elapsedFrames += 1
            if mistEmitters[index].particle.elapsedFrames > 0 {
                updateMistParticle(&mistEmitters[index], cameraPitchDegrees: context.world.cameraPitchDegrees)
            }
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for emitter in circleEmitters where emitter.animationState == 0 {
            emitter.particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                depthTest: true
            )
        }

        for emitter in cloudEmitters where emitter.animationState == 0 {
            let frame = emitter.frameIndex
            emitter.particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.5,
                uvBottom: 0.75,
                uvLeft: Float(frame + 1) * 0.25,
                uvRight: Float(frame + 2) * 0.25,
                depthTest: true
            )
        }

        for emitter in smokeEmitters where emitter.particle.elapsedFrames > 0 {
            let frame = emitter.frameIndex
            emitter.particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 0.25,
                uvLeft: Float(frame) * 0.25,
                uvRight: Float(frame + 1) * 0.25,
                depthTest: true
            )
        }

        for emitter in lightningEmitters where emitter.animationState > 0 {
            let column = emitter.frameIndex % 2
            let row = emitter.frameIndex / 2
            emitter.particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: Float(row) * 0.5,
                uvBottom: Float(row + 1) * 0.5,
                uvLeft: Float(column) * 0.5,
                uvRight: Float(column + 1) * 0.5,
                depthTest: true
            )
        }

        for emitter in mistEmitters where emitter.particle.elapsedFrames > 0 {
            emitter.particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.5,
                uvBottom: 0.75,
                uvLeft: 0.0,
                uvRight: 0.25,
                depthTest: true
            )
        }
    }

    private func resetCircleParticle(_ emitter: inout CircleEmitter) {
        emitter.particle.alpha = 255
        emitter.angle = 0.0
        emitter.particle.elapsedFrames = 60
        emitter.animationState = 0
    }

    private func resetCloudParticle(_ emitter: inout CloudEmitter) {
        emitter.frameIndex = Int.random(in: 0..<2)
        let angle = Int.random(in: 0..<360)
        emitter.particle.offset = [
            EffectSpace.cosine(degrees: angle) * 18.0,
            0.0,
            EffectSpace.sine(degrees: angle) * 18.0,
        ]
        emitter.particle.alpha = 255
        emitter.particle.scale = Float(Int.random(in: 0..<31)) * 0.1 + 2.0
        emitter.speedParameter = Float(Int.random(in: 0..<31)) * 0.01 + 0.05
        emitter.animationState = 0
    }

    private func resetSmokeParticle(_ emitter: inout SmokeEmitter) {
        emitter.particle.alpha = 0
        emitter.animationState = 0
        emitter.particle.elapsedFrames = 0
        emitter.particle.scale = Float(Int.random(in: 0..<51)) * 0.1 + 7.0

        let spread = Float(Int.random(in: 0..<13) + 2)
        let angle = Int.random(in: 0..<360)
        emitter.particle.offset = [
            spread * EffectSpace.cosine(degrees: angle),
            emitter.particle.scale * -0.5,
            spread * EffectSpace.sine(degrees: angle),
        ]

        emitter.frameIndex = Int.random(in: 0..<4)
        emitter.maxAlpha = Int.random(in: 0..<151) + 50
        emitter.speedParameter = Float(Int.random(in: 0..<10)) * 0.01 + 0.05
    }

    private func resetLightning(_ emitter: inout LightningEmitter) {
        emitter.particle.scale = Float(Int.random(in: 0..<5)) + 10.0
        emitter.animationState = 10
        emitter.frameIndex = Int.random(in: 0..<4)
        emitter.phaseParameter = Int.random(in: 0..<50) + 10
        emitter.angle = Float(Int.random(in: 0..<360))
        let z = Float(Int.random(in: 0..<10))
        let x = Float(Int.random(in: 0..<10))
        emitter.particle.offset = [x - 5.0, -10.0, z - 5.0]
        emitter.particle.elapsedFrames = 0
    }

    private func resetMistParticle(_ emitter: inout MistEmitter) {
        emitter.particle.alpha = 0
        emitter.maxAlpha = Int.random(in: 0..<50) + 150
        emitter.animationState = 0
        emitter.particle.elapsedFrames = 0

        let spread = Float(Int.random(in: 0..<15) + 2)
        let angle = Int.random(in: 0..<360)
        emitter.particle.offset = [
            spread * EffectSpace.cosine(degrees: angle),
            0.0,
            spread * EffectSpace.sine(degrees: angle),
        ]
        emitter.particle.scale = Float(Int.random(in: 0..<10)) * 0.1 + 0.5
        emitter.speedParameter = Float(Int.random(in: 0..<30)) * 0.01 + 0.05
    }

    private func updateCircleParticle(_ emitter: inout CircleEmitter) {
        let particle = emitter.particle
        if particle.elapsedFrames == 0 {
            emitter.animationState = 1
            return
        }

        let angle = Int(emitter.angle + 1.0) % 360
        emitter.angle = Float(angle)
        particle.alpha = UInt8(clamping: Int(Float(particle.elapsedFrames) * 4.25))

        let zRadians = Float(angle) / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationX(radians: 1.570796) * EffectSpace.rotationZ(radians: zRadians)
        let scaleMatrix = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotation * scaleMatrix
        particle.position = position
    }

    private func updateCloudParticle(_ emitter: inout CloudEmitter, cameraPitchDegrees: Float) {
        let particle = emitter.particle
        let alpha = max(Int(particle.alpha) - 3, 0)
        particle.alpha = UInt8(alpha)
        if alpha == 0 {
            emitter.animationState = 1
            return
        }

        particle.scale -= particle.scale / Float(alpha)
        particle.offset.y -= emitter.speedParameter
        particle.position = particle.offset + position

        let angle = Int(emitter.angle + 1.0) % 360
        emitter.angle = Float(angle)

        let pitchRadians = cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let zRadians = Float(angle) / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationX(radians: pitchRadians) * EffectSpace.rotationZ(radians: zRadians)
        let scaleMatrix = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotation * scaleMatrix
    }

    private func updateSmokeParticle(_ emitter: inout SmokeEmitter, cameraPitchDegrees: Float) {
        let particle = emitter.particle
        let maximum = emitter.maxAlpha
        if emitter.animationState == 0 {
            let alpha = min(Int(particle.alpha) + 2, maximum)
            particle.alpha = UInt8(clamping: alpha)
            if alpha == maximum {
                emitter.animationState = 1
            }
        } else if emitter.animationState == 1 {
            let alpha = max(Int(particle.alpha) - 1, 0)
            particle.alpha = UInt8(alpha)
            if alpha == 0 {
                resetSmokeParticle(&emitter)
                return
            }
            particle.scale -= particle.scale / Float(alpha)
        }

        particle.offset.y -= emitter.speedParameter
        particle.position = particle.offset + position

        let pitchRadians = cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationX(radians: pitchRadians)
        let scaleMatrix = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotation * scaleMatrix
    }

    private func updateLightningParticle(
        _ emitter: inout LightningEmitter,
        cameraPitchDegrees: Float,
        cameraYawDegrees: Float
    ) {
        let particle = emitter.particle
        if particle.elapsedFrames >= emitter.phaseParameter {
            resetLightning(&emitter)
            return
        }

        let state = max(emitter.animationState - 1, 0)
        particle.alpha = UInt8(clamping: state * 25)
        emitter.animationState = state

        let pitchRadians = cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let zRadians = emitter.angle / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationX(radians: pitchRadians) * EffectSpace.rotationZ(radians: zRadians)
        let scaleMatrix = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotation * scaleMatrix

        let yawRadians = cameraYawDegrees / 180.0 * EffectSpace.clientPi
        let yawMatrix = EffectSpace.rotationY(radians: yawRadians)
        particle.position = EffectSpace.transformVector(particle.offset, by: yawMatrix) + position
    }

    private func updateMistParticle(_ emitter: inout MistEmitter, cameraPitchDegrees: Float) {
        let particle = emitter.particle
        let maximum = emitter.maxAlpha
        if emitter.animationState == 0 {
            let alpha = min(Int(particle.alpha) + 5, maximum)
            particle.alpha = UInt8(clamping: alpha)
            if alpha == maximum {
                emitter.animationState = 1
            }
        } else if emitter.animationState == 1 {
            let alpha = max(Int(particle.alpha) - 2, 0)
            particle.alpha = UInt8(alpha)
            if alpha == 0 {
                resetMistParticle(&emitter)
                return
            }
            particle.scale = (particle.scale / Float(maximum)) * Float(alpha)
        }

        particle.offset.y -= emitter.speedParameter
        particle.position = particle.offset + position

        let pitchRadians = cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationX(radians: pitchRadians)
        let scaleMatrix = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotation * scaleMatrix
    }
}
