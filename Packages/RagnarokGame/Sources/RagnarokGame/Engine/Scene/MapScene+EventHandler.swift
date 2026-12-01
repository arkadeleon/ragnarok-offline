//
//  MapScene+EventHandler.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/5/30.
//

import Foundation
import QuartzCore
import RagnarokConstants
import RagnarokEffects
import RagnarokModels
import RagnarokRendering
import RagnarokScript
import RagnarokSprite
import simd

extension MapScene {

    // MARK: - Player

    public func onPlayerStatusChanged(property: StatusProperty, value: Int) {
        switch property {
        case .speed:
            world.player.speed = value
        case .hp:
            world.player.hp = value
        case .maxhp:
            world.player.maxHp = value
        case .sp:
            world.player.sp = value
        case .maxsp:
            world.player.maxSp = value
        default:
            break
        }
    }

    public func onPlayerHealthPointsRecovered(recovered: Int, current: Int) {
        world.player.hp = current

        let combatText = CombatText(
            creationTime: CACurrentMediaTime(),
            target: CombatText.Target(
                objectID: world.player.objectID,
                initialWorldPosition: world.player.worldPosition,
                isPlayer: true
            ),
            amount: recovered,
            kind: .hpRecovery,
            delay: 0
        )
        world.combatTexts.append(combatText)
    }

    public func onPlayerSpellPointsRecovered(recovered: Int, current: Int) {
        world.player.sp = current

        let combatText = CombatText(
            creationTime: CACurrentMediaTime(),
            target: CombatText.Target(
                objectID: world.player.objectID,
                initialWorldPosition: world.player.worldPosition,
                isPlayer: true
            ),
            amount: recovered,
            kind: .spRecovery,
            delay: 0
        )
        world.combatTexts.append(combatText)
    }

    public func onPlayerMoved(startTime: TimeInterval, startPosition: SIMD2<Int>, endPosition: SIMD2<Int>) {
        moveObject(
            objectID: world.player.objectID,
            startTime: startTime,
            startPosition: startPosition,
            endPosition: endPosition
        )

        applyThumbstickStopPosition(toMovementEndingAt: endPosition)
        scheduleArrivalAction()
    }

    public func onPlayerTooFarToAttack(targetID: GameObjectID) {
        attackMonster(targetID: targetID)
    }

    // MARK: - Map Object

    public func onMapObjectHealthUpdated(objectID: GameObjectID, hp: Int, maxHp: Int) {
        guard let object = world.objects[objectID] else {
            return
        }

        object.hp = hp
        object.maxHp = maxHp

        if object.type == .monster {
            object.showsHPSPBar = true
        }
    }

    public func onMapObjectSpawned(object: MapObject, position: SIMD2<Int>, direction: Direction, headDirection: HeadDirection) {
        let mapObject = MapSceneMapObject(
            object: object,
            hp: object.hp,
            maxHp: object.maxHp,
            gridPosition: position,
            worldPosition: world.mapGrid.worldPosition(for: position),
            direction: SpriteDirection(direction: direction),
            headDirection: SpriteHeadDirection(headDirection: headDirection)
        )
        registerObject(mapObject)

        addObject(
            objectID: object.objectID,
            at: position,
            direction: SpriteDirection(direction: direction),
            headDirection: SpriteHeadDirection(headDirection: headDirection)
        )

        switch object.deadSitState {
        case .standing:
            break
        case .dead:
            mapObject.death = MapObjectDeath(
                startTime: CACurrentMediaTime(),
                fadeDuration: object.type == .pc ? nil : 5
            )
            mapObject.perform(.die, completion: .indefinite)
        case .sitting:
            mapObject.perform(.sit, completion: .indefinite)
        }

        if object.job == 45 { // JT_WARPNPC
            let effect = MapSceneEffect(
                kind: .effect(.id(.ef_warpzone2)),
                creationTime: CACurrentMediaTime(),
                gridPosition: position,
                worldPosition: mapObject.worldPosition,
                targetObjectID: object.objectID,
                ownerObjectID: object.objectID
            )
            addEffect(effect)
        }
    }

    public func onMapObjectMoved(object: MapObject, startTime: TimeInterval, startPosition: SIMD2<Int>, endPosition: SIMD2<Int>) {
        let isNew = world.objects[object.objectID] == nil

        if isNew {
            let mapObject = MapSceneMapObject(
                object: object,
                hp: object.hp,
                maxHp: object.maxHp,
                gridPosition: endPosition,
                worldPosition: world.mapGrid.worldPosition(for: endPosition),
                direction: SpriteDirection(sourcePosition: startPosition, targetPosition: endPosition),
                headDirection: .lookForward
            )
            registerObject(mapObject)

            addObject(
                objectID: object.objectID,
                at: startPosition,
                direction: SpriteDirection(sourcePosition: startPosition, targetPosition: endPosition),
                headDirection: .lookForward
            )
        } else {
            world.objects[object.objectID]?.speed = object.speed
        }

        moveObject(
            objectID: object.objectID,
            startTime: startTime,
            startPosition: startPosition,
            endPosition: endPosition
        )
    }

    public func onMapObjectStopped(objectID: GameObjectID, position: SIMD2<Int>) {
        if world.objects[objectID] != nil {
            stopObject(objectID: objectID, at: position)
        }

        if objectID == world.player.objectID {
            performArrivalAction()
        }
    }

    public func onMapObjectVanished(objectID: GameObjectID, type: UnitClearType) {
        guard type == .dead, let object = world.objects[objectID] else {
            if type == .respawn || type == .teleport,
               let object = world.objects[objectID], object.effectState != .invisible {
                let effect = MapSceneEffect(
                    kind: .effect(.id(.ef_teleportation2)),
                    creationTime: CACurrentMediaTime(),
                    gridPosition: object.gridPosition,
                    worldPosition: object.worldPosition,
                    targetObjectID: nil,
                    ownerObjectID: nil
                )
                addEffect(effect)
            }

            removeObject(objectID: objectID)
            return
        }

        object.showsHPSPBar = false
        object.death = MapObjectDeath(
            startTime: CACurrentMediaTime(),
            fadeDuration: object.type == .pc ? nil : 5
        )
        object.movement = nil
        object.perform(.die, completion: .indefinite)
        cancelCast(for: object)

        if selectedTargetID == objectID {
            selectTarget(nil)
        }

        if objectID == world.player.objectID {
            state.isPlayerDead = true
        }
    }

