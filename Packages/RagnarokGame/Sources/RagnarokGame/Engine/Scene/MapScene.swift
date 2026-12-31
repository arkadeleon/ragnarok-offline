//
//  MapScene.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/5/30.
//

import CoreGraphics
import Foundation
import QuartzCore
import RagnarokConstants
import RagnarokCore
import RagnarokEffects
import RagnarokNetwork
import RagnarokPackets
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import RagnarokScript
import RagnarokSprites
import simd

@MainActor
protocol MapSceneObserver: AnyObject {
    func mapSceneDidAddObject(_ object: MapSceneMapObject)
    func mapSceneDidUpdateObjectSprite(_ object: MapSceneMapObject)
    func mapSceneDidRemoveObject(objectID: GameObjectID)
    func mapSceneDidAddItem(_ item: MapSceneDroppedItem)
    func mapSceneDidRemoveItem(objectID: GameObjectID)
    func mapSceneDidSpawnEffect(_ request: EffectSpawnRequest)
    func mapSceneDidSpawnStatusSprite(
        _ kind: StatusSpriteEffectKind,
        worldPosition: SIMD3<Float>,
        ownerObjectID: GameObjectID?,
        attachmentKey: EffectAttachmentKey
    )
    func mapSceneDidSpawnEmotion(emotionID: Int, worldPosition: SIMD3<Float>, ownerObjectID: GameObjectID)
    func mapSceneDidSpawnArrowProjectile(
        from sourceWorldPosition: SIMD3<Float>,
        to targetWorldPosition: SIMD3<Float>,
        targetObjectID: GameObjectID?,
        sourceObjectID: GameObjectID?,
        sourceJobID: Int,
        delay: TimeInterval
    )
    func mapSceneDidSpawnMandraAttack(
        at targetWorldPosition: SIMD3<Float>,
        targetObjectID: GameObjectID?,
        sourceJobID: Int,
        delay: TimeInterval
    )
    func mapSceneDidRemoveEffects(ownedBy ownerObjectID: GameObjectID, key: EffectAttachmentKey?)
    func mapSceneDidClear()
}

@MainActor
public final class MapScene {
    let mapName: String
    let world: MapWorld

    let resourceManager: ResourceManager
    let spriteLoader: SpriteLoader
    let audioPlayer: GameAudioPlayer
    let playSession: PlaySession

    weak var observer: (any MapSceneObserver)?

    let state: MapSceneState

    var skillEffectInfoTable: SkillEffectInfoTable?
    var ez2strEffectTable: EZ2STREffectTable?
    var hatEffectTable: HatEffectTable?
    var emotionList: EmotionList?

    var camera = MapSceneCamera()
    var lastCameraWorldPosition: SIMD3<Float>?

    var tileSelector: TileSelector?
    var targetSelector: TargetSelector?

    var selectedTargetID: GameObjectID?

    var selectedTarget: MapSceneMapObject? {
        if let selectedTargetID, let selectedTarget = world.objects[selectedTargetID], !selectedTarget.isDead {
            selectedTarget
        } else {
            nil
        }
    }

    private var arrivalRemainingTicks: Int?
    private var pendingArrivalAction: (@MainActor () -> Void)?

    var thumbstickValue: CGPoint = .zero {
        didSet {
            updateThumbstickOctant()
        }
    }

    /// One of the 8 directions of the map grid that the thumbstick points to, or nil when the thumbstick is near the center.
    /// It changes only when the thumbstick turns 10 degrees past the boundary, so it does not flicker near the boundary.
    private(set) var thumbstickOctant: Int?

    private var thumbstickRequest: (target: SIMD2<Int>, octant: Int, cooldownTicks: Int)?

    /// The cell where the player stops after the thumbstick is let go. It is kept until the server agrees.
    /// Until then, a late reply to an earlier request must not walk past this cell.
    private var thumbstickStopPosition: SIMD2<Int>?

