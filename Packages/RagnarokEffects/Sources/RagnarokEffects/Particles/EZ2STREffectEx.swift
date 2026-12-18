//
//  EZ2STREffectEx.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/22.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import RagnarokResources
import simd

/// Data-driven STR effect (`ID >= 10000`).
final class EZ2STREffectEx: EffectInstance {
    let id: UUID
    let entry: EZ2STREffectTable.Entry
    let particle: STRParticle

    var effectID: EffectID {
        entry.effectID
    }

    let ownerObjectID: EffectTargetID?
    let targetObjectID: EffectTargetID?
    let attachmentKey: EffectAttachmentKey

    private(set) var worldPosition: SIMD3<Float>
    private(set) var elapsedTicks: Int = 0
    private(set) var isAlive: Bool = true
    private(set) var isFinished: Bool = false
    var forceRender: Bool = false

    var isFadingOut: Bool = false
    var lifetimeTicks: Int = 0

    private var delayTicks: Int
    private var eventTick: Int = 0
    private var soundTriggered: Bool = false
    private var quakeTriggered: Bool = false

    init(
        id: UUID = UUID(),
        request: EffectSpawnRequest,
        entry: EZ2STREffectTable.Entry
    ) {
        self.id = id
        self.entry = entry
        self.ownerObjectID = request.ownerObjectID
        self.targetObjectID = request.targetObjectID
        self.attachmentKey = request.attachmentKey
        self.worldPosition = request.worldPosition
        self.delayTicks = entry.startDelayTime / 16

        let particle = STRParticle()
        particle.load(entry.filePath)
        particle.isLooping = entry.isInfinite
        particle.delayMilliseconds = entry.startDelayTime

        let effectUnitToPixels: Float = EffectSpace.effectToWorldScale * 35.0
        var transform = STREffectTransform(
            offset: [entry.offsetX * effectUnitToPixels, -entry.offsetY * effectUnitToPixels]
        )
        if let strTransform = request.strTransform {
            transform.scale = strTransform.scale
            transform.alpha = strTransform.alpha
            transform.angle = strTransform.angle
            transform.pitch = strTransform.pitch
            transform.yaw = strTransform.yaw
            transform.flipX = strTransform.flipX
            transform.flipY = strTransform.flipY
            transform.lift = strTransform.lift
            if strTransform.offset != .zero {
                transform.offset = strTransform.offset
            }
        }
        particle.transform = transform

        if let strRenderMode = request.strRenderMode {
            particle.renderMode = strRenderMode
        } else if entry.isAboveUI {
            particle.renderMode = .screen
        } else if entry.isFloor {
            particle.renderMode = .ground
        } else {
            particle.renderMode = .billboard
        }
        self.particle = particle

        if let duration = request.duration, duration > 0 {
            self.lifetimeTicks = max(1, Int((duration * FrameTimer.defaultTickRate).rounded()))
        }
    }

    func tick(context: EffectTickContext) {
        guard isAlive else {
            return
        }

        if lifetimeTicks > 0 && elapsedTicks >= lifetimeTicks {
            isFinished = true
            stop()
            return
        }

        if isFadingOut {
            particle.transform.alpha -= 0.05
            if particle.transform.alpha <= 0 {
                stop()
                return
            }
        }

        updateWorldPosition(world: context.world)
        guard isAlive else {
            return
        }

        triggerTimedEvents(world: context.world)

        switch particle.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects) {
        case .delayed, .pending:
            break
        case .playing:
            if entry.isSoundLoop && particle.playbackState.frameCounter == 1 {
                soundTriggered = false
                eventTick = delayTicks
            }
        case .restartedLoop:
            isFinished = true
            if entry.isSoundLoop {
                soundTriggered = false
                eventTick = delayTicks
            }
        case .restartedRepeat, .holdingFinalFrame:
            isFinished = true
        case .completed:
            isFinished = true
            stop()
            return
        case .failed:
            stop()
            return
        }

        eventTick += 1
        elapsedTicks += 1
    }

    func stop() {
        isAlive = false
        particle.stop()
    }

    func collect(into collector: inout EffectRenderCollector, context: EffectRenderContext) {
        guard isAlive, context.usesEffects || forceRender else {
            return
        }
        if let ownerObjectID, !context.world.isEffectVisible(for: ownerObjectID, restricted: false) {
            return
        }
        guard let payload = particle.makeRenderPayload(worldPosition: worldPosition, context: context) else {
            return
        }
        collector.append(payload)
    }

    private func updateWorldPosition(world: any EffectWorldContext) {
        if let trackedID = ownerObjectID ?? targetObjectID,
           let targetState = world.targetState(for: trackedID) {
            worldPosition = targetState.worldPosition
        } else if particle.isLooping, let ownerObjectID, world.targetState(for: ownerObjectID) == nil {
            stop()
            return
        }

        if entry.isToGround {
            worldPosition.y = world.worldTerrainHeight(atWorldX: worldPosition.x, worldZ: worldPosition.z)
        }
    }

    private func triggerTimedEvents(world: any EffectWorldContext) {
        if !entry.soundPath.isEmpty && !soundTriggered && eventTick >= delayTicks + 1 {
            soundTriggered = true
            world.playSound(named: entry.soundPath, atWorldPosition: worldPosition, delay: 0)
        }

        if entry.quakeDelay >= 0 && !quakeTriggered && eventTick >= entry.quakeDelay {
            quakeTriggered = true
            world.shakeCamera(amplitude: 0.4, duration: 0.3, frequency: 30)
        }
    }
}