    public func onMapObjectResurrected(objectID: GameObjectID) {
        if let object = world.objects[objectID] {
            object.death = nil
            object.perform(.idle, completion: .indefinite)
            if objectID == world.player.objectID {
                object.showsHPSPBar = true
            }
        }

        if objectID == world.player.objectID {
            state.isPlayerDead = false
        }
    }

    public func onMapObjectDirectionChanged(objectID: GameObjectID, direction: Direction, headDirection: HeadDirection) {
        guard let object = world.objects[objectID] else {
            return
        }

        let direction = SpriteDirection(direction: direction)
        let headDirection = SpriteHeadDirection(headDirection: headDirection)
        object.turn(direction: direction, headDirection: headDirection)
    }

    public func onMapObjectStateChanged(objectID: GameObjectID, bodyState: StatusChangeOption1, healthState: StatusChangeOption2, effectState: StatusChangeOption) {
        if let mapObject = world.objects[objectID] {
            mapObject.bodyState = bodyState
            mapObject.healthState = healthState
            mapObject.effectState = effectState
        }
    }

    public func onMapObjectSpriteChanged(objectID: GameObjectID, look: Look, value: Int, value2: Int) {
        guard let mapObject = world.objects[objectID] else {
            return
        }

        switch look {
        case .base:
            mapObject.job = value
        case .hair:
            mapObject.hairStyle = value
        case .weapon:
            mapObject.weaponType = ItemWeaponTypeTable.weaponType(for: value) ?? .w_fist
            mapObject.shield = value2
        case .head_bottom:
            mapObject.headBottom = value
        case .head_top:
            mapObject.headTop = value
        case .head_mid:
            mapObject.headMid = value
        case .hair_color:
            mapObject.hairColor = value
        case .clothes_color:
            mapObject.clothesColor = value
        case .shield:
            mapObject.shield = value
        case .robe:
            mapObject.garment = value
        default:
            return
        }

        notifyObjectSpriteChanged(mapObject)
    }

    public func onMapObjectActionPerformed(objectAction: MapObjectAction) {
        let currentTime = CACurrentMediaTime()

        let sourceID = objectAction.sourceObjectID
        let sourceObject = world.objects[sourceID]

        let presentationActionType: SpriteActionType = switch objectAction.type {
        case .sit_down:
            .sit
        case .stand_up:
            .idle
        case .pickup_item:
            .pickup
        case .normal, .endure, .critical, .multi_hit, .multi_hit_endure, .multi_hit_critical, .lucy_dodge:
            if let sourceObject {
                SpriteActionType.attackActionType(
                    forJobID: sourceObject.job,
                    gender: sourceObject.gender,
                    weaponType: sourceObject.weaponType
                )
            } else {
                .attack1
            }
        default:
            .attack1
        }

        let completion: SpriteAction.Completion = switch presentationActionType {
        case .pickup:
            .once(nextActionType: .idle)
        case .sit:
            .indefinite
        case .freeze, .freeze2, .die:
            .after(TimeInterval(objectAction.sourceSpeed) / 1000, nextActionType: presentationActionType)
        case .attack1, .attack2, .attack3, .skill:
            .after(TimeInterval(objectAction.sourceSpeed) / 1000, nextActionType: sourceObject.map { SpriteActionType.afterAttackActionType(forJobID: $0.job) } ?? .idle)
        case .idle, .walk, .readyToAttack, .hurt:
            .after(TimeInterval(objectAction.sourceSpeed) / 1000, nextActionType: .idle)
        }

        if let sourceObject {
            if presentationActionType.isAttack {
                sourceObject.attackDelay = TimeInterval(objectAction.sourceSpeed) / 1000
                if let targetObject = world.objects[objectAction.targetObjectID] {
                    sourceObject.setDirection(SpriteDirection(sourcePosition: sourceObject.gridPosition, targetPosition: targetObject.gridPosition))
                }
            }

            sourceObject.perform(presentationActionType, completion: completion)
        }

        let hits = MapObjectHit.hits(for: objectAction)

        addCombatTexts(for: hits, targetObjectID: objectAction.targetObjectID, hitSoundName: hitSoundName(for: objectAction), currentTime: currentTime)

        addHitEffect(for: objectAction)
        addArrowProjectileEffect(for: objectAction)
    }

    public func onMapObjectSkillCast(
        skillID: SkillID,
        sourceObjectID: GameObjectID,
        targetObjectID: GameObjectID? = nil,
        gridPosition: SIMD2<Int>? = nil,
        element: Element,
        castTime: TimeInterval
    ) {
        guard let sourceObject = world.objects[sourceObjectID] else {
            return
        }

        if let targetObjectID,
           targetObjectID != sourceObjectID,
           let targetObject = world.objects[targetObjectID] {
            sourceObject.setDirection(SpriteDirection(sourcePosition: sourceObject.gridPosition, targetPosition: targetObject.gridPosition))
        } else if let gridPosition,
                  gridPosition != .zero,
                  gridPosition != sourceObject.gridPosition {
            sourceObject.setDirection(SpriteDirection(sourcePosition: sourceObject.gridPosition, targetPosition: gridPosition))
        }

        let currentTime = CACurrentMediaTime()

        cancelCast(for: sourceObject)

        guard castTime > 0 || skillID == .mo_extremityfist else {
            return
        }

        let beginEffectID = skillEffectInfoTable?.entry(forSkillID: skillID.rawValue)?.beginEffectID.map(EffectID.init(rawValue:))
        let actionInfo = SkillActionInfo.castAction(
            for: skillID,
            element: element,
            sourceJobID: sourceObject.job,
            beginEffectID: beginEffectID
        )

        if let soundName = actionInfo.soundName {
            let source = GameAudio.Source(position: sourceObject.worldPosition, range: .infinity)
            audioPlayer.playSoundEffect(named: soundName, from: source)
        }

        if castTime > 0 {
            sourceObject.cast = MapObjectCast(
                startTime: currentTime,
                duration: castTime
            )

            if let actionType = actionInfo.resolvedSpriteActionType(forJobID: sourceObject.job) {
                sourceObject.perform(actionType, completion: .after(castTime, nextActionType: .idle))
            }
        }

        addSkillCastEffects(
            skillID: skillID,
            sourceObject: sourceObject,
            targetObject: targetObjectID.flatMap { world.objects[$0] },
            gridPosition: gridPosition,
            castTime: castTime,
            castEffectID: actionInfo.effectID,
            currentTime: currentTime
        )
    }

