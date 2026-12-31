//
//  MapScene+EventHandler.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/5/30.
//

import Foundation
import RagnarokConstants
import RagnarokEffects
import RagnarokNetwork
import RagnarokRendering
import RagnarokScript
import RagnarokSprites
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
        case .baselevel:
            world.player.baseLevel = value
            syncLevelAura(for: world.player)
        case .joblevel:
            world.player.jobLevel = value
        default:
            break
        }
    }

    public func onPlayerHealthPointsRecovered(recovered: Int, current: Int) {
        world.player.hp = current

        let combatText = CombatText(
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
                fadeDuration: object.type == .pc ? nil : 5
            )
            mapObject.perform(.die, completion: .indefinite)
        case .sitting:
            mapObject.perform(.sit, completion: .indefinite)
        }

        if object.job == 45, !object.effectState.contains(.hide) { // JT_WARPNPC
            let request = EffectSpawnRequest(
                effectID: .ef_warpzone2,
                worldPosition: mapObject.worldPosition,
                ownerObjectID: object.objectID,
                targetObjectID: object.objectID
            )
            spawnEffect(request)
        }

        if object.deadSitState != .dead {
            applyStatusStates(
                for: mapObject,
                previousBodyState: .none,
                previousHealthState: [],
                previousEffectState: [],
                notify: false
            )
            syncLevelAura(for: mapObject)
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

            applyStatusStates(
                for: mapObject,
                previousBodyState: .none,
                previousHealthState: [],
                previousEffectState: [],
                notify: false
            )
            syncLevelAura(for: mapObject)
        } else if let existingObject = world.objects[object.objectID] {
            existingObject.speed = object.speed
            if object.baseLevel > 0, existingObject.baseLevel != object.baseLevel {
                existingObject.baseLevel = object.baseLevel
                syncLevelAura(for: existingObject)
            }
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
               let object = world.objects[objectID], !object.effectState.contains(.invisible) {
                let request = EffectSpawnRequest(
                    effectID: .ef_teleportation2,
                    worldPosition: object.worldPosition
                )
                spawnEffect(request)
            }

            removeObject(objectID: objectID)
            return
        }

        let wasFrozen = object.bodyState == .freeze
        object.showsHPSPBar = false
        object.death = MapObjectDeath(
            fadeDuration: object.type == .pc ? nil : 5
        )
        object.movement = nil
        object.cast = nil
        object.bodyState = .none
        object.healthState = []
        object.effectModifiers = MapObjectEffectModifiers()
        object.activeStatusTints.removeAll()
        object.activeStatusFreezes.removeAll()
        object.activeLevelAura = nil
        object.perform(.die, completion: .indefinite)
        removeEffects(ownedBy: objectID)
        if wasFrozen {
            spawnStatusSprite(.iceBreak, worldPosition: object.worldPosition)
        }

        if selectedTargetID == objectID {
            selectTarget(nil)
        }

        if objectID == world.player.objectID {
            state.isPlayerDead = true
            playSession.windowManager.open(.options)
        }
    }

    public func onMapObjectResurrected(objectID: GameObjectID) {
        if let object = world.objects[objectID] {
            object.death = nil
            object.perform(.idle, completion: .indefinite)
            if objectID == world.player.objectID {
                object.showsHPSPBar = true
            }
            syncLevelAura(for: object)
            restoreHatEffects(for: object)
        }

        if objectID == world.player.objectID {
            state.isPlayerDead = false
            playSession.windowManager.close(.options)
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
        guard let mapObject = world.objects[objectID] else {
            return
        }

        let previousBodyState = mapObject.bodyState
        let previousHealthState = mapObject.healthState
        let previousEffectState = mapObject.effectState

        mapObject.bodyState = bodyState
        mapObject.healthState = healthState
        mapObject.effectState = effectState

        applyStatusStates(
            for: mapObject,
            previousBodyState: previousBodyState,
            previousHealthState: previousHealthState,
            previousEffectState: previousEffectState,
            notify: true
        )
    }

    public func onMapObjectStatusChange(
        objectID: GameObjectID,
        statusID: Int,
        isActive: Bool,
        values: (Int, Int, Int) = (0, 0, 0),
        isEnter: Bool = false
    ) {
        guard let mapObject = world.objects[objectID],
              let status = OfficialStatusChangeID(rawValue: statusID) else {
            return
        }

        if status == .efst_head_equipment_effect {
            setHatEffect(hatEffectID: values.0, isActive: isActive, for: mapObject)
            return
        }

        let isPlayer = objectID == world.player.objectID
        let isPlayerJob = SpriteJob(rawValue: mapObject.job).isPlayer
        let isMonster = mapObject.type == .monster
        let statusInfo = StatusEffectInfo.info(
            for: status,
            isActive: isActive,
            values: values,
            isPlayer: isPlayer,
            isPlayerJob: isPlayerJob,
            isMonster: isMonster
        )

        if statusInfo.delegatesToSkillActionHook {
            let attachmentKey = EffectAttachmentKey.status(statusID)
            removeEffects(ownedBy: objectID, key: attachmentKey)
            for additionalStatus in SkillActionHook.additionalStatusIDsToClearOnEnd(for: status) {
                removeEffects(ownedBy: objectID, key: .status(additionalStatus.rawValue))
            }
            if isActive {
                let hook = SkillActionHook.statusBeginHook(for: status, value1: values.0)
                if !hook.isEmpty {
                    spawnSkillActionHook(
                        hook,
                        sourceObject: mapObject,
                        targetObject: mapObject,
                        attachmentKey: attachmentKey
                    )
                }
            }
            return
        }

        if statusInfo.removesExistingStatusEffects {
            removeEffects(ownedBy: objectID, key: .status(statusID))
        }
        for additionalStatus in statusInfo.additionalStatusIDsToClear {
            removeEffects(ownedBy: objectID, key: .status(additionalStatus.rawValue))
        }

        if let tint = statusInfo.targetTint {
            switch tint {
            case .set(let color):
                mapObject.activeStatusTints[statusID] = color
            case .clear:
                mapObject.activeStatusTints.removeValue(forKey: statusID)
            }
        }

        if let freezesMotion = statusInfo.freezesMotion {
            if freezesMotion {
                mapObject.activeStatusFreezes.insert(statusID)
            } else {
                mapObject.activeStatusFreezes.remove(statusID)
            }
        }

        if !isEnter {
            let soundSource = GameAudio.Source(position: mapObject.worldPosition, range: .infinity)
            for sound in statusInfo.sounds {
                audioPlayer.playSoundEffect(named: sound.name, from: soundSource)
            }
        }

        for spriteKind in statusInfo.statusSprites {
            spawnStatusSprite(
                spriteKind,
                worldPosition: mapObject.worldPosition,
                ownerObjectID: objectID,
                attachmentKey: .status(statusID)
            )
        }

        for effectSpawn in statusInfo.effects {
            let request = EffectSpawnRequest(
                effectID: effectSpawn.effectID,
                worldPosition: mapObject.worldPosition,
                ownerObjectID: effectSpawn.attachesToStatusSlot ? objectID : nil,
                targetObjectID: objectID,
                sourceObjectID: objectID,
                attachmentKey: effectSpawn.attachesToStatusSlot ? .status(statusID) : .untagged,
                level: effectSpawn.level,
                delay: effectSpawn.delay,
                duration: effectSpawn.duration,
                extraParams: effectSpawn.extraParams
            )
            spawnEffect(request)
        }
    }

    public func onMapObjectHatEffectsChanged(objectID: GameObjectID, hatEffectIDs: [Int], isActive: Bool) {
        guard let mapObject = world.objects[objectID] else {
            return
        }

        for hatEffectID in hatEffectIDs {
            setHatEffect(hatEffectID: hatEffectID, isActive: isActive, for: mapObject)
        }
    }

    public func onMapObjectSpriteChanged(objectID: GameObjectID, look: Look, value: Int, value2: Int) {
        guard let mapObject = world.objects[objectID] else {
            if look == .base {
                onSkillUnitJobChanged(objectID: objectID, newRawUnitID: value)
            }
            return
        }

        switch look {
        case .base:
            mapObject.job = value
            syncLevelAura(for: mapObject)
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

        addCombatTexts(for: hits, targetObjectID: objectAction.targetObjectID, hitSoundName: hitSoundName(for: objectAction))

        addHitEffect(for: objectAction)
        addArrowProjectileEffect(for: objectAction)
    }

    public func onMapObjectUsedItem(objectID: GameObjectID, itemID: Int) {
        guard let object = world.objects[objectID] else {
            return
        }

        let effectID: EffectID? = switch itemID {
        case 501, 507, 545, 569, 578, 11567, 11568, 11570:
            .ef_potion1
        case 502, 579, 11569:
            .ef_potion2
        case 503, 508, 546, 11566, 11574:
            .ef_potion3
        case 504, 509, 547, 11565, 11573:
            .ef_potion4
        case 505, 510, 11572:
            .ef_potion5
        case 506, 511, 11571:
            .ef_potion6
        case 512, 513, 515, 516, 531, 532, 534, 535, 548:
            .ef_potion7
        case 514, 533, 568, 607:
            .ef_potion8
        case 645:
            .ef_potion_con
        case 656:
            .ef_potion_
        case 657:
            .ef_potion_berserk
        default:
            nil
        }

        if let effectID {
            let request = EffectSpawnRequest(
                effectID: effectID,
                worldPosition: object.worldPosition,
                ownerObjectID: objectID,
                targetObjectID: objectID
            )
            spawnEffect(request)
        }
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
            sourceObject.cast = MapObjectCast(duration: castTime)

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
            castEffectID: actionInfo.effectID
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
            targetObjectID: targetObjectID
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
            useInfo: useInfo
        )
    }

    public func onMapObjectSkillPerformed(objectSkill: MapObjectSkill) {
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

        addCombatTexts(for: hits, targetObjectID: objectSkill.targetObjectID)

        addSkillPerformedEffects(
            for: objectSkill,
            hits: hits,
            performCastEffectID: performActionInfo?.effectID ?? .ef_none
        )
    }

    func onMapObjectChat(objectID: GameObjectID, message: String, color: MessageCenter.MessageColor? = nil) {
        guard !message.isEmpty, let object = world.objects[objectID] else {
            return
        }

        object.chat = MapObjectChat(message: message, color: color)
    }

    func onMapObjectEmotion(objectID: GameObjectID, emotionID: Int) {
        guard let object = world.objects[objectID] else {
            return
        }

        spawnEmotion(emotionID: emotionID, worldPosition: object.worldPosition, ownerObjectID: objectID)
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

        let request = EffectSpawnRequest(
            effectID: effectID,
            worldPosition: object.worldPosition,
            ownerObjectID: objectID,
            targetObjectID: objectID
        )
        spawnEffect(request)
    }

    public func onSpecialEffectSpawned(effect: NotifyEffect, objectID: GameObjectID) {
        guard let object = world.objects[objectID] else {
            return
        }

        let effectID: EffectID = switch effect {
        case .base_level_up:
            .ef_angel
        case .job_level_up:
            object.jobLevel > 50 ? .ef_joblvup50 : .ef_joblvup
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

        let request = EffectSpawnRequest(
            effectID: effectID,
            worldPosition: object.worldPosition,
            ownerObjectID: objectID,
            targetObjectID: objectID
        )
        spawnEffect(request)

        if objectID == world.player.objectID {
            switch effect {
            case .base_level_up, .super_novice_base_level_up, .taekwon_base_level_up:
                audioPlayer.playSoundEffect(named: "levelup.wav")
            default:
                break
            }
        }
    }

    public func onVisualEffectSpawned(effectID: EffectID, objectID: GameObjectID, amount: Int) {
        guard let object = world.objects[objectID] else {
            return
        }

        if amount > 0, let combatTextKind = CombatText.Kind(effectID: effectID) {
            let combatText = CombatText(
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

        let request = EffectSpawnRequest(
            effectID: effectID,
            worldPosition: object.worldPosition,
            ownerObjectID: objectID,
            targetObjectID: objectID
        )
        spawnEffect(request)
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
            groundInfo: groundInfo
        )
    }

    // MARK: - Skill Unit

    public func onSkillUnitEntered(
        objectID: GameObjectID,
        creatorObjectID: GameObjectID,
        rawUnitID: Int,
        gridPosition: SIMD2<Int>,
        range: Int,
        level: Int,
        isVisible: Bool
    ) {
        if world.skillUnits[objectID] != nil {
            onSkillUnitDisappeared(objectID: objectID)
        }

        let resolvedVisible = isVisible || creatorObjectID == world.player.objectID
        let worldPosition = world.mapGrid.worldPosition(for: gridPosition)
        let unit = MapSceneSkillUnit(
            objectID: objectID,
            creatorObjectID: creatorObjectID,
            rawUnitID: rawUnitID,
            gridPosition: gridPosition,
            worldPosition: worldPosition,
            range: range,
            level: level,
            isVisible: resolvedVisible
        )

        let unitID = unit.unitID
        if let unitID {
            unit.detonationEffectID = SkillUnitEffectInfo.detonationEffectID(for: unitID, level: level)
            if resolvedVisible && SkillUnitEffectInfo.showsTrapModelOnEntry(for: unitID) {
                unit.modelName = SkillUnitEffectInfo.trapModelName(for: unitID)
            }
        }

        world.skillUnits[objectID] = unit

        if let unitID, let soundName = SkillUnitEffectInfo.entrySoundName(for: unitID) {
            playSound(named: soundName, atWorldPosition: worldPosition, delay: 0)
        }

        let attachmentKey = EffectAttachmentKey.skillUnit(objectID)
        let entryEffects = SkillUnitEffectInfo.entryEffects(for: unitID, rawUnitID: rawUnitID, level: level)
        if !entryEffects.isEmpty {
            for entry in entryEffects {
                if entry.requiresVisible && !unit.isVisible {
                    continue
                }
                spawnEffect(
                    EffectSpawnRequest(
                        effectID: entry.effectID,
                        worldPosition: worldPosition,
                        ownerObjectID: objectID,
                        attachmentKey: attachmentKey,
                        level: entry.passesLevel ? level : 0,
                        delay: entry.delay,
                        strTransform: entry.strTransform,
                        followCamera: entry.followCamera
                    )
                )
            }
        } else if let unitID {
            let hook = SkillActionHook.skillUnitCreateHook(for: unitID, level: level)
            if !hook.isEmpty {
                spawnSkillUnitHook(hook, unit: unit, attachmentKey: attachmentKey)
            }
        }
    }

    public func onSkillUnitUpdated(objectID: GameObjectID) {
        guard let unit = world.skillUnits[objectID],
              !unit.isVisible,
              let unitID = unit.unitID,
              SkillUnitEffectInfo.supportsVisibilityReveal(for: unitID) else {
            return
        }

        unit.isVisible = true
        unit.modelName = SkillUnitEffectInfo.trapModelName(for: unitID)

        let attachmentKey = EffectAttachmentKey.skillUnit(objectID)
        for effectID in SkillUnitEffectInfo.revealEffects(for: unitID) {
            spawnEffect(
                EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: unit.worldPosition,
                    ownerObjectID: objectID,
                    attachmentKey: attachmentKey
                )
            )
        }
    }

    public func onSkillUnitJobChanged(objectID: GameObjectID, newRawUnitID: Int) {
        guard let unit = world.skillUnits[objectID] else {
            return
        }

        unit.rawUnitID = newRawUnitID
        unit.effectTimerTicks = 36000
        unit.hasSpawnedOnce = false
        unit.hasLaunchedKeepAliveEffect = false

        if let unitID = unit.unitID {
            switch unitID {
            case .warp_waiting:
                playSound(named: "effect\\EF_Portal.wav", atWorldPosition: unit.worldPosition, delay: 0)
            case .used_traps:
                if let detonationEffectID = unit.detonationEffectID {
                    spawnEffect(
                        EffectSpawnRequest(
                            effectID: detonationEffectID,
                            worldPosition: unit.worldPosition
                        )
                    )
                }
            default:
                break
            }

            if unit.isVisible, let modelName = SkillUnitEffectInfo.trapModelName(for: unitID) {
                unit.modelName = modelName
            }
        }
    }

    public func onSkillUnitDisappeared(objectID: GameObjectID) {
        guard let unit = world.skillUnits[objectID] else {
            return
        }

        let attachmentKey = EffectAttachmentKey.skillUnit(objectID)

        if let unitID = unit.unitID {
            let removeHook = SkillActionHook.skillUnitRemoveHook(for: unitID)
            if !removeHook.isEmpty {
                spawnSkillUnitHook(removeHook, unit: unit, attachmentKey: .untagged)
            }
        }

        removeEffects(ownedBy: objectID, key: attachmentKey)
        world.skillUnits.removeValue(forKey: objectID)
    }
}

// MARK: - Combat Text

extension MapScene {
    private func addCombatTexts(for hits: [MapObjectHit], targetObjectID: GameObjectID, hitSoundName: String? = nil) {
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
                target: target,
                amount: hit.damage,
                delay: hit.delay
            )
            world.combatTexts.append(combatText)

            // Monsters taking more than one hit show a combo text.
            if showsCombo, let combo = hit.combo {
                let comboText = CombatText(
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

        let request = EffectSpawnRequest(
            effectID: .ef_hit1,
            worldPosition: targetObject.worldPosition,
            targetObjectID: targetObject.objectID,
            delay: TimeInterval(objectAction.sourceSpeed) / 1000
        )
        spawnEffect(request)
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
              let targetObject = world.objects[objectAction.targetObjectID] else {
            return
        }

        let delay = TimeInterval(objectAction.sourceSpeed) / 1000
        if SpriteJob(rawValue: sourceObject.job).isPlayer,
           sourceObject.weaponType == .w_bow {
            spawnArrowProjectile(
                from: sourceObject.worldPosition,
                to: targetObject.worldPosition,
                targetObjectID: targetObject.objectID,
                sourceObjectID: objectAction.sourceObjectID,
                sourceJobID: sourceObject.job,
                delay: delay
            )
        } else if EffectManager.mandraAttackJobIDs.contains(sourceObject.job) {
            spawnMandraAttack(
                at: targetObject.worldPosition,
                targetObjectID: targetObject.objectID,
                sourceJobID: sourceObject.job,
                delay: delay
            )
        }
    }

    private func addSkillCastEffects(
        skillID: SkillID,
        sourceObject: MapSceneMapObject,
        targetObject: MapSceneMapObject?,
        gridPosition: SIMD2<Int>?,
        castTime: TimeInterval,
        castEffectID: EffectID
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
                    groundWorldPosition: gridPosition.map { world.mapGrid.worldPosition(for: $0) },
                    attachmentKey: .cast
                )
            }
            if !targetCastHook.isEmpty {
                spawnSkillActionHook(
                    targetCastHook,
                    sourceObject: sourceObject,
                    targetObject: targetObject
                )
            }
            if !groundCastHook.isEmpty, let gridPosition {
                spawnSkillActionHook(
                    groundCastHook,
                    sourceObject: sourceObject,
                    targetObject: nil,
                    groundWorldPosition: world.mapGrid.worldPosition(for: gridPosition)
                )
            }
            return
        }

        // Non-hook path (SkillActionInfo / Lua beginEffectID)
        if castEffectID != .ef_none {
            let request = EffectSpawnRequest(
                effectID: castEffectID,
                worldPosition: sourceObject.worldPosition,
                ownerObjectID: sourceObject.objectID,
                targetObjectID: sourceObject.objectID,
                attachmentKey: .cast,
                duration: castTime > 0 ? castTime : nil
            )
            spawnEffect(request)
        }
    }

    private func addSkillUseEffects(
        skillID: SkillID,
        level: Int,
        sourceObject: MapSceneMapObject?,
        targetObject: MapSceneMapObject?,
        sourceObjectID: GameObjectID,
        targetObjectID: GameObjectID,
        useInfo: SkillUseEffectInfo
    ) {
        // Hook path (SkillActionHook)
        let effectHook = SkillActionHook.effectHook(for: skillID, level: level)
        if !effectHook.isEmpty {
            spawnSkillActionHook(
                effectHook,
                sourceObject: sourceObject,
                targetObject: targetObject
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
                        let request = EffectSpawnRequest(
                            effectID: EffectID(rawValue: rawEffectID),
                            worldPosition: anchorObject.worldPosition,
                            sourceWorldPosition: sourceObject?.worldPosition,
                            ownerObjectID: anchorObject.objectID,
                            targetObjectID: effectTargetID,
                            sourceObjectID: sourceObjectID,
                            level: level
                        )
                        spawnEffect(request)
                    }
                }
                if let targetObject {
                    if let targetWaveFileName = entry.targetWaveFileName {
                        let source = GameAudio.Source(position: targetObject.worldPosition, range: .infinity)
                        audioPlayer.playSoundEffect(named: targetWaveFileName, from: source)
                    }
                    for rawEffectID in entry.targetEffectIDs {
                        let request = EffectSpawnRequest(
                            effectID: EffectID(rawValue: rawEffectID),
                            worldPosition: targetObject.worldPosition,
                            sourceWorldPosition: sourceObject?.worldPosition,
                            ownerObjectID: targetObjectID,
                            targetObjectID: targetObjectID,
                            sourceObjectID: sourceObjectID,
                            level: level
                        )
                        spawnEffect(request)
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
            targetObjectID: targetObjectID
        )
    }

    private func spawnSkillUseEffects(
        _ effectSpawns: [SkillUseEffectInfo.EffectSpawn],
        level: Int,
        sourceObject: MapSceneMapObject?,
        targetObject: MapSceneMapObject?,
        sourceObjectID: GameObjectID,
        targetObjectID: GameObjectID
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
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    ownerObjectID: targetObjectID,
                    targetObjectID: targetObjectID,
                    sourceObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay
                )
                spawnEffect(request)
            case .source:
                guard let sourceObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    ownerObjectID: sourceObjectID,
                    targetObjectID: sourceObjectID,
                    sourceObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay
                )
                spawnEffect(request)
            case .sourceToTarget:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    ownerObjectID: sourceObjectID,
                    targetObjectID: targetObjectID,
                    sourceObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay
                )
                spawnEffect(request)
            case .targetToSource:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    ownerObjectID: targetObjectID,
                    targetObjectID: targetObjectID,
                    sourceObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay
                )
                spawnEffect(request)
            }
        }
    }

    private func addSkillPerformedEffects(
        for objectSkill: MapObjectSkill,
        hits: [MapObjectHit],
        performCastEffectID: EffectID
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
                        targetObject: targetObject
                    )
                }
                if !hitHook.isEmpty {
                    spawnSkillActionHook(
                        hitHook,
                        sourceObject: sourceObject,
                        targetObject: targetObject
                    )
                }
                for (delay, damageHook) in damageHooks {
                    spawnSkillActionHook(
                        damageHook,
                        sourceObject: sourceObject,
                        targetObject: targetObject,
                        extraDelay: delay
                    )
                }
                return
            }

            // Non-hook path (Lua SkillEffectInfoTable)
            if let entry = skillEffectInfoTable?.entry(forSkillID: skillID.rawValue) {
                addSkillEffectInfoEffects(entry, for: objectSkill, hits: hits)
                return
            }
        }

        // Non-hook path (classic SkillDamageEffectInfo)
        addSkillDamageEffects(
            for: objectSkill,
            performCastEffectID: performCastEffectID
        )
    }

    private func addGroundSkillEffects(
        skillID: SkillID,
        level: Int,
        sourceObject: MapSceneMapObject?,
        sourceObjectID: GameObjectID,
        position: SIMD2<Int>,
        worldPosition: SIMD3<Float>,
        groundInfo: GroundSkillEffectInfo
    ) {
        // Hook path (SkillActionHook)
        let groundEffectHook = SkillActionHook.groundEffectHook(for: skillID, level: level)
        if !groundEffectHook.isEmpty {
            spawnSkillActionHook(
                groundEffectHook,
                sourceObject: sourceObject,
                targetObject: nil,
                groundWorldPosition: worldPosition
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
                let request = EffectSpawnRequest(
                    effectID: EffectID(rawValue: rawEffectID),
                    worldPosition: worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    sourceObjectID: sourceObjectID,
                    level: level
                )
                spawnEffect(request)
            }
            return
        }

        // Non-hook path (GroundSkillEffectInfo)
        for soundName in groundInfo.soundNames {
            let source = GameAudio.Source(position: worldPosition, range: .infinity)
            audioPlayer.playSoundEffect(named: soundName, from: source)
        }

        for effectSpawn in groundInfo.effects {
            let effectDuration = effectSpawn.durationTicks.map { TimeInterval($0) / 60.0 }
            let effectLevel = effectSpawn.usesSkillLevel ? level : 0

            switch effectSpawn.anchor {
            case .ground:
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: worldPosition,
                    sourceObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay,
                    duration: effectDuration
                )
                spawnEffect(request)
            case .groundOffset(let offset):
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: worldPosition + offset,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: worldPosition + offset,
                    sourceObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay,
                    duration: effectDuration
                )
                spawnEffect(request)
            case .caster:
                guard let sourceObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    ownerObjectID: sourceObjectID,
                    targetObjectID: sourceObjectID,
                    sourceObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay,
                    duration: effectDuration
                )
                spawnEffect(request)
            case .casterWithGroundTarget:
                guard let sourceObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetWorldPosition: worldPosition,
                    ownerObjectID: sourceObjectID,
                    sourceObjectID: sourceObjectID,
                    level: effectLevel,
                    delay: effectSpawn.delay,
                    duration: effectDuration
                )
                spawnEffect(request)
            }
        }
    }

    private func addSkillEffectInfoEffects(
        _ entry: SkillEffectInfoTable.Entry,
        for objectSkill: MapObjectSkill,
        hits: [MapObjectHit]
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
                let request = EffectSpawnRequest(
                    effectID: EffectID(rawValue: rawEffectID),
                    worldPosition: anchorObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    ownerObjectID: anchorObject.objectID,
                    targetObjectID: targetID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    level: objectSkill.level
                )
                spawnEffect(request)
            }
        }

        if let targetObject {
            let targetDelay = hits.first?.delay ?? 0
            if let targetWaveFileName = entry.targetWaveFileName {
                let source = GameAudio.Source(position: targetObject.worldPosition, range: .infinity)
                audioPlayer.playSoundEffect(named: targetWaveFileName, from: source, afterDelay: targetDelay)
            }

            for rawEffectID in entry.targetEffectIDs {
                let request = EffectSpawnRequest(
                    effectID: EffectID(rawValue: rawEffectID),
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetObjectID: objectSkill.targetObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    level: objectSkill.level,
                    delay: targetDelay
                )
                spawnEffect(request)
            }
        }
    }

    private func addSkillDamageEffects(
        for objectSkill: MapObjectSkill,
        performCastEffectID: EffectID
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
                spawnArrowProjectile(
                    from: sourceObject.worldPosition,
                    to: world.mapGrid.worldPosition(for: gridPosition),
                    targetObjectID: offset == .zero ? objectSkill.targetObjectID : nil,
                    sourceObjectID: objectSkill.sourceObjectID,
                    sourceJobID: sourceObject.job
                )
            }
        }

        for effectSpawn in damageInfo.effects {
            switch effectSpawn.anchor {
            case .target:
                guard let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    targetObjectID: objectSkill.targetObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    level: effectSpawn.count > 0 ? effectSpawn.count : objectSkill.level,
                    delay: effectSpawn.delay
                )
                spawnEffect(request)
            case .source:
                guard let sourceObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    ownerObjectID: objectSkill.sourceObjectID,
                    targetObjectID: objectSkill.sourceObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    level: effectSpawn.count > 0 ? effectSpawn.count : objectSkill.level,
                    delay: effectSpawn.delay
                )
                spawnEffect(request)
            case .sourceToTarget:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    ownerObjectID: objectSkill.sourceObjectID,
                    targetObjectID: objectSkill.targetObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    level: effectSpawn.count > 0 ? effectSpawn.count : objectSkill.level,
                    delay: effectSpawn.delay
                )
                spawnEffect(request)
            case .targetToSource:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectSpawn.effectID,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    targetObjectID: objectSkill.targetObjectID,
                    sourceObjectID: objectSkill.sourceObjectID,
                    level: effectSpawn.count > 0 ? effectSpawn.count : objectSkill.level,
                    delay: effectSpawn.delay
                )
                spawnEffect(request)
            }
        }
    }

    private func spawnSkillActionHook(
        _ hook: SkillActionHook,
        sourceObject: MapSceneMapObject?,
        targetObject: MapSceneMapObject?,
        groundWorldPosition: SIMD3<Float>? = nil,
        attachmentKey: EffectAttachmentKey = .untagged,
        extraDelay: TimeInterval = 0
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
                guard let sourceObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    ownerObjectID: sourceObject.objectID,
                    targetObjectID: sourceObject.objectID,
                    sourceObjectID: sourceObject.objectID,
                    attachmentKey: attachmentKey,
                    level: effectSpawn.level,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
            case .target:
                guard let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    ownerObjectID: targetObject.objectID,
                    targetObjectID: targetObject.objectID,
                    sourceObjectID: sourceObject?.objectID,
                    attachmentKey: attachmentKey,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
            case .sourceWorld:
                guard let sourceObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    sourceObjectID: sourceObject.objectID,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
            case .targetWorld:
                guard let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: targetObject.worldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    sourceObjectID: sourceObject?.objectID,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
            case .ground:
                guard let groundWorldPosition else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: groundWorldPosition,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: groundWorldPosition,
                    sourceObjectID: sourceObject?.objectID,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
            case .sourceToTarget:
                guard let sourceObject, let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: sourceObject.worldPosition,
                    sourceWorldPosition: sourceObject.worldPosition,
                    targetWorldPosition: targetObject.worldPosition,
                    ownerObjectID: sourceObject.objectID,
                    targetObjectID: targetObject.objectID,
                    sourceObjectID: sourceObject.objectID,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
            case .sourceOffset(let offset):
                guard let sourceObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: sourceObject.worldPosition + offset,
                    sourceWorldPosition: sourceObject.worldPosition,
                    sourceObjectID: sourceObject.objectID,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
            case .targetOffset(let offset):
                guard let targetObject else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: targetObject.worldPosition + offset,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: targetObject.worldPosition + offset,
                    sourceObjectID: sourceObject?.objectID,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
            case .groundOffset(let offset):
                guard let groundWorldPosition else {
                    continue
                }
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: groundWorldPosition + offset,
                    sourceWorldPosition: sourceObject?.worldPosition,
                    targetWorldPosition: groundWorldPosition + offset,
                    sourceObjectID: sourceObject?.objectID,
                    delay: totalDelay,
                    duration: effectSpawn.duration,
                    strTransform: strTransform,
                    strRenderMode: renderMode
                )
                spawnEffect(request)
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