    init(
        mapName: String,
        mapGrid: MapGrid,
        account: AccountInfo,
        character: CharacterInfo,
        playerPosition: SIMD2<Int>,
        resourceManager: ResourceManager,
        audioPlayer: GameAudioPlayer,
        playSession: PlaySession
    ) {
        self.mapName = mapName
        self.world = MapWorld(
            mapGrid: mapGrid,
            account: account,
            character: character,
            playerPosition: playerPosition
        )

        self.resourceManager = resourceManager
        self.spriteLoader = SpriteLoader(resourceManager: resourceManager)
        self.audioPlayer = audioPlayer
        self.playSession = playSession

        self.state = MapSceneState(
            playerPosition: playerPosition,
            playerDirection: .south
        )
    }

    func load(world worldResource: WorldResource) async {
        async let fogParameterTableTask = resourceManager.fogParameterTable()
        async let skillEffectInfoTableTask = resourceManager.skillEffectInfoTable()
        async let ez2strEffectTableTask = resourceManager.ez2strEffectTable()
        async let hatEffectTableTask = resourceManager.hatEffectTable()
        async let emotionListTask = resourceManager.emotionList()

        let fogParameterTable = await fogParameterTableTask
        if let parameter = fogParameterTable.fogParameter(forMapName: mapName) {
            world.fog = Fog(near: parameter.near, far: parameter.far, color: parameter.color.rgb)
        }

        skillEffectInfoTable = await skillEffectInfoTableTask
        ez2strEffectTable = await ez2strEffectTableTask
        hatEffectTable = await hatEffectTableTask
        emotionList = await emotionListTask

        world.sounds = worldResource.rsw.sounds.map { sound in
            MapSceneSound(sound: sound, gnd: worldResource.gnd)
        }

        world.player.showsHPSPBar = true
        registerObject(world.player)
        applyStatusStates(
            for: world.player,
            previousBodyState: .none,
            previousHealthState: [],
            previousEffectState: [],
            notify: false
        )
        syncLevelAura(for: world.player)

        await audioPlayer.playBGM(forMapName: mapName)
    }

    func unload() {
        spriteLoader.cancelAll()

        audioPlayer.stopBGM()
        audioPlayer.stopSoundEffects()

        camera.reset()

        world.player.activeLevelAura = nil
        world.player.activeHatEffectIDs.removeAll()
        world.clear(includingSounds: true)

        tileSelector = nil
        selectTarget(nil)

        observer?.mapSceneDidClear()

        cancelArrivalAction()
    }

    func jump(toPosition position: SIMD2<Int>) {
        spriteLoader.cancelAll()

        camera.reset()

        world.clear(includingSounds: false)

        tileSelector = nil
        selectTarget(nil)

        observer?.mapSceneDidClear()

        world.player.movement = nil
        world.player.cast = nil
        world.player.activeLevelAura = nil
        world.player.gridPosition = position
        world.player.worldPosition = world.mapGrid.worldPosition(for: position)
        world.player.showsHPSPBar = true
        world.player.perform(.idle, completion: .indefinite)
        registerObject(world.player)
        applyStatusStates(
            for: world.player,
            previousBodyState: .none,
            previousHealthState: [],
            previousEffectState: [],
            notify: false
        )
        syncLevelAura(for: world.player)
        restoreHatEffects(for: world.player)

        cancelArrivalAction()
    }
}

// MARK: - Update

extension MapScene {
    func tick() {
        tickThumbstickMovement()

        world.tickObjects()
        for objectID in world.vanishedObjectIDs() {
            removeObject(objectID: objectID)
        }
        tickArrivalAction()
        tickSkillUnits()

        camera.tick(playerPosition: world.player.worldPosition)

        if tileSelector != nil {
            tileSelector?.tick()
            if tileSelector?.isExpired == true {
                tileSelector = nil
            }
        }
        targetSelector?.tick()
        world.tickCombatTexts(cameraAzimuth: camera.azimuth)

        audioPlayer.setListenerPosition(world.player.worldPosition)
        for object in world.objects.values {
            let previousAction = object.resolvedAction
            object.resolvedAction = object.resolveAction(cameraAzimuth: camera.azimuth)
            playActionSound(for: object, previousAction: previousAction)
        }
        tickSounds()

        let playerPosition = world.player.gridPosition
        if state.playerPosition != playerPosition {
            state.playerPosition = playerPosition
        }
        let playerDirection = world.player.movement?.direction ?? world.player.action.direction
        if state.playerDirection != playerDirection {
            state.playerDirection = playerDirection
        }
    }