    public func onMapObjectSkillCastCancelled(sourceObjectID: GameObjectID) {
        if let sourceObject = world.objects[sourceObjectID] {
            cancelCast(for: sourceObject)
        }
    }

    public func onMapObjectSkillUsed(
        skillID: SkillID,
        level: Int,
        sourceObjectID: GameObjectID,
        targetObjectID: GameObjectID,
        isSuccess: Bool
    ) {
        let currentTime = CACurrentMediaTime()
        let sourceObject = world.objects[sourceObjectID]
        let targetObject = world.objects[targetObjectID]
        let useInfo = SkillUseEffectInfo.info(for: skillID, level: level, result: isSuccess)

        if let sourceObject {
            if let targetObject, sourceObjectID != targetObjectID {
                let direction = SpriteDirection(sourcePosition: sourceObject.gridPosition, targetPosition: targetObject.gridPosition)
                sourceObject.setDirection(direction)
            }

            let nextActionType = SpriteActionType.afterAttackActionType(forJobID: sourceObject.job)
            switch useInfo.casterMotion {
            case .attack:
                sourceObject.perform(.attack1, completion: .once(nextActionType: nextActionType))
            case .none:
                break
            case .defaultPerform:
                let beginEffectID = skillEffectInfoTable?.entry(forSkillID: skillID.rawValue)?.beginEffectID.map(EffectID.init(rawValue:))
                if let action = SkillActionInfo.performAction(for: skillID, beginEffectID: beginEffectID)
                    .resolvedSpriteActionType(forJobID: sourceObject.job) {
                    sourceObject.perform(action, completion: .once(nextActionType: nextActionType))
                }
            }
        }

        spawnSkillUseEffects(
            useInfo.preResultEffects,
            level: level,
            sourceObject: sourceObject,
            targetObject: targetObject,
            sourceObjectID: sourceObjectID,
            targetObjectID: targetObjectID,
            currentTime: currentTime
        )

        guard isSuccess else {
            return
        }

        addSkillUseEffects(
            skillID: skillID,
            level: level,
            sourceObject: sourceObject,
            targetObject: targetObject,
            sourceObjectID: sourceObjectID,
            targetObjectID: targetObjectID,
            useInfo: useInfo,
            currentTime: currentTime
        )
    }

    public func onMapObjectSkillPerformed(objectSkill: MapObjectSkill) {
        let currentTime = CACurrentMediaTime()

        let beginEffectID = objectSkill.skillID
            .flatMap { skillEffectInfoTable?.entry(forSkillID: $0.rawValue)?.beginEffectID }
            .map(EffectID.init(rawValue:))
        let performActionInfo = objectSkill.skillID.map {
            SkillActionInfo.performAction(for: $0, beginEffectID: beginEffectID)
        }

        if let sourceObject = world.objects[objectSkill.sourceObjectID] {
            let keepMotion = objectSkill.skillID.map {
                SkillDamageEffectInfo.keepsAttackMotion(for: $0, damageType: objectSkill.damageType)
            } ?? false

            if let targetObject = world.objects[objectSkill.targetObjectID], !keepMotion {
                let direction = SpriteDirection(sourcePosition: sourceObject.gridPosition, targetPosition: targetObject.gridPosition)
                sourceObject.setDirection(direction)
            }

            let duration = TimeInterval(objectSkill.attackDelay) / 1000
            sourceObject.attackDelay = duration
            if !keepMotion {
                let action: SpriteActionType? = if let performActionInfo {
                    performActionInfo.resolvedSpriteActionType(forJobID: sourceObject.job)
                } else {
                    SpriteActionType.availableActionTypes(forJobID: sourceObject.job).contains(.skill) ? .skill : .attack1
                }
                if let action {
                    let nextActionType = SpriteActionType.afterAttackActionType(forJobID: sourceObject.job)
                    sourceObject.perform(action, completion: .after(duration, nextActionType: nextActionType))
                }
            }
        }

        let hits = MapObjectHit.hits(for: objectSkill)

        addCombatTexts(for: hits, targetObjectID: objectSkill.targetObjectID, currentTime: currentTime)

        addSkillPerformedEffects(
            for: objectSkill,
            hits: hits,
            performCastEffectID: performActionInfo?.effectID ?? .ef_none,
            currentTime: currentTime
        )
    }

    // MARK: - Dropped Item

    public func onItemSpawned(item: DroppedItem, position: SIMD2<Int>) {
        let droppedItem = MapSceneDroppedItem(
            item: item,
            gridPosition: position,
            worldPosition: world.mapGrid.worldPosition(for: position)
        )
        addItem(droppedItem)
    }

    public func onItemVanished(objectID: GameObjectID) {
        removeItem(objectID: objectID)
    }

    // MARK: - Effect

    public func onEffectSpawned(effectID: EffectID, objectID: GameObjectID) {
        guard let object = world.objects[objectID] else {
            return
        }

        let effect = MapSceneEffect(
            kind: .effect(.id(effectID)),
            creationTime: CACurrentMediaTime(),
            gridPosition: object.gridPosition,
            worldPosition: object.worldPosition,
            targetObjectID: objectID,
            ownerObjectID: objectID
        )
        addEffect(effect)
    }

    public func onSpecialEffectSpawned(effect: NotifyEffect, objectID: GameObjectID) {
        guard let object = world.objects[objectID] else {
            return
        }

        let effectID: EffectID = switch effect {
        case .base_level_up:
            .ef_angel
        case .job_level_up:
            .ef_joblvup
        case .refine_failure:
            .ef_refinefail
        case .refine_success:
            .ef_refineok
        case .game_over:
            .ef_none
        case .pharmacy_success:
            .ef_pharmacy_ok
        case .pharmacy_failure:
            .ef_pharmacy_fail
        case .super_novice_base_level_up:
            .ef_angel2
        case .super_novice_job_level_up:
            .ef_joblvup50
        case .taekwon_base_level_up:
            .ef_angel3
        }

        let effect = MapSceneEffect(
            kind: .effect(.id(effectID)),
            creationTime: CACurrentMediaTime(),
            gridPosition: object.gridPosition,
            worldPosition: object.worldPosition,
            targetObjectID: objectID,
            ownerObjectID: objectID
        )
        addEffect(effect)
    }