// MARK: - Status States

extension MapScene {
    func applyStatusStates(
        for object: MapSceneMapObject,
        previousBodyState: StatusChangeOption1,
        previousHealthState: StatusChangeOption2,
        previousEffectState: StatusChangeOption,
        notify: Bool
    ) {
        let objectID = object.objectID
        let isPlayer = objectID == world.player.objectID
        let soundSource = GameAudio.Source(position: object.worldPosition, range: .infinity)

        // MARK: Effect State (OPTION_*)

        let effectState = object.effectState
        if notify {
            if effectState.contains(.sight), !previousEffectState.contains(.sight) {
                audioPlayer.playSoundEffect(named: "effect\\EF_Sight.wav", from: soundSource)
            }
            if effectState.contains(.ruwach), !previousEffectState.contains(.ruwach) {
                audioPlayer.playSoundEffect(named: "effect\\EF_Sight.wav", from: soundSource)
            }
        }

        let wasHiding = previousEffectState.contains(.hide)
        let isHiding = effectState.contains(.hide)
        if isHiding != wasHiding {
            let warpNPCJobID = 45
            let ninjaJobIDs: Set<Int> = [25, 4023]
            if isHiding {
                if object.job == warpNPCJobID {
                    removeEffects(ownedBy: objectID, key: .untagged)
                }
                if notify {
                    spawnStatusSprite(.smoke, worldPosition: object.worldPosition)
                    if !ninjaJobIDs.contains(object.job) {
                        spawnEffect(
                            EffectSpawnRequest(
                                effectID: .ef_bash,
                                worldPosition: object.worldPosition,
                                ownerObjectID: objectID,
                                targetObjectID: objectID
                            )
                        )
                    }
                }
                if !isPlayer {
                    object.showsHPSPBar = false
                }
            } else {
                if notify {
                    spawnStatusSprite(.smoke, worldPosition: object.worldPosition)
                }
                if isPlayer {
                    object.showsHPSPBar = true
                }
                if object.job == warpNPCJobID {
                    spawnEffect(
                        EffectSpawnRequest(
                            effectID: .ef_warpzone2,
                            worldPosition: object.worldPosition,
                            ownerObjectID: objectID,
                            targetObjectID: objectID
                        )
                    )
                }
            }
        }

        if !isPlayer {
            let becameCloaked = effectState.contains(.cloak) && !previousEffectState.contains(.cloak)
            let becameInvisible = effectState.contains(.invisible) && !previousEffectState.contains(.invisible)
            if becameCloaked || becameInvisible {
                object.showsHPSPBar = false
            }
        }

        let wasConcealed = previousEffectState.contains(.hide) || previousEffectState.contains(.cloak) || previousEffectState.contains(.invisible)
        let isConcealed = effectState.contains(.hide) || effectState.contains(.cloak) || effectState.contains(.invisible)
        if isConcealed != wasConcealed {
            syncLevelAura(for: object)
        }

        // MARK: Body State (OPT1_*)

        let bodyState = object.bodyState
        if bodyState != previousBodyState {
            switch previousBodyState {
            case .freeze:
                removeEffects(ownedBy: objectID, key: .bodyState(StatusChangeOption1.freeze.rawValue))
                spawnStatusSprite(.iceBreak, worldPosition: object.worldPosition)
                if notify {
                    audioPlayer.playSoundEffect(named: "_frozen_explosion.wav", from: soundSource)
                }
            case .stone:
                if notify {
                    audioPlayer.playSoundEffect(named: "_stone_explosion.wav", from: soundSource)
                }
            case .stun:
                removeEffects(ownedBy: objectID, key: .bodyState(StatusChangeOption1.stun.rawValue))
            case .sleep:
                removeEffects(ownedBy: objectID, key: .bodyState(StatusChangeOption1.sleep.rawValue))
            case .burning:
                removeEffects(ownedBy: objectID, key: .bodyState(StatusChangeOption1.burning.rawValue))
            case .imprison:
                removeEffects(ownedBy: objectID, key: .bodyState(StatusChangeOption1.imprison.rawValue))
            default:
                break
            }

            switch bodyState {
            case .freeze:
                spawnStatusSprite(
                    .ice,
                    worldPosition: object.worldPosition,
                    ownerObjectID: objectID,
                    attachmentKey: .bodyState(StatusChangeOption1.freeze.rawValue)
                )
                if notify {
                    audioPlayer.playSoundEffect(named: "_stonecurse.wav", from: soundSource)
                }
            case .stun:
                spawnStatusSprite(
                    .stun,
                    worldPosition: object.worldPosition,
                    ownerObjectID: objectID,
                    attachmentKey: .bodyState(StatusChangeOption1.stun.rawValue)
                )
                if notify {
                    audioPlayer.playSoundEffect(named: "_stun.wav", from: soundSource)
                }
            case .sleep:
                spawnStatusSprite(
                    .sleep,
                    worldPosition: object.worldPosition,
                    ownerObjectID: objectID,
                    attachmentKey: .bodyState(StatusChangeOption1.sleep.rawValue)
                )
            case .burning:
                spawnEffect(
                    EffectSpawnRequest(
                        effectID: .ef_burning,
                        worldPosition: object.worldPosition,
                        ownerObjectID: objectID,
                        targetObjectID: objectID,
                        attachmentKey: .bodyState(StatusChangeOption1.burning.rawValue)
                    )
                )
            case .imprison:
                spawnEffect(
                    EffectSpawnRequest(
                        effectID: .ef_bottom_basilica2,
                        worldPosition: object.worldPosition,
                        ownerObjectID: objectID,
                        targetObjectID: objectID,
                        attachmentKey: .bodyState(StatusChangeOption1.imprison.rawValue)
                    )
                )
            default:
                break
            }
        }

        // MARK: Health State (OPT2_*)

        let healthState = object.healthState

        let wasPoisoned = previousHealthState.contains(.poison) || previousHealthState.contains(.dpoison)
        let isPoisoned = healthState.contains(.poison) || healthState.contains(.dpoison)
        if isPoisoned && !wasPoisoned {
            if notify {
                audioPlayer.playSoundEffect(named: "_poison.wav", from: soundSource)
            }
            if isPlayer {
                spawnEffect(
                    EffectSpawnRequest(
                        effectID: .ef_poison,
                        worldPosition: object.worldPosition,
                        ownerObjectID: objectID,
                        targetObjectID: objectID,
                        attachmentKey: .healthState(StatusChangeOption2.poison.rawValue)
                    )
                )
            }
        } else if !isPoisoned && wasPoisoned {
            if isPlayer {
                removeEffects(ownedBy: objectID, key: .healthState(StatusChangeOption2.poison.rawValue))
            }
        }

        let wasCursed = previousHealthState.contains(.curse)
        let isCursed = healthState.contains(.curse)
        if isCursed && !wasCursed {
            spawnStatusSprite(
                .curse,
                worldPosition: object.worldPosition,
                ownerObjectID: objectID,
                attachmentKey: .healthState(StatusChangeOption2.curse.rawValue)
            )
            if notify {
                audioPlayer.playSoundEffect(named: "_curse.wav", from: soundSource)
            }
        } else if !isCursed && wasCursed {
            removeEffects(ownedBy: objectID, key: .healthState(StatusChangeOption2.curse.rawValue))
        }

        let wasSilenced = previousHealthState.contains(.silence)
        let isSilenced = healthState.contains(.silence)
        if isSilenced && !wasSilenced {
            spawnStatusSprite(
                .silence,
                worldPosition: object.worldPosition,
                ownerObjectID: objectID,
                attachmentKey: .healthState(StatusChangeOption2.silence.rawValue)
            )
            if notify {
                audioPlayer.playSoundEffect(named: "_silence.wav", from: soundSource)
            }
        } else if !isSilenced && wasSilenced {
            removeEffects(ownedBy: objectID, key: .healthState(StatusChangeOption2.silence.rawValue))
        }

        if notify, healthState.contains(.confusion), !previousHealthState.contains(.confusion) {
            audioPlayer.playSoundEffect(named: "_confusion.wav", from: soundSource)
        }

        let wasBlinded = previousHealthState.contains(.blind)
        let isBlinded = healthState.contains(.blind)
        if isBlinded && !wasBlinded {
            if notify {
                audioPlayer.playSoundEffect(named: "_blind.wav", from: soundSource)
            }
            if isPlayer {
                spawnEffect(
                    EffectSpawnRequest(
                        effectID: .ef_blind,
                        worldPosition: object.worldPosition,
                        ownerObjectID: objectID,
                        targetObjectID: objectID,
                        attachmentKey: .healthState(StatusChangeOption2.blind.rawValue)
                    )
                )
            }
        } else if !isBlinded && wasBlinded {
            if isPlayer {
                removeEffects(ownedBy: objectID, key: .healthState(StatusChangeOption2.blind.rawValue))
            }
        }
    }