    private func playActionSound(for object: MapSceneMapObject, previousAction: ResolvedSpriteAction?) {
        guard object.type != .pet,
              let composedSprite = object.composedSprite,
              let resolvedAction = object.resolvedAction else {
            return
        }

        if let previousAction,
           previousAction.actionType == resolvedAction.actionType,
           previousAction.frameIndex == resolvedAction.frameIndex {
            return
        }

        guard var soundName = composedSprite.mainFrameSound(
            forActionType: resolvedAction.actionType,
            direction: resolvedAction.direction,
            headDirection: resolvedAction.headDirection,
            frameIndex: resolvedAction.frameIndex
        ) else {
            return
        }

        if soundName == "atk" {
            guard let weaponSoundName = WeaponSoundTable.attackSoundNames(for: object.weaponType).first else {
                return
            }

            soundName = weaponSoundName
        }

        // An object can be heard however far away it is. Only the volume falls off.
        let source = GameAudio.Source(position: object.worldPosition, range: .infinity)
        audioPlayer.playSoundEffect(named: soundName, from: source)
    }

    private func tickSounds() {
        let listenerPosition = world.player.worldPosition

        for sound in world.sounds {
            sound.tick()

            guard sound.isReadyToPlay else {
                continue
            }

            let source = GameAudio.Source(position: sound.position, range: sound.range)
            guard source.isInRange(ofListenerAtPosition: listenerPosition) else {
                continue
            }

            audioPlayer.playSoundEffect(
                named: sound.name,
                from: source
            )

            sound.markPlayed()
        }
    }
}

// MARK: - Contents

extension MapScene {
    func resetCamera() {
        camera.animate(azimuth: 0, elevation: .pi / 4)
    }

    func registerObject(_ object: MapSceneMapObject) {
        world.objects[object.objectID] = object
        spriteLoader.loadSprite(forObject: object)

        observer?.mapSceneDidAddObject(object)
    }

    func notifyObjectSpriteChanged(_ object: MapSceneMapObject) {
        spriteLoader.loadSprite(forObject: object)

        observer?.mapSceneDidUpdateObjectSprite(object)
    }

    func addObject(objectID: GameObjectID, at gridPosition: SIMD2<Int>, direction: SpriteDirection, headDirection: SpriteHeadDirection) {
        guard let object = world.objects[objectID] else {
            return
        }
        object.gridPosition = gridPosition
        object.worldPosition = world.mapGrid.worldPosition(for: gridPosition)
        object.perform(.idle, completion: .indefinite)
        object.turn(direction: direction, headDirection: headDirection)
    }

    func removeObject(objectID: GameObjectID) {
        world.objects.removeValue(forKey: objectID)
        spriteLoader.cancelObjectLoad(forObjectID: objectID)

        observer?.mapSceneDidRemoveObject(objectID: objectID)

        if selectedTargetID == objectID {
            selectTarget(nil)
        }

        removeEffects(ownedBy: objectID)
    }

    func moveObject(objectID: GameObjectID, startTime: TimeInterval, startPosition: SIMD2<Int>, endPosition: SIMD2<Int>) {
        guard let object = world.objects[objectID] else {
            return
        }

        let currentTime = CACurrentMediaTime()
        let movement = object.replanMovement(
            startTime: startTime,
            startPosition: startPosition,
            endPosition: endPosition,
            speed: object.speed,
            pathFinder: world.pathFinder,
            atTime: currentTime
        )

        object.gridPosition = movement.currentLocation.position
        object.worldPosition = movement.isMoving
            ? world.mapGrid.worldPosition(at: movement.currentLocation.point)
            : world.mapGrid.worldPosition(for: object.gridPosition)
        object.perform(.walk, completion: .after(movement.remainingDuration, nextActionType: .idle))
        if let finalDirection = movement.finalDirection {
            object.setDirection(finalDirection)
        }
    }

    func stopObject(objectID: GameObjectID, at position: SIMD2<Int>) {
        if let object = world.objects[objectID] {
            object.stopMovement(on: position)
            object.worldPosition = world.mapGrid.worldPosition(for: position)
            object.perform(.idle, completion: .indefinite)
        }
    }