    public func onVisualEffectSpawned(effectID: EffectID, objectID: GameObjectID, amount: Int) {
        guard let object = world.objects[objectID] else {
            return
        }

        let currentTime = CACurrentMediaTime()

        if amount > 0, let combatTextKind = CombatText.Kind(effectID: effectID) {
            let combatText = CombatText(
                creationTime: currentTime,
                target: CombatText.Target(
                    objectID: objectID,
                    initialWorldPosition: object.worldPosition,
                    isPlayer: object.type == .pc
                ),
                amount: amount,
                kind: combatTextKind,
                delay: 0
            )
            world.combatTexts.append(combatText)
        }

        let effect = MapSceneEffect(
            kind: .effect(.id(effectID)),
            creationTime: currentTime,
            gridPosition: object.gridPosition,
            worldPosition: object.worldPosition,
            targetObjectID: objectID,
            ownerObjectID: objectID
        )
        addEffect(effect)
    }

    // MARK: - Other

    public func onGroundSkillCast(
        skillID: SkillID,
        level: Int,
        sourceObjectID: GameObjectID,
        position: SIMD2<Int>
    ) {
        guard world.mapGrid.contains(position) else {
            return
        }

        let currentTime = CACurrentMediaTime()
        let worldPosition = world.mapGrid.worldPosition(for: position)
        let sourceObject = world.objects[sourceObjectID]
        let groundInfo = GroundSkillEffectInfo.info(for: skillID, level: level)

        if let sourceObject, groundInfo.casterMotion == .defaultPerform {
            if position != sourceObject.gridPosition {
                let direction = SpriteDirection(sourcePosition: sourceObject.gridPosition, targetPosition: position)
                sourceObject.setDirection(direction)
            }

            let beginEffectID = skillEffectInfoTable?.entry(forSkillID: skillID.rawValue)?.beginEffectID.map(EffectID.init(rawValue:))
            if let action = SkillActionInfo.performAction(for: skillID, beginEffectID: beginEffectID)
                .resolvedSpriteActionType(forJobID: sourceObject.job) {
                let nextActionType = SpriteActionType.afterAttackActionType(forJobID: sourceObject.job)
                sourceObject.perform(action, completion: .once(nextActionType: nextActionType))
            }
        }

        addGroundSkillEffects(
            skillID: skillID,
            level: level,
            sourceObject: sourceObject,
            sourceObjectID: sourceObjectID,
            position: position,
            worldPosition: worldPosition,
            groundInfo: groundInfo,
            currentTime: currentTime
        )
    }
}

// MARK: - Combat Text

extension MapScene {
    private func addCombatTexts(for hits: [MapObjectHit], targetObjectID: GameObjectID, hitSoundName: String? = nil, currentTime: TimeInterval) {
        guard !hits.isEmpty, let initialWorldPosition = world.objects[targetObjectID]?.worldPosition else {
            return
        }

        let target = CombatText.Target(
            objectID: targetObjectID,
            initialWorldPosition: initialWorldPosition,
            isPlayer: world.objects[targetObjectID]?.type == .pc
        )
        let hitSoundSource = GameAudio.Source(position: initialWorldPosition, range: .infinity)
        let showsCombo = isMonster(objectID: targetObjectID)

        for hit in hits {
            let combatText = CombatText(
                creationTime: currentTime,
                target: target,
                amount: hit.damage,
                delay: hit.delay
            )
            world.combatTexts.append(combatText)

            // Monsters taking more than one hit show a combo text.
            if showsCombo, let combo = hit.combo {
                let comboText = CombatText(
                    creationTime: currentTime,
                    target: target,
                    amount: combo.damage,
                    kind: combo.isFinal ? .finalCombo : .combo,
                    delay: hit.delay
                )
                world.combatTexts.append(comboText)
            }

            if let hitSoundName {
                audioPlayer.playSoundEffect(named: hitSoundName, from: hitSoundSource, afterDelay: hit.delay)
            }
        }
    }
}

// MARK: - Effect

extension MapScene {
    private func addHitEffect(for objectAction: MapObjectAction) {
        guard objectAction.damage > 0,
              isMonster(objectID: objectAction.targetObjectID),
              let targetObject = world.objects[objectAction.targetObjectID] else {
            return
        }

        let effect = MapSceneEffect(
            kind: .effect(.id(.ef_hit1)),
            creationTime: CACurrentMediaTime(),
            gridPosition: targetObject.gridPosition,
            worldPosition: targetObject.worldPosition,
            targetObjectID: targetObject.objectID,
            ownerObjectID: nil,
            delay: TimeInterval(objectAction.sourceSpeed) / 1000
        )
        addEffect(effect)
    }

    private func addArrowProjectileEffect(for objectAction: MapObjectAction) {
        let isAttackAction = switch objectAction.type {
        case .normal, .endure, .critical, .multi_hit, .multi_hit_endure, .multi_hit_critical, .lucy_dodge:
            true
        default:
            false
        }

        guard isAttackAction,
              let sourceObject = world.objects[objectAction.sourceObjectID],
              let targetObject = world.objects[objectAction.targetObjectID],
              SpriteJob(rawValue: sourceObject.job).isPlayer,
              sourceObject.weaponType == .w_bow else {
            return
        }

        let effect = MapSceneEffect(
            kind: .arrowProjectile(sourceJobID: sourceObject.job),
            creationTime: CACurrentMediaTime(),
            gridPosition: targetObject.gridPosition,
            worldPosition: targetObject.worldPosition,
            sourceWorldPosition: sourceObject.worldPosition,
            targetObjectID: targetObject.objectID,
            sourceObjectID: objectAction.sourceObjectID,
            ownerObjectID: nil,
            delay: TimeInterval(objectAction.sourceSpeed) / 1000
        )
        addEffect(effect)
    }