    func syncLevelAura(for object: MapSceneMapObject) {
        let desiredAura = LevelAura.aura(
            forJob: object.job,
            objectType: object.type,
            baseLevel: object.baseLevel,
            isDead: object.isDead,
            effectState: object.effectState
        )
        guard desiredAura != object.activeLevelAura else {
            return
        }

        if object.activeLevelAura != nil {
            removeEffects(ownedBy: object.objectID, key: .levelAura)
        }

        object.activeLevelAura = desiredAura

        guard let desiredAura else {
            return
        }

        let (primaryEffectID, secondaryEffectID) = desiredAura.effectIDs
        for effectID in [primaryEffectID, secondaryEffectID] {
            let request = EffectSpawnRequest(
                effectID: effectID,
                worldPosition: object.worldPosition,
                ownerObjectID: object.objectID,
                targetObjectID: object.objectID,
                sourceObjectID: object.objectID,
                attachmentKey: .levelAura
            )
            spawnEffect(request)
        }
    }

    func restoreHatEffects(for object: MapSceneMapObject) {
        guard !object.isDead else {
            return
        }

        for hatEffectID in object.activeHatEffectIDs.sorted() {
            removeEffects(ownedBy: object.objectID, key: .hatEffect(hatEffectID))
            spawnHatEffect(hatEffectID: hatEffectID, for: object)
        }
    }