    func cancelCast(for object: MapSceneMapObject) {
        removeEffects(ownedBy: object.objectID, key: .cast)
        object.cast = nil
    }

    func addItem(_ item: MapSceneDroppedItem) {
        world.items[item.objectID] = item
        spriteLoader.loadSprite(forItem: item)

        observer?.mapSceneDidAddItem(item)
    }

    func removeItem(objectID: GameObjectID) {
        world.items.removeValue(forKey: objectID)
        spriteLoader.cancelItemLoad(forItemID: objectID)

        observer?.mapSceneDidRemoveItem(objectID: objectID)
    }

    func spawnEffect(_ request: EffectSpawnRequest) {
        observer?.mapSceneDidSpawnEffect(request)
    }

    func spawnStatusSprite(
        _ kind: StatusSpriteEffectKind,
        worldPosition: SIMD3<Float>,
        ownerObjectID: GameObjectID? = nil,
        attachmentKey: EffectAttachmentKey = .untagged
    ) {
        observer?.mapSceneDidSpawnStatusSprite(
            kind,
            worldPosition: worldPosition,
            ownerObjectID: ownerObjectID,
            attachmentKey: attachmentKey
        )
    }

    func spawnEmotion(emotionID: Int, worldPosition: SIMD3<Float>, ownerObjectID: GameObjectID) {
        observer?.mapSceneDidSpawnEmotion(emotionID: emotionID, worldPosition: worldPosition, ownerObjectID: ownerObjectID)
    }

    func spawnArrowProjectile(
        from sourceWorldPosition: SIMD3<Float>,
        to targetWorldPosition: SIMD3<Float>,
        targetObjectID: GameObjectID? = nil,
        sourceObjectID: GameObjectID? = nil,
        sourceJobID: Int = 0,
        delay: TimeInterval = 0
    ) {
        observer?.mapSceneDidSpawnArrowProjectile(
            from: sourceWorldPosition,
            to: targetWorldPosition,
            targetObjectID: targetObjectID,
            sourceObjectID: sourceObjectID,
            sourceJobID: sourceJobID,
            delay: delay
        )
    }

    func spawnMandraAttack(
        at targetWorldPosition: SIMD3<Float>,
        targetObjectID: GameObjectID? = nil,
        sourceJobID: Int = 0,
        delay: TimeInterval = 0
    ) {
        observer?.mapSceneDidSpawnMandraAttack(
            at: targetWorldPosition,
            targetObjectID: targetObjectID,
            sourceJobID: sourceJobID,
            delay: delay
        )
    }

    func removeEffects(ownedBy ownerObjectID: GameObjectID, key: EffectAttachmentKey? = nil) {
        observer?.mapSceneDidRemoveEffects(ownedBy: ownerObjectID, key: key)
    }
}

// MARK: - Interaction

extension MapScene {
    func handleInteraction(_ result: HitTestResult) {
        switch result {
        case .ground(let position):
            if world.player.action.actionType == .sit {
                world.player.look(at: position)
                playSession.changeDirection(
                    direction: Direction(spriteDirection: world.player.action.direction),
                    headDirection: HeadDirection(spriteHeadDirection: world.player.action.headDirection)
                )
            } else {
                if world.mapGrid.contains(position) {
                    tileSelector = TileSelector(position: position)
                } else {
                    tileSelector = nil
                }
                cancelArrivalAction()
                requestMove(to: position)
            }
        case .mapObject(let objectID):
            guard objectID != world.player.objectID, let target = world.objects[objectID], !target.isDead else {
                return
            }

            switch target.type {
            case .pc:
                selectTarget(target)
                targetSelector = TargetSelector(objectID: target.objectID)
            case .monster, .npc:
                if playSession.interactionMode != .select || selectedTargetID == objectID {
                    selectTarget(target)
                    performActionOnSelectedTarget()
                } else {
                    selectTarget(target)
                    targetSelector = TargetSelector(objectID: target.objectID)
                }
            default:
                break
            }
        case .mapItem(let objectID):
            if let item = world.items[objectID] {
                pickUpItem(item)
            }
        }
    }

