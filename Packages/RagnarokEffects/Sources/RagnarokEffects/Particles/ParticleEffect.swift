//
//  ParticleEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import simd

/// Timed audio or camera shake event fired on a specific frame of a `ParticleEffect`.
struct ParticleEffectEvent: Sendable, Equatable {
    enum Kind: Sendable, Equatable {
        case sound
        case quake
    }

    var kind: Kind
    var frame: Int
    var argument: Float = 0
    var text: String = ""
}

/// Base class for particle-driven effects supporting quad particles, sprite particles, and STR particles.
class ParticleEffect: EffectPrimitiveRenderable, STREffectRenderable {
    let id: UUID
    let effectID: EffectID
    let ownerObjectID: EffectTargetID?
    let targetObjectID: EffectTargetID?
    let sourceObjectID: EffectTargetID?
    let attachmentKey: EffectAttachmentKey
    let spawnRequest: EffectSpawnRequest

    /// Effect-space position (`1 GAT cell = 5.0`, Y-down, Z-inverted).
    var position: SIMD3<Float>

    /// Effect-space source position synced from `sourceObjectID` or `spawnRequest.sourceWorldPosition`.
    var sourcePosition: SIMD3<Float>

    /// Effect-space target position synced from `targetObjectID` or `spawnRequest.targetWorldPosition`.
    var targetPosition: SIMD3<Float>

    /// Effect-space direction vector.
    var direction: SIMD3<Float>

    var frame: Int = 0
    var effectLifetime: Int = 60
    var effectArgument: Int = 1
    var effectLevel: Int = -1
    var range: Float = 130
    var outsideRange: Bool = false
    var retained: Bool = false
    var emissionStopped: Bool = false
    var forceRender: Bool = false
    var headAttached: Bool = false
    var areaSize: Float = 0
    var scaleParameter: Float = 0
    var baseAngle: Double = 0
    var rotationParameter: Float = 0
    var baseAlpha: Double = 0
    var fadeAlpha: Double = 0
    var heights: [Float] = Array(repeating: 0, count: 21)
    var events: [ParticleEffectEvent] = []

    private var hasOpened: Bool = false
    private var isStopped: Bool = false
    private var lastActorExists: Bool = true
    private weak var lastAssets: EffectAssetStore?

    required init(id: UUID = UUID(), request: EffectSpawnRequest) {
        self.id = id
        self.effectID = request.effectID
        self.ownerObjectID = request.ownerObjectID
        self.targetObjectID = request.targetObjectID
        self.sourceObjectID = request.sourceObjectID
        self.attachmentKey = request.attachmentKey
        self.spawnRequest = request
        self.position = request.effectPosition
        self.sourcePosition = request.sourceEffectPosition ?? request.effectPosition
        self.targetPosition = request.targetEffectPosition ?? request.effectPosition
        self.direction = request.direction.map(EffectSpace.toEffectVector) ?? .zero
        if request.level != 0 {
            self.effectLevel = request.level
        }
        if let duration = request.duration, duration > 0 {
            self.effectLifetime = max(1, Int((duration * FrameTimer.defaultTickRate).rounded()))
        }
    }

    var isFinished: Bool {
        frame >= effectLifetime
    }

    var actorExists: Bool {
        ownerObjectID == nil || lastActorExists
    }

    var isAlive: Bool {
        !isStopped && (!hasOpened || evaluateIsAlive())
    }

    func evaluateIsAlive() -> Bool {
        actorExists
    }

    func open(context: EffectTickContext) {
    }

    func close() {
    }

    func resetParticles() {
    }

    func onProcess(context: EffectTickContext) {
    }

    func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
    }

    func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        []
    }

    func tick(context: EffectTickContext) {
        guard !isStopped else {
            return
        }

        lastAssets = context.assets

        if !hasOpened {
            syncOwnerState(world: context.world)
            syncSourcePosition(world: context.world)
            syncTargetPosition(world: context.world)
            hasOpened = true
            open(context: context)
        } else {
            syncOwnerState(world: context.world)
        }

        checkRange(world: context.world)
        guard !outsideRange || forceRender else {
            return
        }

        dispatchEvents(forFrame: frame, world: context.world)
        onProcess(context: context)
        frame += 1
    }

    func stop() {
        guard !isStopped else {
            return
        }
        isStopped = true
        close()
    }

    func collectPrimitiveBatches(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext
    ) {
        guard isAlive, !outsideRange || forceRender else {
            return
        }
        collectParticles(
            into: &collector,
            fog: fog,
            modelMatrix: modelMatrix,
            world: world,
            assets: lastAssets
        )
    }

    func makeSTRRenderPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext
    ) -> [STREffectRenderer.RenderPayload] {
        guard isAlive, !outsideRange || forceRender else {
            return []
        }
        return collectSTRPayloads(
            fog: fog,
            modelMatrix: modelMatrix,
            world: world,
            assets: lastAssets
        )
    }

    func syncSourcePosition(world: any EffectWorldContext) {
        guard let sourceObjectID else {
            return
        }
        if let state = world.targetState(for: sourceObjectID) {
            sourcePosition = state.effectPosition
        }
    }

    func syncTargetPosition(world: any EffectWorldContext) {
        guard let targetObjectID else {
            return
        }
        if let state = world.targetState(for: targetObjectID) {
            targetPosition = state.effectPosition
        }
    }

    func directionalEndpoints() -> (origin: SIMD3<Float>, destination: SIMD3<Float>) {
        if targetPosition != position {
            return (position, targetPosition)
        }
        if sourcePosition != position {
            return (sourcePosition, position)
        }
        return (position, targetPosition)
    }

    private func syncOwnerState(world: any EffectWorldContext) {
        guard let ownerObjectID else {
            lastActorExists = true
            return
        }
        if let state = world.targetState(for: ownerObjectID) {
            lastActorExists = state.isValid
            position = state.effectPosition
        } else {
            lastActorExists = false
        }
    }

    func checkRange(world: any EffectWorldContext) {
        outsideRange = !world.isWithinRange(ofEffectPosition: position, maxDistance: range)
    }

    private func dispatchEvents(forFrame currentFrame: Int, world: any EffectWorldContext) {
        guard !events.isEmpty else {
            return
        }
        for event in events where event.frame == currentFrame {
            switch event.kind {
            case .sound:
                var soundEffectPosition = position
                soundEffectPosition.y += event.argument
                world.playSound(
                    named: event.text,
                    atWorldPosition: EffectSpace.toWorldPosition(soundEffectPosition),
                    delay: 0
                )
            case .quake:
                world.shakeCamera(amplitude: 0.4, duration: 0.3, frequency: 30)
            }
        }
    }
}