    private func setHatEffect(hatEffectID: Int, isActive: Bool, for object: MapSceneMapObject) {
        guard hatEffectID > 0 else {
            return
        }

        if isActive {
            guard object.activeHatEffectIDs.insert(hatEffectID).inserted else {
                return
            }
            guard !object.isDead else {
                return
            }
            spawnHatEffect(hatEffectID: hatEffectID, for: object)
        } else {
            object.activeHatEffectIDs.remove(hatEffectID)
            removeEffects(ownedBy: object.objectID, key: .hatEffect(hatEffectID))
        }
    }

    private func spawnHatEffect(hatEffectID: Int, for object: MapSceneMapObject) {
        let effectType = hatEffectTable?.effectType(forHatEffectID: hatEffectID) ?? .effectState
        let hatTableEffectID = EffectID(rawValue: EffectID.ef_hat_effect_base.rawValue + hatEffectID)
        let builtInEffectID = hatEffectTable?.builtInEffectID(forHatEffectID: hatEffectID).map(EffectID.init(rawValue:))

        switch effectType {
        case .effectState:
            spawnHatEffectInstance(effectID: hatTableEffectID, hatEffectID: hatEffectID, for: object)
        case .hat:
            if let builtInEffectID {
                spawnHatEffectInstance(effectID: builtInEffectID, hatEffectID: hatEffectID, for: object)
            } else {
                spawnHatEffectInstance(effectID: hatTableEffectID, hatEffectID: hatEffectID, for: object)
            }
        case .pair:
            spawnHatEffectInstance(effectID: hatTableEffectID, hatEffectID: hatEffectID, for: object)
            if let builtInEffectID {
                spawnHatEffectInstance(effectID: builtInEffectID, hatEffectID: hatEffectID, for: object)
            }
        case .footprintPNG:
            spawnHatEffectInstance(effectID: .ef_footprint, hatEffectID: hatEffectID, level: hatEffectID, for: object)
        case .footprintSTR:
            spawnHatEffectInstance(effectID: .ef_footprint_str, hatEffectID: hatEffectID, level: hatEffectID, for: object)
        }
    }