    /// Selects the next monster or NPC, nearest first, and wraps around after the farthest one.
    /// Warps (job 45) and hidden NPCs (jobs 111 and 139) are skipped, since nothing is drawn for them.
    func selectNextTarget(where isInViewport: (MapSceneMapObject) -> Bool) {
        let candidates = world.objects.values
            .filter { object in
                guard !object.isDead,
                      !object.effectState.contains(.hide),
                      !object.effectState.contains(.cloak),
                      !object.effectState.contains(.invisible) else {
                    return false
                }

                guard isInViewport(object) else {
                    return false
                }

                switch object.type {
                case .monster:
                    return true
                case .npc:
                    return ![45, 111, 139].contains(object.job)
                default:
                    return false
                }
            }
            .sorted {
                let distance0 = distanceSquared($0.gridPosition, to: world.player.gridPosition)
                let distance1 = distanceSquared($1.gridPosition, to: world.player.gridPosition)
                return distance0 != distance1 ? distance0 < distance1 : $0.objectID < $1.objectID
            }
        guard !candidates.isEmpty else {
            return
        }

        let currentIndex = candidates.firstIndex { $0.objectID == selectedTargetID }
        let nextIndex = currentIndex.map { ($0 + 1) % candidates.count } ?? 0
        let target = candidates[nextIndex]

        selectTarget(target)
        targetSelector = TargetSelector(objectID: target.objectID)
    }

    /// Attacks or talks to the selected target. Without one, it selects the nearest monster and attacks it.
    func performTargetAction() {
        if selectedTarget != nil {
            performActionOnSelectedTarget()
        } else if let target = nearestObject(ofType: .monster, fromPosition: world.player.gridPosition) {
            selectTarget(target)
            performActionOnSelectedTarget()
        }
    }

    func selectTarget(_ target: MapSceneMapObject?) {
        targetSelector = nil
        selectedTargetID = target?.objectID

        if state.selectedTargetType != target?.type {
            state.selectedTargetType = target?.type
        }
    }

    private func performActionOnSelectedTarget() {
        guard let selectedTarget else {
            return
        }

        targetSelector = nil

        switch selectedTarget.type {
        case .monster:
            attackMonster(targetID: selectedTarget.objectID)
        case .npc:
            playSession.talkToNPC(npcID: selectedTarget.objectID)
        default:
            break
        }
    }
}

// MARK: - Player Movement

extension MapScene {
    private enum MapMovementDecision {
        case alreadyInRange
        case moveTo(SIMD2<Int>)
        case noPath
    }

    func scheduleArrivalAction() {
        guard pendingArrivalAction != nil else {
            return
        }

        let remainingDuration = world.player.movement?.remainingDuration ?? 0
        arrivalRemainingTicks = max(1, Int(((remainingDuration + 0.05) * FrameTimer.defaultTickRate).rounded()))
    }

    func performArrivalAction() {
        guard let action = pendingArrivalAction.take() else {
            return
        }

        arrivalRemainingTicks = nil
        action()
    }

    private func tickArrivalAction() {
        guard let remainingTicks = arrivalRemainingTicks else {
            return
        }

        if remainingTicks <= 1 {
            arrivalRemainingTicks = nil
            if let action = pendingArrivalAction.take() {
                action()
            }
        } else {
            arrivalRemainingTicks = remainingTicks - 1
        }
    }

    private func cancelArrivalAction() {
        arrivalRemainingTicks = nil
        pendingArrivalAction = nil
    }

    private func requestMove(to position: SIMD2<Int>) {
        thumbstickStopPosition = nil
        playSession.requestMove(to: position)
    }

    private func movePlayerToward(targetPosition: SIMD2<Int>, within range: Int, onArrival: @escaping @MainActor () -> Void) {
        let startPosition = world.player.gridPosition
        switch decideMovement(from: startPosition, toward: targetPosition, within: range) {
        case .alreadyInRange:
            onArrival()
        case .moveTo(let destination):
            arrivalRemainingTicks = nil
            pendingArrivalAction = onArrival
            requestMove(to: destination)
        case .noPath:
            break
        }
    }

