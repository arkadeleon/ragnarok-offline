//
//  EZ2STRScreenEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/23.
//

import Foundation
import RagnarokRendering
import simd

/// Screen/world STR particle effect runtime driven by `STRParticle` and `EZ2STRScreenEffectDefinition`.
public final class EZ2STRScreenEffect: STREffectRenderable {
    public let id: UUID
    public let effectID: EffectID

    public let definition: EZ2STRScreenEffectDefinition
    public let particle: STRParticle

    public let ownerObjectID: EffectTargetID?
    public let targetObjectID: EffectTargetID?
    public let sourceObjectID: EffectTargetID?
    public let attachmentKey: EffectAttachmentKey
    public let level: Int

    public private(set) var worldPosition: SIMD3<Float>
    public private(set) var elapsedTicks: Int = 0
    public private(set) var isAlive: Bool = true
    public private(set) var isFinished: Bool = false

    public var lifetimeTicks: Int

    public var fadePulse: Bool = false
    public var fadePulseScale: Float = 1.0
    public var followCamera: Bool
    public private(set) var overlayColor: UInt32 = 0

    public var overlayAlpha: Float {
        Float((overlayColor >> 24) & 0xFF) / 255.0
    }

    public private(set) var windowOffset: SIMD3<Float> = .zero
    public private(set) var isAttachedToWindow: Bool = false
    public private(set) var windowID: Int = -1
    public var isVisible: Bool = true

    private var lastCameraYaw: Float?
    private var baseOffset: SIMD2<Float> = .zero

    public init(
        id: UUID = UUID(),
        request: EffectSpawnRequest,
        definition: EZ2STRScreenEffectDefinition
    ) {
        self.id = id
        self.effectID = definition.effectID
        self.definition = definition

        self.ownerObjectID = request.ownerObjectID
        self.targetObjectID = request.targetObjectID
        self.sourceObjectID = request.sourceObjectID
        self.attachmentKey = request.attachmentKey
        self.level = request.level
        self.worldPosition = request.worldPosition

        self.fadePulse = definition.adjustsPositionWhenShrinkState
        self.followCamera = definition.followCamera

        let initialScale = definition.levelScales[request.level] ?? definition.defaultScale
        var initialAngle: Float = 0
        if definition.aimMode != .none, let sourceWorldPosition = request.sourceWorldPosition {
            initialAngle = definition.aimMode.angle(from: sourceWorldPosition, to: request.worldPosition)
        }

        let particle = STRParticle()
        particle.load(definition.expandedSTRPath())
        particle.renderMode = definition.renderMode
        particle.isLooping = definition.isLooping || definition.isHeadEffect
        particle.repeatCount = definition.defaultRepeatCount
        particle.transform = STREffectTransform(scale: initialScale, angle: initialAngle)
        self.particle = particle

        if let duration = request.duration, duration > 0 {
            self.lifetimeTicks = max(1, Int((duration * EffectManager.tickRate).rounded()))
        } else {
            self.lifetimeTicks = definition.defaultLifetimeTicks ?? 0
        }
    }

    public func setScale(_ scale: Float) {
        particle.transform.scale = scale
    }

    public func setAlpha(_ alpha: Float) {
        particle.transform.alpha = alpha
    }

    public func setResourcePath(_ path: String) {
        particle.load(path)
    }

    public func setRenderFlags(_ flags: UInt32) {
        if (flags & 0x200) != 0 {
            particle.renderMode = .screen
        } else if (flags & 0x8) != 0 {
            particle.renderMode = .ground
        } else {
            particle.renderMode = .billboard
        }
    }

    public func tick(context: EffectTickContext) {
        guard isAlive else {
            return
        }

        if lifetimeTicks > 0 && elapsedTicks >= lifetimeTicks {
            isFinished = true
            stop()
            return
        }

        if followCamera {
            updateCameraAngle(world: context.world)
        }

        updateWorldPositionAndHeadOffset(world: context.world)
        guard isAlive else {
            return
        }

        triggerTimedEvents(world: context.world)

        if definition.overlayColorStep > 0 {
            let nextColor = UInt64(overlayColor) + UInt64(definition.overlayColorStep)
            overlayColor = UInt32(min(UInt64(0xAA00_0000), nextColor))
        }

        switch particle.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects) {
        case .delayed, .pending, .playing:
            break
        case .restartedLoop, .restartedRepeat, .holdingFinalFrame:
            isFinished = true
        case .completed:
            isFinished = true
            stop()
            return
        case .failed:
            stop()
            return
        }

        elapsedTicks += 1
    }

    public func stop() {
        isAlive = false
        particle.stop()
    }

    public func makeSTRRenderPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext
    ) -> [STREffectRenderer.RenderPayload] {
        guard isAlive, isVisible,
              let payload = particle.makeRenderPayload(
                  worldPosition: worldPosition,
                  fog: fog,
                  modelMatrix: modelMatrix,
                  world: world
              ) else {
            return []
        }
        return [payload]
    }

    private func updateCameraAngle(world: any EffectWorldContext) {
        let yaw = world.cameraYawDegrees
        guard let previousYaw = lastCameraYaw else {
            lastCameraYaw = yaw
            return
        }
        guard yaw != previousYaw else {
            return
        }

        var angle = previousYaw - yaw + particle.transform.angle
        if angle < 0 {
            angle += 360
        } else if angle > 360 {
            angle -= 360
        }
        particle.transform.angle = angle
        lastCameraYaw = yaw
    }

    private func updateWorldPositionAndHeadOffset(world: any EffectWorldContext) {
        let trackedID = ownerObjectID ?? targetObjectID
        let targetState = trackedID.flatMap { world.targetState(for: $0) }

        if (definition.isHeadEffect || definition.isRetained),
           ownerObjectID != nil,
           targetState == nil {
            stop()
            return
        }

        guard let targetState else {
            return
        }

        worldPosition = targetState.worldPosition

        if definition.isHeadEffect || definition.isAttachedToHead {
            let baseHeight = definition.ignoresRidingHeight
                ? 18.0
                : (targetState.headHeight * EffectSpace.worldToEffectScale)
            let effectOffsetY = baseHeight + definition.headOffsetYDelta - 7.0
            let factor: Float = fadePulse ? fadePulseScale : 1.0
            worldPosition.y += EffectSpace.toWorldHeight(-effectOffsetY * factor)
            particle.transform.offset.x = baseOffset.x + definition.headOffsetX * factor
            particle.transform.offset.y = baseOffset.y
        }
    }

    private func triggerTimedEvents(world: any EffectWorldContext) {
        for sound in definition.sounds {
            sound.playIfMatching(tick: elapsedTicks, atWorldPosition: worldPosition, world: world)
        }

        if let periodic = definition.periodicSound {
            let delta = elapsedTicks - periodic.startTick
            if delta >= 0 && delta % periodic.intervalTicks == 0 {
                world.playSound(named: periodic.name, atWorldPosition: worldPosition, delay: 0)
            }
        }

        if definition.cameraShakeTicks.contains(elapsedTicks) {
            world.shakeCamera(amplitude: 0.4, duration: 0.3, frequency: 30)
        }
    }
}