    private func addSkillCastEffects(
        skillID: SkillID,
        sourceObject: MapSceneMapObject,
        targetObject: MapSceneMapObject?,
        gridPosition: SIMD2<Int>?,
        castTime: TimeInterval,
        castEffectID: EffectID,
        currentTime: TimeInterval
    ) {
        // Hook path (SkillActionHook)
        let castHook = SkillActionHook.castHook(for: skillID, castTime: castTime)
        let targetCastHook = targetObject != nil
            ? SkillActionHook.targetCastHook(for: skillID, castTime: castTime)
            : SkillActionHook()
        let groundCastHook = (gridPosition.map { world.mapGrid.contains($0) } ?? false)
            ? SkillActionHook.groundCastHook(for: skillID, castTime: castTime)
            : SkillActionHook()

        if !castHook.isEmpty || !targetCastHook.isEmpty || !groundCastHook.isEmpty {
            if !castHook.isEmpty {
                spawnSkillActionHook(
                    castHook,
                    sourceObject: sourceObject,
                    targetObject: targetObject,
                    groundGridPosition: gridPosition,
                    groundWorldPosition: gridPosition.map { world.mapGrid.worldPosition(for: $0) },
                    attachmentKey: .cast,
                    currentTime: currentTime
                )
            }
            if !targetCastHook.isEmpty {
                spawnSkillActionHook(
                    targetCastHook,
                    sourceObject: sourceObject,
                    targetObject: targetObject,
                    currentTime: currentTime
                )
            }
            if !groundCastHook.isEmpty, let gridPosition {
                spawnSkillActionHook(
                    groundCastHook,
                    sourceObject: sourceObject,
                    targetObject: nil,
                    groundGridPosition: gridPosition,
                    groundWorldPosition: world.mapGrid.worldPosition(for: gridPosition),
                    currentTime: currentTime
                )
            }
            return
        }

        // Non-hook path (SkillActionInfo / Lua beginEffectID)
        if castEffectID != .ef_none {
            let castEffect = MapSceneEffect(
                kind: .effect(.id(castEffectID)),
                creationTime: currentTime,
                gridPosition: sourceObject.gridPosition,
                worldPosition: sourceObject.worldPosition,
                targetObjectID: sourceObject.objectID,
                ownerObjectID: sourceObject.objectID,
                attachmentKey: .cast,
                duration: castTime > 0 ? castTime : nil
            )
            addEffect(castEffect)
        }
    }

    private func addSkillUseEffects(
        skillID: SkillID,
        level: Int,
        sourceObject: MapSceneMapObject?,
        targetObject: MapSceneMapObject?,
        sourceObjectID: GameObjectID,
        targetObjectID: GameObjectID,
        useInfo: SkillUseEffectInfo,
        currentTime: TimeInterval
    ) {
        // Hook path (SkillActionHook)
        let effectHook = SkillActionHook.effectHook(for: skillID, level: level)
        if !effectHook.isEmpty {
            spawnSkillActionHook(
                effectHook,
                sourceObject: sourceObject,
                targetObject: targetObject,
                currentTime: currentTime
            )
            return
        }

        // Non-hook path (Lua SkillEffectInfoTable)
        if useInfo.usesLuaFallback {
            if let entry = skillEffectInfoTable?.entry(forSkillID: skillID.rawValue) {
                let anchorObject = entry.isOnTarget ? (targetObject ?? sourceObject) : (sourceObject ?? targetObject)
                if let anchorObject {
                    if let waveFileName = entry.waveFileName {
                        let source = GameAudio.Source(position: anchorObject.worldPosition, range: .infinity)
                        audioPlayer.playSoundEffect(named: waveFileName, from: source)
                    }
                    let effectTargetID: GameObjectID? = sourceObjectID != targetObjectID ? targetObjectID : nil
                    for rawEffectID in entry.effectIDs {
                        let effect = MapSceneEffect(
                            kind: .effect(.id(EffectID(rawValue: rawEffectID))),
                            creationTime: currentTime,
                            gridPosition: anchorObject.gridPosition,
                            worldPosition: anchorObject.worldPosition,
                            sourceWorldPosition: sourceObject?.worldPosition,
                            targetObjectID: effectTargetID,
                            sourceObjectID: sourceObjectID,
                            ownerObjectID: anchorObject.objectID,
                            level: level
                        )
                        addEffect(effect)
                    }
                }
                if let targetObject {
                    if let targetWaveFileName = entry.targetWaveFileName {
                        let source = GameAudio.Source(position: targetObject.worldPosition, range: .infinity)
                        audioPlayer.playSoundEffect(named: targetWaveFileName, from: source)
                    }
                    for rawEffectID in entry.targetEffectIDs {
                        let effect = MapSceneEffect(
                            kind: .effect(.id(EffectID(rawValue: rawEffectID))),
                            creationTime: currentTime,
                            gridPosition: targetObject.gridPosition,
                            worldPosition: targetObject.worldPosition,
                            sourceWorldPosition: sourceObject?.worldPosition,
                            targetObjectID: targetObjectID,
                            sourceObjectID: sourceObjectID,
                            ownerObjectID: targetObjectID,
                            level: level
                        )
                        addEffect(effect)
                    }
                }
            }
            return
        }

        // Non-hook path (classic SkillUseEffectInfo)
        if useInfo.shakesCamera {
            shakeCamera(amplitude: 1.0, duration: 0.35, frequency: 20.0)
        }

        if let recoveryNumber = useInfo.recoveryNumber, let targetObject {
            let combatText = CombatText(
                creationTime: currentTime,
                target: CombatText.Target(
                    objectID: targetObjectID,
                    initialWorldPosition: targetObject.worldPosition,
                    isPlayer: targetObject.type == .pc
                ),
                amount: level,
                kind: recoveryNumber == .hp ? .hpRecovery : .spRecovery,
                delay: 0
            )
            world.combatTexts.append(combatText)
        }

        for sound in useInfo.sounds {
            let soundSource: GameAudio.Source? = switch sound.anchor {
            case .target:
                targetObject.map { GameAudio.Source(position: $0.worldPosition, range: .infinity) }
            case .source:
                sourceObject.map { GameAudio.Source(position: $0.worldPosition, range: .infinity) }
            case .global:
                nil
            }
            audioPlayer.playSoundEffect(named: sound.name, from: soundSource)
        }

        spawnSkillUseEffects(
            useInfo.effects,
            level: level,
            sourceObject: sourceObject,
            targetObject: targetObject,
            sourceObjectID: sourceObjectID,
            targetObjectID: targetObjectID,
            currentTime: currentTime
        )
    }