    private func decideMovement(from playerPosition: SIMD2<Int>, toward targetPosition: SIMD2<Int>, within range: Int) -> MapMovementDecision {
        let path = world.pathFinder.findPath(from: playerPosition, to: targetPosition, within: range)
        if path.isEmpty {
            return .noPath
        } else if path == [playerPosition] {
            return .alreadyInRange
        } else {
            return .moveTo(path.last ?? targetPosition)
        }
    }

    func applyThumbstickStopPosition(toMovementEndingAt endPosition: SIMD2<Int>) {
        guard let thumbstickStopPosition else {
            return
        }

        if endPosition == thumbstickStopPosition {
            self.thumbstickStopPosition = nil
        } else {
            world.player.truncateMovement(to: thumbstickStopPosition)
        }
    }

    /// Walks in the thumbstick direction, like holding the mouse button in the official client.
    /// It keeps asking for a cell a few steps ahead. When the thumbstick is let go, it stops at the next cell.
    private func tickThumbstickMovement() {
        updateThumbstickOctant()

        guard let octant = thumbstickOctant else {
            if thumbstickRequest != nil {
                thumbstickRequest = nil

                // Stop one cell after the next cell, so the server tells other players.
                // Stop now, because the server stops a little late.
                let upcomingPositions = world.player.movement?.upcomingPositions ?? []
                if let stopPosition = upcomingPositions.dropFirst().first ?? upcomingPositions.first {
                    world.player.truncateMovement(to: stopPosition)
                    playSession.requestMove(to: stopPosition)
                    thumbstickStopPosition = stopPosition
                }
            }
            return
        }

        guard world.player.action.actionType != .sit else {
            return
        }

        if let thumbstickRequest {
            if thumbstickRequest.cooldownTicks > 0 {
                self.thumbstickRequest?.cooldownTicks -= 1
                return
            }

            // Ask again when the direction changes, or when the path is almost done.
            let isTurning = octant != thumbstickRequest.octant
            let remainingDuration = world.player.movement?.remainingDuration ?? 0
            let isRunningOut = remainingDuration < TimeInterval(world.player.speed * 3) / 1000
            guard isTurning || isRunningOut else {
                return
            }
        } else {
            cancelArrivalAction()
            tileSelector = nil
        }

        // The server only changes its path when it gets to the next cell, so start looking from that cell.
        let origin = world.player.nextPosition ?? world.player.gridPosition
        let target = thumbstickTarget(from: origin, toward: octant)
        if let target, target != thumbstickRequest?.target {
            requestMove(to: target)
        }
        let cooldownTicks = Int((0.2 * FrameTimer.defaultTickRate).rounded())
        thumbstickRequest = (target ?? origin, octant, cooldownTicks)
    }

    private func updateThumbstickOctant() {
        let thumbstickInput = SIMD2<Float>(Float(thumbstickValue.x), Float(-thumbstickValue.y))
        guard simd_length(thumbstickInput) > 15 else {
            thumbstickOctant = nil
            return
        }

        let azimuth = -camera.azimuth
        let worldInput = SIMD2<Float>(
            thumbstickInput.x * cos(azimuth) - thumbstickInput.y * sin(azimuth),
            thumbstickInput.x * sin(azimuth) + thumbstickInput.y * cos(azimuth)
        )
        let angle = atan2(worldInput.y, worldInput.x)

        if let thumbstickOctant {
            let angleFromOctant = remainder(angle - Float(thumbstickOctant) * .pi / 4, .pi * 2)
            guard abs(angleFromOctant) >= .pi / 8 + .pi / 18 else {
                return
            }
        }

        thumbstickOctant = (Int((angle / (.pi / 4)).rounded()) + 8) % 8
    }

    /// Finds the farthest cell, up to 6 cells away in one of the 8 directions,
    /// that the player can walk to in a straight line and that the server accepts.
    /// If the way is blocked, it tries the two directions next to it, so the player slides along walls.
    private func thumbstickTarget(from origin: SIMD2<Int>, toward octant: Int) -> SIMD2<Int>? {
        for octantOffset in [0, 1, -1] {
            let angle = Float(octant + octantOffset) * .pi / 4
            let step = SIMD2<Int>(Int(cos(angle).rounded()), Int(sin(angle).rounded()))
            for distance in stride(from: 6, through: 1, by: -1) {
                let target = origin &+ step &* distance
                if world.pathFinder.canMoveStraight(from: origin, to: target) && world.pathFinder.canRequestMove(from: origin, to: target) {
                    return target
                }
            }
        }
        return nil
    }
}