    private func spawnHatEffectInstance(
        effectID: EffectID,
        hatEffectID: Int,
        level: Int = 0,
        for object: MapSceneMapObject
    ) {
        let request = EffectSpawnRequest(
            effectID: effectID,
            worldPosition: object.worldPosition,
            ownerObjectID: object.objectID,
            targetObjectID: object.objectID,
            sourceObjectID: object.objectID,
            attachmentKey: .hatEffect(hatEffectID),
            level: level
        )
        spawnEffect(request)
    }
}

// MARK: - Skill Unit

extension MapScene {
    func tickSkillUnits() {
        for unit in world.skillUnits.values {
            guard let unitID = unit.unitID else {
                unit.effectTimerTicks += 1
                continue
            }

            let attachmentKey = EffectAttachmentKey.skillUnit(unit.objectID)

            switch SkillUnitEffectInfo.tickBehavior(for: unitID) {
            case .none:
                break

            case .keepAlive(let effectID, let shakesCamera, let randomSubEffects):
                if !unit.hasLaunchedKeepAliveEffect {
                    unit.hasLaunchedKeepAliveEffect = true
                    spawnEffect(
                        EffectSpawnRequest(
                            effectID: effectID,
                            worldPosition: unit.worldPosition,
                            ownerObjectID: unit.objectID,
                            attachmentKey: attachmentKey,
                            keepsAlive: true
                        )
                    )
                }
                if shakesCamera && unit.effectTimerTicks % 30 == 0 {
                    shakeCamera(amplitude: 0.25, duration: 0.25, frequency: 30)
                }
                if randomSubEffects.count >= 2 {
                    let roll = Int.random(in: 0..<100)
                    if roll == 1 {
                        spawnEffect(
                            EffectSpawnRequest(
                                effectID: randomSubEffects[0],
                                worldPosition: unit.worldPosition,
                                ownerObjectID: unit.objectID,
                                attachmentKey: attachmentKey
                            )
                        )
                    } else if roll == 2 {
                        spawnEffect(
                            EffectSpawnRequest(
                                effectID: randomSubEffects[1],
                                worldPosition: unit.worldPosition,
                                ownerObjectID: unit.objectID,
                                attachmentKey: attachmentKey
                            )
                        )
                    }
                }

            case .oneShot(let effects, let passesDoubleRangeAsLevel, let nextDetonationEffectID):
                if !unit.hasSpawnedOnce {
                    unit.hasSpawnedOnce = true
                    if let nextDetonationEffectID {
                        if let currentDetonation = unit.detonationEffectID {
                            spawnEffect(
                                EffectSpawnRequest(
                                    effectID: currentDetonation,
                                    worldPosition: unit.worldPosition,
                                    ownerObjectID: unit.objectID,
                                    attachmentKey: attachmentKey
                                )
                            )
                        }
                        unit.detonationEffectID = nextDetonationEffectID
                    } else {
                        let effectLevel = passesDoubleRangeAsLevel ? unit.range * 2 : 0
                        for effectID in effects {
                            spawnEffect(
                                EffectSpawnRequest(
                                    effectID: effectID,
                                    worldPosition: unit.worldPosition,
                                    ownerObjectID: unit.objectID,
                                    attachmentKey: attachmentKey,
                                    level: effectLevel
                                )
                            )
                        }
                    }
                }

            case .periodic(
                let effectID,
                _,
                let intervalSourceEffectID,
                let intervalOffset,
                let soundName,
                let colorChannels
            ):
                let interval = max(1, (intervalSourceEffectID ?? effectID).defaultLifetimeTicks - intervalOffset)
                if unit.effectTimerTicks >= interval {
                    unit.effectTimerTicks = 0
                    spawnEffect(
                        EffectSpawnRequest(
                            effectID: effectID,
                            worldPosition: unit.worldPosition,
                            ownerObjectID: unit.objectID,
                            attachmentKey: attachmentKey,
                            colorChannels: colorChannels
                        )
                    )
                    if let soundName {
                        playSound(named: soundName, atWorldPosition: unit.worldPosition, delay: 0)
                    }
                }

            case .areaScatter(let effectID, let extraEffectY):
                let interval = max(1, effectID.defaultLifetimeTicks - 20)
                if unit.effectTimerTicks >= interval {
                    unit.effectTimerTicks = 0
                    let centerEffect = EffectSpace.toEffectPosition(unit.worldPosition)
                    let radius = max(0, unit.range)
                    let duration = Double(interval + 20) / FrameTimer.defaultTickRate
                    for column in -radius...radius {
                        for row in -radius...radius {
                            let x = Float(column * 6) + centerEffect.x + Float(Int.random(in: 0..<11)) * 0.2 - 1.0
                            let z = Float(row * 6) + centerEffect.z + Float(Int.random(in: 0..<11)) * 0.2 - 1.0
                            let y = terrainHeight(atEffectX: x, effectZ: z)
                                + extraEffectY
                                - Float(Int.random(in: 0..<11)) * 0.4
                            let worldPosition = EffectSpace.toWorldPosition([x, y, z])
                            spawnEffect(
                                EffectSpawnRequest(
                                    effectID: effectID,
                                    worldPosition: worldPosition,
                                    ownerObjectID: unit.objectID,
                                    attachmentKey: attachmentKey,
                                    duration: duration
                                )
                            )
                        }
                    }
                }
            }

            unit.effectTimerTicks += 1
        }
    }