    private func spawnSkillUseEffects(
        _ effectSpawns: [SkillUseEffectInfo.EffectSpawn],
        level: Int,
        sourceObject: MapSceneMapObject?,
        targetObject: MapSceneMapObject?,
        sourceObjectID: GameObjectID,
        targetObjectID: GameObjectID,
        currentTime: TimeInterval
    ) {
        for effectSpawn in effectSpawns {
            let effectLevel = effectSpawn.usesSkillLevel ? level : 0
            switch effectSpawn.anchor {
            case .target:
                guard let targetObject else {
                    continue
                }
                if effectSpawn.requiresPlayerTarget && !SpriteJob(rawValue: targetObject.job).isPlayer {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: targetObject.gridPosition,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: targetObjectID,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: targetObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay
                )
                addEffect(effect)
            case .source:
                guard let sourceObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: sourceObjectID,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay
                )
                addEffect(effect)
            case .sourceToTarget:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: targetObject.worldPosition,
                    targetObjectID: targetObjectID,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay
                )
                addEffect(effect)
            case .targetToSource:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: targetObject.gridPosition,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: targetObjectID,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: targetObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay
                )
                addEffect(effect)
            }
        }
    }

    private func addSkillPerformedEffects(
        for objectSkill: MapObjectSkill,
        hits: [MapObjectHit],
        performCastEffectID: EffectID,
        currentTime: TimeInterval
    ) {
        if let skillID = objectSkill.skillID {
            let sourceObject = world.objects[objectSkill.sourceObjectID]
            let targetObject = world.objects[objectSkill.targetObjectID]
            let attackDelay = TimeInterval(objectSkill.attackDelay) / 1000
            let isSplash = objectSkill.damageType == .splash || objectSkill.damageType == .splash_endure

            // Hook path (SkillActionHook)
            let effectHook = isSplash
                ? SkillActionHook()
                : SkillActionHook.effectHook(for: skillID, level: objectSkill.level, attackDelay: attackDelay)
            let hitHook = SkillActionHook.hitHook(for: skillID, attackDelay: attackDelay)
            let damageHooks: [(delay: TimeInterval, hook: SkillActionHook)] = if objectSkill.damage > 0 {
                hits.enumerated().compactMap { hitIndex, hit in
                    let hook = SkillActionHook.damageHook(for: skillID, hitIndex: hitIndex)
                    return hook.isEmpty ? nil : (hit.delay, hook)
                }
            } else {
                []
            }

            if !effectHook.isEmpty || !hitHook.isEmpty || !damageHooks.isEmpty {
                if !effectHook.isEmpty {
                    spawnSkillActionHook(
                        effectHook,
                        sourceObject: sourceObject,
                        targetObject: targetObject,
                        currentTime: currentTime
                    )
                }
                if !hitHook.isEmpty {
                    spawnSkillActionHook(
                        hitHook,
                        sourceObject: sourceObject,
                        targetObject: targetObject,
                        currentTime: currentTime
                    )
                }
                for (delay, damageHook) in damageHooks {
                    spawnSkillActionHook(
                        damageHook,
                        sourceObject: sourceObject,
                        targetObject: targetObject,
                        extraDelay: delay,
                        currentTime: currentTime
                    )
                }
                return
            }

            // Non-hook path (Lua SkillEffectInfoTable)
            if let entry = skillEffectInfoTable?.entry(forSkillID: skillID.rawValue) {
                addSkillEffectInfoEffects(entry, for: objectSkill, hits: hits, currentTime: currentTime)
                return
            }
        }

        // Non-hook path (classic SkillDamageEffectInfo)
        addSkillDamageEffects(
            for: objectSkill,
            performCastEffectID: performCastEffectID,
            currentTime: currentTime
        )
    }

    private func addGroundSkillEffects(
        skillID: SkillID,
        level: Int,
        sourceObject: MapSceneMapObject?,
        sourceObjectID: GameObjectID,
        position: SIMD2<Int>,
        worldPosition: SIMD3<Float>,
        groundInfo: GroundSkillEffectInfo,
        currentTime: TimeInterval
    ) {
        // Hook path (SkillActionHook)
        let groundEffectHook = SkillActionHook.groundEffectHook(for: skillID, level: level)
        if !groundEffectHook.isEmpty {
            spawnSkillActionHook(
                groundEffectHook,
                sourceObject: sourceObject,
                targetObject: nil,
                groundGridPosition: position,
                groundWorldPosition: worldPosition,
                currentTime: currentTime
            )
            return
        }

        // Non-hook path (Lua SkillEffectInfoTable)
        if let entry = skillEffectInfoTable?.entry(forSkillID: skillID.rawValue),
           !entry.groundEffectIDs.isEmpty {
            if let waveFileName = entry.waveFileName {
                let source = GameAudio.Source(position: worldPosition, range: .infinity)
                audioPlayer.playSoundEffect(named: waveFileName, from: source)
            }

            for rawEffectID in entry.groundEffectIDs {
                let effect = MapSceneEffect(
                    kind: .effect(.id(EffectID(rawValue: rawEffectID))),
                    creationTime: currentTime,
                    gridPosition: position,
                    worldPosition: worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: nil,
                    level: level
                )
                addEffect(effect)
            }
            return
        }

        // Non-hook path (classic GroundSkillEffectInfo)
        for soundName in groundInfo.soundNames {
            let source = GameAudio.Source(position: worldPosition, range: .infinity)
            audioPlayer.playSoundEffect(named: soundName, from: source)
        }

        for effectSpawn in groundInfo.effects {
            let effectDuration = effectSpawn.durationTicks.map { TimeInterval($0) / 60.0 }
            let effectLevel = effectSpawn.usesSkillLevel ? level : 0

            switch effectSpawn.anchor {
            case .ground:
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: position,
                    worldPosition: worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: nil,
                    level: effectLevel,
                    delay: effectSpawn.delay,
                    duration: effectDuration
                )
                addEffect(effect)
            case .groundOffset(let offset):
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: position,
                    worldPosition: worldPosition + offset,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: nil,
                    level: effectLevel,
                    delay: effectSpawn.delay,
                    duration: effectDuration
                )
                addEffect(effect)
            case .caster:
                guard let sourceObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: sourceObjectID,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay,
                    duration: effectDuration
                )
                addEffect(effect)
            case .casterWithGroundTarget:
                guard let sourceObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: worldPosition,
                    targetObjectID: sourceObjectID,
                    sourceObjectID: sourceObjectID,
                    ownerObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay,
                    duration: effectDuration
                )
                addEffect(effect)
            }
        }
    }

    private func addSkillEffectInfoEffects(
        _ entry: SkillEffectInfoTable.Entry,
        for objectSkill: MapObjectSkill,
        hits: [MapObjectHit],
        currentTime: TimeInterval
    ) {
        let sourceObject = world.objects[objectSkill.sourceObjectID]
        let targetObject = world.objects[objectSkill.targetObjectID]
        let isSplash = objectSkill.damageType == .splash || objectSkill.damageType == .splash_endure

        if !isSplash, let sourceObject {
            let anchorObject = entry.isOnTarget ? (targetObject ?? sourceObject) : sourceObject
            if let waveFileName = entry.waveFileName {
                let source = GameAudio.Source(position: anchorObject.worldPosition, range: .infinity)
                audioPlayer.playSoundEffect(named: waveFileName, from: source)
            }

            let targetID: GameObjectID? = objectSkill.sourceObjectID != objectSkill.targetObjectID
                ? objectSkill.targetObjectID
                : nil
            for rawEffectID in entry.effectIDs {
                let effect = MapSceneEffect(
                    kind: .effect(.id(EffectID(rawValue: rawEffectID))),
                    creationTime: currentTime,
                    gridPosition: anchorObject.gridPosition,
                    worldPosition: anchorObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: targetID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    ownerObjectID: anchorObject.objectID,
                    level: objectSkill.level
                )
                addEffect(effect)
            }
        }

        if let targetObject {
            let targetDelay = hits.first?.delay ?? 0
            if let targetWaveFileName = entry.targetWaveFileName {
                let source = GameAudio.Source(position: targetObject.worldPosition, range: .infinity)
                audioPlayer.playSoundEffect(named: targetWaveFileName, from: source, afterDelay: targetDelay)
            }

            for rawEffectID in entry.targetEffectIDs {
                let effect = MapSceneEffect(
                    kind: .effect(.id(EffectID(rawValue: rawEffectID))),
                    creationTime: currentTime,
                    gridPosition: targetObject.gridPosition,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: objectSkill.targetObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    ownerObjectID: nil,
                    level: objectSkill.level,
                    delay: targetDelay
                )
                addEffect(effect)
            }
        }
    }

    private func addSkillDamageEffects(
        for objectSkill: MapObjectSkill,
        performCastEffectID: EffectID,
        currentTime: TimeInterval
    ) {
        let sourceObject = world.objects[objectSkill.sourceObjectID]
        let targetObject = world.objects[objectSkill.targetObjectID]
        let isTargetPlayer = objectSkill.targetObjectID == world.player.objectID

        let damageInfo = SkillDamageEffectInfo.info(
            for: objectSkill,
            performCastEffectID: performCastEffectID,
            isTargetPlayer: isTargetPlayer
        )

        if damageInfo.shakesCamera {
            shakeCamera(amplitude: 1.0, duration: 0.35, frequency: 20.0)
        }

        for sound in damageInfo.sounds {
            let soundSource: GameAudio.Source? = switch sound.anchor {
            case .source:
                sourceObject.map { GameAudio.Source(position: $0.worldPosition, range: .infinity) }
            case .global:
                nil
            }
            audioPlayer.playSoundEffect(named: sound.name, from: soundSource)
        }

        if damageInfo.spawnsArrowShower, let sourceObject, let targetObject {
            let offsets: [SIMD2<Int>] = [
                [0, 0],
                [1, 0], [1, 1], [1, -1],
                [-1, 0], [-1, 1], [-1, -1],
                [0, 1], [0, -1],
            ]
            for offset in offsets {
                let gridPosition = targetObject.gridPosition &+ offset
                guard world.mapGrid.contains(gridPosition) else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .arrowProjectile(sourceJobID: sourceObject.job),
                    creationTime: currentTime,
                    gridPosition: gridPosition,
                    worldPosition: world.mapGrid.worldPosition(for: gridPosition),
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: offset == .zero ? objectSkill.targetObjectID : nil,
                    sourceObjectID: objectSkill.sourceObjectID,
                    ownerObjectID: nil
                )
                addEffect(effect)
            }
        }

        for effectSpawn in damageInfo.effects {
            switch effectSpawn.anchor {
            case .target:
                guard let targetObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: targetObject.gridPosition,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: objectSkill.targetObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    ownerObjectID: nil,
                    level: effectSpawn.count > 0 ? effectSpawn.count : objectSkill.level,
                    delay: effectSpawn.delay
                )
                addEffect(effect)
            case .source:
                guard let sourceObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: objectSkill.sourceObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    ownerObjectID: objectSkill.sourceObjectID,
                    level: effectSpawn.count > 0 ? effectSpawn.count : objectSkill.level,
                    delay: effectSpawn.delay
                )
                addEffect(effect)
            case .sourceToTarget:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: targetObject.worldPosition,
                    targetObjectID: objectSkill.targetObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    ownerObjectID: objectSkill.sourceObjectID,
                    level: effectSpawn.count > 0 ? effectSpawn.count : objectSkill.level,
                    delay: effectSpawn.delay
                )
                addEffect(effect)
            case .targetToSource:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let effect = MapSceneEffect(
                    kind: .effect(.id(effectSpawn.effectID)),
                    creationTime: currentTime,
                    gridPosition: targetObject.gridPosition,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: objectSkill.targetObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    ownerObjectID: nil,
                    level: effectSpawn.count > 0 ? effectSpawn.count : objectSkill.level,
                    delay: effectSpawn.delay
                )
                addEffect(effect)
            }
        }
    }

    private func spawnSkillActionHook(
        _ hook: SkillActionHook,
        sourceObject: MapSceneMapObject?,
        targetObject: MapSceneMapObject?,
        groundGridPosition: SIMD2<Int>? = nil,
        groundWorldPosition: SIMD3<Float>? = nil,
        attachmentKey: EffectAttachmentKey = .untagged,
        extraDelay: TimeInterval = 0,
        currentTime: TimeInterval
    ) {
        for sound in hook.sounds {
            let anchorPosition = targetObject?.worldPosition ?? groundWorldPosition ?? sourceObject?.worldPosition
            let soundSource = anchorPosition.map { GameAudio.Source(position: $0, range: .infinity) }
            audioPlayer.playSoundEffect(named: sound.name, from: soundSource, afterDelay: extraDelay + sound.delay)
        }

        for effectSpawn in hook.effects {
            var resolvedTarget = effectSpawn.target
            var strTransform: STREffectTransform?

            switch effectSpawn.angleMode {
            case .none:
                break
            case .fixed(let angle):
                var transform = strTransform ?? STREffectTransform()
                transform.angle = angle
                strTransform = transform
            case .screenAngle(let offset):
                if let fromPos = sourceObject?.worldPosition,
                   let toPos = targetObject?.worldPosition ?? groundWorldPosition {
                    let angle = screenAngleDegrees(from: fromPos, to: toPos) + offset
                    var transform = strTransform ?? STREffectTransform()
                    transform.angle = angle
                    strTransform = transform
                }
            case .dragonicPierce:
                if let fromPos = sourceObject?.worldPosition, let toPos = targetObject?.worldPosition {
                    let angle = screenAngleDegrees(from: fromPos, to: toPos)
                    let direction = Int(((angle + 45).truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)) / 90
                    let flip = !(direction == 1 || direction == 2)
                    let isHorizontal = (direction & 1) != 0
                    resolvedTarget = .named(isHorizontal ? "dragonic_pierce_horizon" : "dragonic_pierce_vertical")
                    var transform = strTransform ?? STREffectTransform()
                    let angleOffset: Float
                    if isHorizontal {
                        transform.flipX = flip
                        angleOffset = flip ? 0 : -180
                    } else {
                        transform.flipY = flip
                        angleOffset = flip ? -90 : -270
                    }
                    transform.angle = Float((Int(angle + angleOffset) % 360 + 360) % 360)
                    strTransform = transform
                }
            case .radiantSpearSide:
                if let fromPos = sourceObject?.worldPosition, let toPos = targetObject?.worldPosition {
                    let angle = screenAngleDegrees(from: fromPos, to: toPos)
                    let isRight = angle > 90 && angle < 270
                    if isRight, case .named(let name) = resolvedTarget {
                        resolvedTarget = .named(name.replacingOccurrences(of: "leftdown", with: "rightdown"))
                    }
                }
            }

            if let scale = effectSpawn.scale {
                var transform = strTransform ?? STREffectTransform()
                transform.scale = scale
                strTransform = transform
            }

            switch effectSpawn.flipXMode {
            case .none:
                break
            case .always:
                var transform = strTransform ?? STREffectTransform()
                transform.flipX = true
                strTransform = transform
            case .casterFacingLeft:
                if let sourceObject, sourceObject.action.direction.rawValue >= 4 {
                    var transform = strTransform ?? STREffectTransform()
                    transform.flipX = true
                    strTransform = transform
                }
            }

            let effectID: EffectID?
            switch resolvedTarget {
            case .id(let id):
                effectID = id
            case .named(let name):
                effectID = ez2strEffectTable?.effectID(named: name)
            }
            guard let effectID else {
                continue
            }

            let totalDelay = extraDelay + effectSpawn.delay
            let renderMode: STREffectRenderMode? = effectSpawn.forcesGroundRender ? .ground : nil

            switch effectSpawn.anchor {
            case .source:
                guard let sourceObject else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: sourceObject.objectID,
                    sourceObjectID: sourceObject.objectID,
                    ownerObjectID: sourceObject.objectID,
                    attachmentKey: attachmentKey,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            case .target:
                guard let targetObject else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: targetObject.gridPosition,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: targetObject.objectID,
                    sourceObjectID: sourceObject?.objectID,
                    ownerObjectID: targetObject.objectID,
                    attachmentKey: attachmentKey,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            case .sourceWorld:
                guard let sourceObject else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObject.objectID,
                    ownerObjectID: nil,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            case .targetWorld:
                guard let targetObject else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: targetObject.gridPosition,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObject?.objectID,
                    ownerObjectID: nil,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            case .ground:
                guard let groundGridPosition, let groundWorldPosition else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: groundGridPosition,
                    worldPosition: groundWorldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObject?.objectID,
                    ownerObjectID: nil,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            case .sourceToTarget:
                guard let sourceObject, let targetObject else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: targetObject.worldPosition,
                    targetObjectID: targetObject.objectID,
                    sourceObjectID: sourceObject.objectID,
                    ownerObjectID: sourceObject.objectID,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            case .sourceOffset(let offset):
                guard let sourceObject else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: sourceObject.gridPosition,
                    worldPosition: sourceObject.worldPosition + offset,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObject.objectID,
                    ownerObjectID: nil,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            case .targetOffset(let offset):
                guard let targetObject else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: targetObject.gridPosition,
                    worldPosition: targetObject.worldPosition + offset,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObject?.objectID,
                    ownerObjectID: nil,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            case .groundOffset(let offset):
                guard let groundGridPosition, let groundWorldPosition else { continue }
                addEffect(MapSceneEffect(
                    kind: .effect(.id(effectID)),
                    creationTime: currentTime,
                    gridPosition: groundGridPosition,
                    worldPosition: groundWorldPosition + offset,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: nil,
                    sourceObjectID: sourceObject?.objectID,
                    ownerObjectID: nil,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                ))
            }
        }
    }

    private func screenAngleDegrees(from source: SIMD3<Float>, to target: SIMD3<Float>) -> Float {
        let delta = target - source
        let cosAzimuth = cosf(camera.azimuth)
        let sinAzimuth = sinf(camera.azimuth)
        let screenX = delta.x * cosAzimuth - delta.z * sinAzimuth
        let screenY = -(delta.x * sinAzimuth + delta.z * cosAzimuth)
        var angle = atan2f(screenY, screenX) * 180.0 / .pi
        if angle < 0 {
            angle += 360.0
        }
        return angle
    }
}

// MARK: - Sound

extension MapScene {
    private func hitSoundName(for objectAction: MapObjectAction) -> String? {
        guard objectAction.damage > 0,
              let targetObject = world.objects[objectAction.targetObjectID] else {
            return nil
        }

        let sourceObject = world.objects[objectAction.sourceObjectID]
        let targetJob = SpriteJob(rawValue: targetObject.job)

        if targetJob.isPlayer {
            return JobHitSoundTable.hitSoundNames(forJob: targetObject.job).randomElement()
        } else if let sourceObject, SpriteJob(rawValue: sourceObject.job).isPlayer {
            let weaponHitSoundName = WeaponHitSoundTable.hitSoundNames(for: sourceObject.weaponType).randomElement()
            return weaponHitSoundName ?? JobHitSoundTable.hitSoundNames(forJob: targetObject.job).randomElement()
        } else {
            return JobHitSoundTable.hitSoundNames(forJob: targetObject.job).randomElement()
        }
    }
}