// MARK: - Player Actions

extension MapScene {
    func attackMonster(targetID: GameObjectID) {
        guard let target = world.objects[targetID], !target.isDead else {
            return
        }

        let startPosition = world.player.gridPosition
        let attackRange = playSession.playerStatus.attackRange

        switch decideMovement(from: startPosition, toward: target.gridPosition, within: attackRange) {
        case .alreadyInRange:
            playSession.requestAction(._repeat, onTarget: targetID)
        case .moveTo(let destination):
            arrivalRemainingTicks = nil
            pendingArrivalAction = { [weak self] in
                self?.attackMonster(targetID: targetID)
            }
            requestMove(to: destination)
        case .noPath:
            break
        }
    }

    /// Uses a skill on the selected target. When the skill can't go to it,
    /// support and ground skills fall back to the player, and attack skills to the nearest monster.
    func useSkill(_ skill: SkillInfo, level: Int) {
        guard skill.level > 0, level > 0 else {
            return
        }

        let selectedTarget = selectedTarget

        if skill.isSelfOnlySkill {
            playSession.useSkill(skillID: skill.skillID, level: level, onTarget: world.player.objectID)
        } else if skill.isGroundTargetedSkill {
            if let selectedTarget {
                useSkill(skill, level: level, on: selectedTarget)
            } else {
                let targetPosition = groundSkillFallbackPosition(for: skill)
                playSession.useSkill(skillID: skill.skillID, level: level, toGround: targetPosition)
            }
        } else if skill.isSupportSkill {
            if let selectedTarget, selectedTarget.type == .pc || selectedTarget.type == .monster {
                useSkill(skill, level: level, on: selectedTarget)
            } else {
                playSession.useSkill(skillID: skill.skillID, level: level, onTarget: world.player.objectID)
            }
        } else if let selectedTarget, selectedTarget.type == .monster {
            useSkill(skill, level: level, on: selectedTarget)
        } else if let target = nearestObject(ofType: .monster, fromPosition: world.player.gridPosition) {
            selectTarget(target)
            useSkill(skill, level: level, on: target)
        }
    }

    private func useSkill(_ skill: SkillInfo, level: Int, on target: MapSceneMapObject) {
        if targetSelector?.objectID == target.objectID {
            targetSelector = nil
        }

        let targetPosition = target.gridPosition
        let skillRange = max(skill.attackRange, 1)

        movePlayerToward(targetPosition: targetPosition, within: skillRange) {
            if skill.isGroundTargetedSkill {
                self.playSession.useSkill(
                    skillID: skill.skillID,
                    level: level,
                    toGround: targetPosition
                )
            } else {
                self.playSession.useSkill(
                    skillID: skill.skillID,
                    level: level,
                    onTarget: target.objectID
                )
            }
        }
    }

    func pickUpNearestItem() {
        if let target = nearestItem(fromPosition: world.player.gridPosition) {
            pickUpItem(target)
        }
    }

    private func pickUpItem(_ target: MapSceneDroppedItem) {
        movePlayerToward(targetPosition: target.gridPosition, within: 1) {
            self.playSession.pickUpItem(objectID: target.objectID)
        }
    }

    func toggleSit() {
        cancelArrivalAction()
        playSession.requestAction(world.player.action.actionType == .sit ? .stand_up : .sit_down)
    }

    private func groundSkillFallbackPosition(for skill: SkillInfo) -> SIMD2<Int> {
        let origin = world.player.gridPosition
        let facing = world.player.movement?.direction ?? world.player.action.direction
        let distance = skill.attackRange == 1 ? 1 : 2

        let directionOffsets = [0, 1, -1, 2, -2, 3, -3, 4]
        for offset in directionOffsets {
            let rawDirection = ((facing.rawValue + offset) % 8 + 8) % 8
            guard let direction = SpriteDirection(rawValue: rawDirection) else {
                continue
            }
            let candidate = origin &+ gridOffset(for: direction) &* distance
            guard let cell = world.mapGrid.cellAt(candidate), cell.isWalkable else {
                continue
            }
            return candidate
        }

        return origin
    }