    private func spawnSkillUnitHook(
        _ hook: SkillActionHook,
        unit: MapSceneSkillUnit,
        attachmentKey: EffectAttachmentKey
    ) {
        let sourcePosition = world.objects[unit.creatorObjectID]?.worldPosition ?? unit.worldPosition

        for effectSpawn in hook.effects {
            guard let effectID = resolveHookEffectID(effectSpawn.target) else {
                continue
            }

            let request: EffectSpawnRequest
            switch effectSpawn.anchor {
            case .source:
                request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: unit.worldPosition,
                    ownerObjectID: unit.objectID,
                    attachmentKey: attachmentKey,
                    level: effectSpawn.level,
                    delay: effectSpawn.delay
                )
            case .sourceWorld, .targetWorld, .ground:
                request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: unit.worldPosition,
                    attachmentKey: attachmentKey,
                    level: effectSpawn.level,
                    delay: effectSpawn.delay
                )
            case .sourceToTarget:
                request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: unit.worldPosition,
                    sourceWorldPosition: sourcePosition,
                    targetWorldPosition: unit.worldPosition,
                    ownerObjectID: unit.objectID,
                    targetObjectID: unit.objectID,
                    sourceObjectID: unit.creatorObjectID,
                    attachmentKey: attachmentKey,
                    level: effectSpawn.level,
                    delay: effectSpawn.delay
                )
            default:
                request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: unit.worldPosition,
                    ownerObjectID: unit.objectID,
                    targetObjectID: unit.objectID,
                    attachmentKey: attachmentKey,
                    level: effectSpawn.level,
                    delay: effectSpawn.delay
                )
            }

            spawnEffect(request)
        }
    }

    private func resolveHookEffectID(_ target: SkillActionHook.EffectTarget) -> EffectID? {
        switch target {
        case .id(let effectID):
            effectID
        case .named(let name):
            ez2strEffectTable?.effectID(named: name)
        }
    }
}