    private func gridOffset(for direction: SpriteDirection) -> SIMD2<Int> {
        switch direction {
        case .south:
            [0, -1]
        case .southwest:
            [-1, -1]
        case .west:
            [-1, 0]
        case .northwest:
            [-1, 1]
        case .north:
            [0, 1]
        case .northeast:
            [1, 1]
        case .east:
            [1, 0]
        case .southeast:
            [1, -1]
        }
    }
}

// MARK: - Queries

extension MapScene {
    private func nearestObject(ofType type: MapObjectType, fromPosition position: SIMD2<Int>) -> MapSceneMapObject? {
        world.objects.values
            .filter {
                $0.type == type && !$0.isDead
            }
            .min {
                distanceSquared($0.gridPosition, to: position) < distanceSquared($1.gridPosition, to: position)
            }
    }

    private func nearestItem(fromPosition position: SIMD2<Int>) -> MapSceneDroppedItem? {
        world.items.values.min {
            distanceSquared($0.gridPosition, to: position) < distanceSquared($1.gridPosition, to: position)
        }
    }

    private func distanceSquared(_ a: SIMD2<Int>, to b: SIMD2<Int>) -> Int {
        let d = a &- b
        return d.x * d.x + d.y * d.y
    }

    func isMonster(objectID: GameObjectID) -> Bool {
        switch world.objects[objectID]?.type {
        case .monster, .abr, .bionic:
            true
        default:
            false
        }
    }
}

// MARK: - EffectWorldContext

extension MapScene: EffectWorldContext {
    public var cameraWorldPosition: SIMD3<Float> {
        lastCameraWorldPosition ?? world.player.worldPosition
    }

    public var cameraYawDegrees: Float {
        degrees(camera.azimuth)
    }

    public var cameraPitchDegrees: Float {
        degrees(camera.elevation)
    }

    public func terrainHeight(atEffectX x: Float, effectZ z: Float) -> Float {
        let worldX = x * EffectSpace.effectToWorldScale
        let worldZ = -z * EffectSpace.effectToWorldScale
        let worldY = world.mapGrid.height(atWorldX: worldX, worldZ: worldZ)
        return EffectSpace.toEffectHeight(worldY)
    }

    public func targetState(for targetID: EffectTargetID) -> EffectTargetState? {
        if let object = world.objects[targetID] {
            let facingAngle = Float(((8 - object.action.direction.rawValue) % 8) * 45)
            return EffectTargetState(
                objectID: object.objectID,
                worldPosition: object.worldPosition,
                headHeight: 2.0,
                facingAngle: facingAngle,
                directionIndex: object.action.direction.rawValue,
                isValid: !object.isDead,
                isDoram: SpriteJob(rawValue: object.job).isDoram
            )
        }
        if let unit = world.skillUnits[targetID] {
            return EffectTargetState(
                objectID: unit.objectID,
                worldPosition: unit.worldPosition,
                headHeight: 0,
                facingAngle: 0,
                directionIndex: 0,
                isValid: true
            )
        }
        return nil
    }

    public func isWithinRange(ofEffectPosition position: SIMD3<Float>, maxDistance: Float) -> Bool {
        let playerEffectPosition = EffectSpace.toEffectPosition(world.player.worldPosition)
        let delta = position - playerEffectPosition
        return simd_length_squared(delta) <= maxDistance * maxDistance
    }

    public func playSound(named name: String, atWorldPosition position: SIMD3<Float>?, delay: TimeInterval) {
        let source = position.map { GameAudio.Source(position: $0, range: .infinity) }
        audioPlayer.playSoundEffect(named: name, from: source, afterDelay: delay)
    }

    public func shakeCamera(amplitude: Float, duration: TimeInterval, frequency: Float) {
        camera.shake(amplitude: amplitude, duration: duration, frequency: frequency)
    }

    public func applyTargetModifier(_ modifier: EffectTargetModifier, to targetID: EffectTargetID) {
        world.objects[targetID]?.effectModifiers.apply(modifier)
    }

    public func spawnChildEffect(_ request: EffectSpawnRequest) {
        spawnEffect(request)
    }
}
