//
//  PlaySession.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/10/28.
//

import Foundation
import Metal
import Observation
import QuartzCore
import RagnarokConstants
import RagnarokEffects
import RagnarokLocalization
import RagnarokNetwork
import RagnarokPackets
import RagnarokScript

@MainActor
protocol PlaySessionDelegate: AnyObject {
    func playSession(_ playSession: PlaySession, didFailToEnterWithErrorMessage errorMessage: String)
    func playSessionDidRestart(_ playSession: PlaySession)
    func playSession(_ playSession: PlaySession, didReceiveErrorMessage errorMessage: String)
    func playSessionDidDisconnect(_ playSession: PlaySession)
    func playSessionDidExit(_ playSession: PlaySession)
}

@MainActor
@Observable
final class PlaySession {
    enum MapPhase {
        case connecting
        case loading(_ progress: Progress)
        case loaded(_ runtime: MapSceneRuntime)
    }

    private(set) var mapPhase: MapPhase = .connecting

    private(set) var account: AccountInfo
    private(set) var character: CharacterInfo

    var playerStatus: CharacterStatus
    var overweightThresholdPercent = 50
    var inventory: Inventory
    var skillList: SkillList
    var skillCooldowns: [Int : SkillCooldown]
    var statusChanges: [StatusChange]
    var shortcutList: ShortcutList
    let messageCenter: MessageCenter
    let windowManager = GameWindowManager()

    var dialog: NPCDialog?
    var illustration: NPCIllustration?

    @ObservationIgnored private var pendingCompositionCardIndex: Int?

    var interactionMode: GameInteractionMode = .direct

    @ObservationIgnored weak var delegate: (any PlaySessionDelegate)?

    @ObservationIgnored private let context: GameContext
    @ObservationIgnored private let audioPlayer: GameAudioPlayer

    @ObservationIgnored private var mapClient: NetworkClient?
    @ObservationIgnored private var keepaliveTask: Task<Void, Never>?

    @ObservationIgnored private var serverClock = ServerClock()
    @ObservationIgnored private var serverTimeRequestTime: TimeInterval?

    var mapRuntime: MapSceneRuntime? {
        if case .loaded(let runtime) = mapPhase {
            runtime
        } else {
            nil
        }
    }

    var mapScene: MapScene? {
        mapRuntime?.scene
    }

    init(context: GameContext, audioPlayer: GameAudioPlayer, account: AccountInfo, character: CharacterInfo) {
        self.context = context
        self.audioPlayer = audioPlayer
        self.account = account
        self.character = character

        self.playerStatus = CharacterStatus(from: character)
        self.inventory = Inventory()
        self.skillList = SkillList()
        self.skillCooldowns = [:]
        self.statusChanges = []
        self.shortcutList = ShortcutList()
        self.messageCenter = MessageCenter(
            itemInfoTable: context.itemInfoTable,
            skillInfoTable: context.skillInfoTable,
            messageStringTable: context.messageStringTable
        )
    }

    /// Keeps the current cooldown when it would end later than the new one.

    // MARK: - Map Client

    func start(mapServer: MapServerInfo) {
        let mapClient = NetworkClient(
            name: "Map",
            address: mapServer.ip,
            port: mapServer.port
        )
        self.mapClient = mapClient

        // Handle error stream
        Task { [weak self] in
            for await error in mapClient.errorStream {
                logger.warning("\(error)")
                self?.handleClientError(error, from: mapClient)
            }
        }

        // Handle packet stream
        Task { [weak self] in
            for await packet in mapClient.packetStream {
                self?.handlePacket(packet)
            }
        }

        mapClient.connect()

        let packet = PacketFactory.CZ_ENTER(account: account, charID: character.charID)
        mapClient.sendPacket(packet)

        if PACKET_VERSION < 20070521 {
            mapClient.receiveDataAndPacket(count: 4) { [weak self] data in
                let accountID = data.withUnsafeBytes({ $0.load(as: UInt32.self) })
                Task { @MainActor in
                    self?.account.update(accountID: accountID)
                }
            }
        } else {
            mapClient.receivePacket()
        }

        startKeepalive()
    }

    func stop() {
        mapRuntime?.unload()
        messageCenter.clearBroadcasts()

        keepaliveTask?.cancel()
        keepaliveTask = nil

        mapClient?.disconnect()
        mapClient = nil

        // The scene holds this session, so keeping the runtime would leak both.
        mapPhase = .connecting
    }

    /// Keep alive and synchronize the server clock.
    ///
    /// Send ``PACKET_CZ_REQUEST_TIME`` every second for the first 5 seconds, then every 10 seconds.
    /// The map server drops it until the map is loaded, so it restarts after each map load.
    private func startKeepalive() {
        guard let mapClient else {
            return
        }

        let startTime = CACurrentMediaTime()

        keepaliveTask?.cancel()
        keepaliveTask = Task {
            var requestCount = 0
            while !Task.isCancelled {
                let currentTime = CACurrentMediaTime()
                let clientTime = Int((currentTime - startTime) * 1000)
                serverTimeRequestTime = currentTime

                let packet = PacketFactory.CZ_REQUEST_TIME(clientTime: UInt32(truncatingIfNeeded: clientTime))
                mapClient.sendPacket(packet)

                try? await Task.sleep(for: requestCount < 5 ? .seconds(1) : .seconds(10))
                requestCount += 1
            }
        }
    }

    private func handleClientError(_ error: NetworkClientError, from client: NetworkClient) {
        guard client === mapClient else {
            return
        }

        switch error {
        case .network, .disconnected:
            if case .connecting = mapPhase {
                let messageString = context.messageStringTable[1]
                delegate?.playSession(self, didFailToEnterWithErrorMessage: messageString)
            } else {
                delegate?.playSessionDidDisconnect(self)
            }
        case .decoding, .encoding:
            break
        }
    }

    private func handlePacket(_ packet: any DecodablePacket) {
        switch packet {
        // Map
        case let packet as PACKET_ZC_ACCEPT_ENTER:
            let currentTime = CACurrentMediaTime()
            serverClock.synchronize(serverTick: packet.startTime, receiveTime: currentTime)
        case _ as PACKET_ZC_REFUSE_ENTER:
            let messageString = context.messageStringTable[9]
            delegate?.playSession(self, didFailToEnterWithErrorMessage: messageString)
        case let packet as PACKET_ZC_RESTART_ACK:
            if packet.type == 1 {
                delegate?.playSessionDidRestart(self)
            }
        case let packet as PACKET_ZC_ACK_REQ_DISCONNECT:
            if packet.result == 0 {
                stop()
                delegate?.playSessionDidExit(self)
            } else {
                messageCenter.addMessage(for: packet)
            }
        case let packet as PACKET_ZC_AID:
            account.update(accountID: packet.accountID)
        case _ as PACKET_ZC_PING_LIVE:
            let packet = PacketFactory.CZ_PING_LIVE()
            mapClient?.sendPacket(packet)
        case let packet as PACKET_ZC_NOTIFY_TIME:
            if let requestTime = serverTimeRequestTime {
                let currentTime = CACurrentMediaTime()
                serverClock.synchronize(serverTick: packet.time, receiveTime: currentTime, roundTripTime: currentTime - requestTime)
                serverTimeRequestTime = nil
            }
        case let packet as PACKET_SC_NOTIFY_BAN:
            let message = BannedMessage(from: packet)
            let messageString = context.messageStringTable[message.messageID]
            delegate?.playSession(self, didReceiveErrorMessage: messageString)
        case let packet as PACKET_ZC_NPCACK_MAPMOVE:
            let mapName = packet.mapName.replacingOccurrences(of: ".gat", with: ".rsw")
            let position = SIMD2(x: Int(packet.xPos), y: Int(packet.yPos))

            let isSameMap = mapScene?.mapName == mapName
            let clearedStatusIDs: [OfficialStatusChangeID] = [
                .efst_rg_cconfine_m,
                .efst_rg_cconfine_s,
                .efst_hiding,
            ]
            for statusID in clearedStatusIDs {
                if statusChanges.contains(where: { $0.statusID == statusID.rawValue }) {
                    removeStatusChange(statusID: statusID.rawValue)
                    if isSameMap {
                        mapScene?.onMapObjectStatusChange(objectID: account.accountID, statusID: statusID.rawValue, isActive: false, isEnter: false)
                    }
                }
            }

            dialog = nil
            illustration = nil
            pendingCompositionCardIndex = nil

            if mapScene?.state.isPlayerDead == true {
                windowManager.close(.options)
            }
            windowManager.closeTransientWindows()

            if let mapScene, isSameMap {
                mapScene.jump(toPosition: position)
                notifyMapLoaded()
                break
            }

            mapRuntime?.unload()
            messageCenter.clearBroadcasts()

            let progress = Progress()
            mapPhase = .loading(progress)

            Task {
                guard let device = MTLCreateSystemDefaultDevice() else {
                    fatalError("PlaySession: Metal is not available on this device")
                }

                let world = try await context.resourceManager.world(mapName: mapName)
                let mapGrid = MapGrid(gat: world.gat)

                let scene = MapScene(
                    mapName: mapName,
                    mapGrid: mapGrid,
                    account: account,
                    character: character,
                    playerPosition: position,
                    resourceManager: context.resourceManager,
                    audioPlayer: audioPlayer,
                    playSession: self
                )
                let renderResources = MapSceneRenderResources(device: device)
                let runtime = MapSceneRuntime(
                    scene: scene,
                    world: world,
                    renderResources: renderResources
                )

                do {
                    try await runtime.load(progress: progress)

                    notifyMapLoaded()

                    mapPhase = .loaded(runtime)
                } catch {
                    logger.warning("Map scene failed to load: \(error)")
                }
            }

        // Status
        case let packet as PACKET_ZC_STATUS:
            let basicStatus = CharacterBasicStatus(from: packet)
            playerStatus.update(from: basicStatus)
        case let packet as PACKET_ZC_RECOVER_PENALTY_OVERWEIGHT:
            if packet.percentage > 0 {
                overweightThresholdPercent = Int(packet.percentage)
            }
        case let packet as PACKET_ZC_PAR_CHANGE:
            if let sp = StatusProperty(rawValue: Int(packet.varID)) {
                let oldStatus = playerStatus
                playerStatus.update(property: sp, value: Int(packet.count))
                messageCenter.addMessages(for: sp, oldStatus: oldStatus, newStatus: playerStatus, overweightThresholdPercent: overweightThresholdPercent)
                mapScene?.onPlayerStatusChanged(property: sp, value: Int(packet.count))
            }
        case let packet as PACKET_ZC_LONGPAR_CHANGE:
            if let sp = StatusProperty(rawValue: Int(packet.varID)) {
                playerStatus.update(property: sp, value: Int(packet.amount))
            }
        case let packet as PACKET_ZC_LONGLONGPAR_CHANGE:
            if let sp = StatusProperty(rawValue: Int(packet.varID)) {
                playerStatus.update(property: sp, value: Int(packet.amount))
            }
        case let packet as PACKET_ZC_STATUS_CHANGE:
            if let sp = StatusProperty(rawValue: Int(packet.statusID)) {
                playerStatus.update(property: sp, value: Int(packet.value))
            }
        case let packet as PACKET_ZC_STATUS_CHANGE_ACK:
            if packet.ok != 0, let sp = StatusProperty(rawValue: Int(packet.sp)) {
                playerStatus.update(property: sp, value: Int(packet.value))
            }
        case let packet as PACKET_ZC_COUPLESTATUS:
            if let sp = StatusProperty(rawValue: Int(packet.statusType)) {
                playerStatus.update(property: sp, value: Int(packet.defaultStatus), value2: Int(packet.plusStatus))
            }
        case let packet as PACKET_ZC_ATTACK_RANGE:
            playerStatus.update(from: packet)
        case let packet as PACKET_ZC_RECOVERY:
            if let statusProperty = StatusProperty(rawValue: Int(packet.type)) {
                switch statusProperty {
                case .hp:
                    let amount = Int(packet.amount)
                    let hp = min(playerStatus.hp + amount, playerStatus.maxHp)
                    playerStatus.hp = hp
                    mapScene?.onPlayerHealthPointsRecovered(recovered: amount, current: hp)
                case .sp:
                    let amount = Int(packet.amount)
                    let sp = min(playerStatus.sp + amount, playerStatus.maxSp)
                    playerStatus.sp = sp
                    mapScene?.onPlayerSpellPointsRecovered(recovered: amount, current: sp)
                default:
                    break
                }
            }
        case let packet as PACKET_ZC_NOTIFY_EXP:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_HP_INFO:
            mapScene?.onMapObjectHealthUpdated(objectID: packet.GID, hp: Int(packet.HP), maxHp: Int(packet.maxHP))
        case let packet as PACKET_ZC_SPRITE_CHANGE:
            if let look = Look(rawValue: Int(packet.type)) {
                if packet.AID == account.accountID, look == .base {
                    character.job = Int(packet.val)
                }
                mapScene?.onMapObjectSpriteChanged(objectID: packet.AID, look: look, value: Int(packet.val), value2: Int(packet.val2))
            }
        case let packet as PACKET_ZC_STATE_CHANGE:
            let bodyState = StatusChangeOption1(rawValue: Int(packet.bodyState)) ?? .none
            let healthState = StatusChangeOption2(rawValue: Int(packet.healthState))
            let effectState = StatusChangeOption(rawValue: Int(packet.effectState))
            mapScene?.onMapObjectStateChanged(objectID: packet.AID, bodyState: bodyState, healthState: healthState, effectState: effectState)
        case let packet as PACKET_ZC_MSG_STATE_CHANGE:
            if packet.AID == account.accountID {
                if packet.state != 0 {
                    let currentTime = CACurrentMediaTime()
                    let statusChange = StatusChange(statusID: Int(packet.index), startTime: currentTime, duration: nil)
                    setStatusChange(statusChange)
                } else {
                    removeStatusChange(statusID: Int(packet.index))
                }
            }
            mapScene?.onMapObjectStatusChange(
                objectID: packet.AID,
                statusID: Int(packet.index),
                isActive: packet.state != 0,
                isEnter: false
            )
        case let packet as PACKET_ZC_MSG_STATE_CHANGE3:
            if packet.AID == account.accountID {
                let currentTime = CACurrentMediaTime()
                switch OfficialStatusChangeID(rawValue: Int(packet.index)) {
                case .efst_postdelay, .efst_groundmagic:
                    if packet.remain > 0 {
                        setGlobalSkillCooldown(startTime: currentTime, duration: TimeInterval(packet.remain) / 1000)
                    }
                default:
                    break
                }

                if packet.state != 0 {
                    let statusChange = StatusChange(from: packet, startTime: currentTime)
                    setStatusChange(statusChange)
                } else {
                    removeStatusChange(statusID: Int(packet.index))
                }
            }
            mapScene?.onMapObjectStatusChange(
                objectID: packet.AID,
                statusID: Int(packet.index),
                isActive: packet.state != 0,
                values: (Int(packet.val1), Int(packet.val2), Int(packet.val3)),
                isEnter: false
            )
        case let packet as PACKET_ZC_EFST_SET_ENTER:
            if packet.targetID == account.accountID {
                let currentTime = CACurrentMediaTime()
                let duration: TimeInterval? = packet.duration2 == 9999 ? nil : TimeInterval(packet.duration2) / 1000
                let statusChange = StatusChange(statusID: Int(packet.type), startTime: currentTime, duration: duration)
                setStatusChange(statusChange)
            }
            mapScene?.onMapObjectStatusChange(
                objectID: packet.targetID,
                statusID: Int(packet.type),
                isActive: true,
                values: (Int(packet.val1), Int(packet.val2), Int(packet.val3)),
                isEnter: true
            )
        case let packet as PACKET_ZC_EQUIPMENT_EFFECT:
            mapScene?.onMapObjectHatEffectsChanged(
                objectID: packet.aid,
                hatEffectIDs: packet.effects.map(Int.init),
                isActive: packet.status != 0
            )
        case let packet as PACKET_ZC_NOTIFY_EFFECT:
            if let effect = NotifyEffect(rawValue: Int(packet.effectId)) {
                mapScene?.onSpecialEffectSpawned(effect: effect, objectID: packet.aid)
            }
        case let packet as PACKET_ZC_NOTIFY_EFFECT2:
            let effectID = EffectID(rawValue: Int(packet.effectID))
            mapScene?.onEffectSpawned(effectID: effectID, objectID: packet.AID)
        case let packet as PACKET_ZC_NOTIFY_EFFECT3:
            let effectID = EffectID(rawValue: Int(packet.effectId))
            let amount = Int(packet.num)
            if packet.aid == account.accountID {
                switch effectID {
                case .ef_hptime:
                    let hp = min(max(0, playerStatus.hp + amount), playerStatus.maxHp)
                    if playerStatus.hp != hp {
                        playerStatus.hp = hp
                        mapScene?.onPlayerStatusChanged(property: .hp, value: hp)
                    }
                case .ef_sptime:
                    let sp = min(max(0, playerStatus.sp + amount), playerStatus.maxSp)
                    if playerStatus.sp != sp {
                        playerStatus.sp = sp
                        mapScene?.onPlayerStatusChanged(property: .sp, value: sp)
                    }
                default:
                    break
                }
            }
            mapScene?.onVisualEffectSpawned(effectID: effectID, objectID: packet.aid, amount: amount)
        case let packet as PACKET_ZC_RESURRECTION:
            logger.info("Object \(packet.gid) resurrected")
            mapScene?.onMapObjectResurrected(objectID: packet.gid)

        // Item
        case let packet as PACKET_ZC_INVENTORY_START:
            // invType: 0 = inventory, 1 = cart, 2 = storage, 3 = guild storage
            switch packet.invType {
            case 0:
                inventory.reset()
            case 2:
                let storage = Storage(name: packet.name)
                windowManager.open(.storage(storage))
            default:
                break
            }
        case _ as PACKET_ZC_INVENTORY_END:
            break
        case let packet as packet_itemlist_normal:
            // invType: 0 = inventory, 1 = cart, 2 = storage, 3 = guild storage
            switch packet.invType {
            case 0:
                inventory.update(from: packet)
            case 2:
                if case .storage(let storage) = windowManager.window(for: .storage) {
                    storage.update(from: packet)
                }
            default:
                break
            }
        case let packet as packet_itemlist_equip:
            // invType: 0 = inventory, 1 = cart, 2 = storage, 3 = guild storage
            switch packet.invType {
            case 0:
                inventory.update(from: packet)
            case 2:
                if case .storage(let storage) = windowManager.window(for: .storage) {
                    storage.update(from: packet)
                }
            default:
                break
            }
        case let packet as PACKET_ZC_EXTEND_BODYITEM_SIZE:
            inventory.update(from: packet)
        case let packet as PACKET_ZC_ACK_OPEN_MSGBOX_EXTEND_BODYITEM_SIZE:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_ACK_EXTEND_BODYITEM_SIZE:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_ITEM_ENTRY:
            let item = DroppedItem(from: packet)
            let position = SIMD2(x: Int(packet.x), y: Int(packet.y))
            mapScene?.onItemSpawned(item: item, position: position)
        case let packet as packet_dropflooritem:
            let item = DroppedItem(from: packet)
            let position = SIMD2(x: Int(packet.xPos), y: Int(packet.yPos))
            mapScene?.onItemSpawned(item: item, position: position)
        case let packet as PACKET_ZC_ITEM_DISAPPEAR:
            mapScene?.onItemVanished(objectID: packet.itemAid)
        case let packet as PACKET_ZC_ITEM_PICKUP_ACK:
            inventory.update(from: packet)
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_USE_ITEM_ACK:
            if packet.AID == account.accountID {
                inventory.update(from: packet)
            }
            if packet.result != 0 {
                mapScene?.onMapObjectUsedItem(objectID: packet.AID, itemID: Int(packet.itemId))
            }
        case let packet as PACKET_ZC_ITEM_THROW_ACK:
            inventory.update(from: packet)
        case let packet as PACKET_ZC_DELETE_ITEM_FROM_BODY:
            inventory.update(from: packet)
        case let packet as PACKET_ZC_REQ_WEAR_EQUIP_ACK:
            inventory.update(from: packet)
            if let item = inventory.items[Int(packet.index)] {
                messageCenter.addMessage(for: packet, itemID: item.itemID)
            }
        case let packet as PACKET_ZC_REQ_TAKEOFF_EQUIP_ACK:
            inventory.update(from: packet)
            if let item = inventory.items[Int(packet.index)] {
                messageCenter.addMessage(for: packet, itemID: item.itemID)
            }
        case let packet as PACKET_ZC_ACK_TAKEOFF_EQUIP_ALL:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_EQUIP_ARROW:
            inventory.update(from: packet)
        case let packet as PACKET_ZC_SEND_SWAP_EQUIPITEM_INFO:
            inventory.update(from: packet)
        case let packet as PACKET_ZC_REQ_WEAR_SWITCHEQUIP_ADD_RESULT:
            inventory.update(from: packet)
            messageCenter.addMessage(for: packet, itemID: inventory.items[Int(packet.index)]?.itemID)
        case let packet as PACKET_ZC_REQ_WEAR_SWITCHEQUIP_REMOVE_RESULT:
            let itemID = inventory.items[Int(packet.index)]?.itemID
            inventory.update(from: packet)
            messageCenter.addMessage(for: packet, itemID: itemID)
        case let packet as PACKET_ZC_REQ_FULLSWITCH_RESULT:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_CHANGE_ITEM_OPTION:
            inventory.update(from: packet)
        case let packet as PACKET_ZC_NOTIFY_BIND_ON_EQUIP:
            inventory.update(from: packet)
            if let item = inventory.items[Int(packet.index)] {
                messageCenter.addMessage(for: packet, itemID: item.itemID)
            }
        case let packet as PACKET_ZC_ITEMIDENTIFY_LIST:
            let indices = packet.indices.map(Int.init)
            if indices.isEmpty {
                windowManager.close(.itemIdentify)
            } else {
                windowManager.open(.itemIdentify(indices))
            }
        case let packet as PACKET_ZC_ACK_ITEMIDENTIFY:
            inventory.update(from: packet)
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_ITEMCOMPOSITION_LIST:
            let cardIndex = pendingCompositionCardIndex
            pendingCompositionCardIndex = nil
            let equipIndices = packet.indices.map(Int.init)
            if let cardIndex, !equipIndices.isEmpty {
                let itemComposition = ItemComposition(cardIndex: cardIndex, equipIndices: equipIndices)
                windowManager.open(.itemComposition(itemComposition))
            } else {
                windowManager.close(.itemComposition)
            }
        case let packet as PACKET_ZC_ACK_ITEMCOMPOSITION:
            inventory.update(from: packet)
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_REPAIRITEMLIST:
            let items = packet.items.map(RepairItem.init(from:))
            if items.isEmpty {
                windowManager.close(.itemRepair)
            } else {
                windowManager.open(.itemRepair(items))
            }
        case let packet as PACKET_ZC_ACK_ITEMREPAIR:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_NOTIFY_WEAPONITEMLIST:
            let items = packet.items.map(WeaponRefineItem.init(from:))
            if items.isEmpty {
                windowManager.close(.weaponRefine)
            } else {
                windowManager.open(.weaponRefine(items))
            }
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_ACK_WEAPONREFINE:
            messageCenter.addMessage(for: packet)
        case _ as PACKET_ZC_OPEN_REFINING_UI:
            windowManager.open(.itemRefinement)
        case let packet as PACKET_ZC_REFINING_MATERIAL_LIST:
            guard windowManager.isOpen(.itemRefinement) else {
                break
            }
            if let item = inventory.items[Int(packet.itemIndex)],
               let refinement = ItemRefinement(from: packet, item: item) {
                windowManager.open(.itemRefinementProcess(refinement))
            } else {
                messageCenter.addItemRefinementUnavailableMessage()
            }
        case let packet as PACKET_ZC_ACK_ITEMREFINING:
            inventory.update(from: packet)
            if case .itemRefinementProcess(let itemRefinement) = windowManager.window(for: .itemRefinementProcess) {
                itemRefinement.update(from: packet)
            }
            if packet.result == 1 {
                windowManager.close(.itemRefinementProcess)
            }
            messageCenter.addMessage(for: packet)
            switch packet.result {
            case 0:
                mapScene?.onEffectSpawned(effectID: .ef_refineok, objectID: account.accountID)
            case 1, 2, 3:
                mapScene?.onEffectSpawned(effectID: .ef_refinefail, objectID: account.accountID)
            default:
                break
            }
        case let packet as PACKET_ZC_MAKINGARROW_LIST:
            let list = ItemMakingList(from: packet)
            windowManager.open(.itemMaking(list))
        case let packet as PACKET_ZC_MAKINGITEM_LIST:
            let list = ItemMakingList(from: packet)
            windowManager.open(.itemMaking(list))
        case let packet as PACKET_ZC_MAKABLEITEMLIST:
            let list = ItemMakingList(from: packet)
            if list.itemIDs.isEmpty {
                windowManager.close(.itemMaking)
            } else {
                windowManager.open(.itemMaking(list))
            }
            windowManager.close(.itemMakingProcess)
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_ACK_REQMAKINGITEM:
            messageCenter.addMessage(for: packet)
            let effectID: EffectID? = switch packet.result {
            case 0: .ef_refineok
            case 1: .ef_refinefail
            case 2: .ef_pharmacy_ok
            case 3: .ef_pharmacy_fail
            case 4: .ef_run_make_ok
            case 5: .ef_run_make_failure
            case 6: .ef_miresult_make_ok
            case 7: .ef_miresult_make_fail
            default: nil
            }
            if let effectID {
                mapScene?.onEffectSpawned(effectID: effectID, objectID: account.accountID)
            }
        case let packet as PACKET_ZC_MERGE_ITEM_OPEN:
            let indices = packet.items.map({ Int($0.index) })
            if indices.isEmpty {
                windowManager.close(.itemMerge)
            } else {
                windowManager.open(.itemMerge(indices))
            }
        case let packet as PACKET_ZC_ACK_MERGE_ITEM:
            windowManager.close(.itemMerge)
            inventory.update(from: packet)
            messageCenter.addMessage(for: packet)

        // Storage
        case let packet as PACKET_ZC_NOTIFY_STOREITEM_COUNTINFO:
            if case .storage(let storage) = windowManager.window(for: .storage) {
                storage.update(from: packet)
            }
        case let packet as PACKET_ZC_ADD_ITEM_TO_STORE:
            if case .storage(let storage) = windowManager.window(for: .storage) {
                storage.update(from: packet)
            }
        case let packet as PACKET_ZC_DELETE_ITEM_FROM_STORE:
            if case .storage(let storage) = windowManager.window(for: .storage) {
                storage.update(from: packet)
            }
        case _ as PACKET_ZC_CLOSE_STORE:
            windowManager.close(.storage)

        // Cart
        case _ as PACKET_ZC_NOTIFY_CARTITEM_COUNTINFO:
            break

        // Action
        case let packet as PACKET_ZC_NOTIFY_PLAYERMOVE:
            let moveData = MoveData(from: packet.moveData)
            mapScene?.onPlayerMoved(
                startTime: serverClock.time(forServerTick: packet.moveStartTime),
                startPosition: moveData.startPosition,
                endPosition: moveData.endPosition
            )
        case let packet as packet_spawn_unit:
            let object = MapObject(from: packet)
            let posDir = PosDir(from: packet.PosDir)
            let direction = Direction(rawValue: posDir.direction) ?? .north
            let headDirection = HeadDirection(rawValue: Int(packet.headDir)) ?? .lookForward
            logger.info("Object \(object.objectID) spawned at \(posDir.position) direction: \(direction.rawValue)")
            mapScene?.onMapObjectSpawned(object: object, position: posDir.position, direction: direction, headDirection: headDirection)
        case let packet as packet_idle_unit:
            let object = MapObject(from: packet)
            let posDir = PosDir(from: packet.PosDir)
            let direction = Direction(rawValue: posDir.direction) ?? .north
            let headDirection = HeadDirection(rawValue: Int(packet.headDir)) ?? .lookForward
            logger.info("Object \(object.objectID) spawned at \(posDir.position) direction: \(direction.rawValue)")
            mapScene?.onMapObjectSpawned(object: object, position: posDir.position, direction: direction, headDirection: headDirection)
        case let packet as packet_unit_walking:
            let object = MapObject(from: packet)
            let moveData = MoveData(from: packet.MoveData)
            logger.info("Object \(object.objectID) moved from \(moveData.startPosition) to \(moveData.endPosition)")
            mapScene?.onMapObjectMoved(
                object: object,
                startTime: serverClock.time(forServerTick: packet.moveStartTime),
                startPosition: moveData.startPosition,
                endPosition: moveData.endPosition
            )
        case let packet as PACKET_ZC_STOPMOVE:
            let objectID = packet.AID
            let position = SIMD2(x: Int(packet.xPos), y: Int(packet.yPos))
            logger.info("Object \(objectID) stopped at \(position)")
            mapScene?.onMapObjectStopped(objectID: objectID, position: position)
        case let packet as PACKET_ZC_NOTIFY_VANISH:
            let objectID = packet.gid
            let type = UnitClearType(rawValue: Int(packet.type)) ?? .outsight
            logger.info("Object \(objectID) vanished (type: \(packet.type))")
            mapScene?.onMapObjectVanished(objectID: objectID, type: type)
        case let packet as PACKET_ZC_CHANGE_DIRECTION:
            let direction = Direction(rawValue: Int(packet.dir)) ?? .north
            let headDirection = HeadDirection(rawValue: Int(packet.headDir)) ?? .lookForward
            mapScene?.onMapObjectDirectionChanged(objectID: packet.srcId, direction: direction, headDirection: headDirection)
        case let packet as PACKET_ZC_NOTIFY_ACT:
            let objectAction = MapObjectAction(from: packet)
            mapScene?.onMapObjectActionPerformed(objectAction: objectAction)
            messageCenter.addMessage(for: objectAction, account: account)
        case let packet as PACKET_ZC_ATTACK_FAILURE_FOR_DISTANCE:
            mapScene?.onPlayerTooFarToAttack(targetID: packet.targetAID)
        case let packet as PACKET_ZC_ACTION_FAILURE:
            messageCenter.addMessage(for: packet, jobID: JobID(rawValue: character.job))

        // Skill
        case let packet as PACKET_ZC_SKILLINFO_LIST:
            skillList.replace(from: packet)
        case let packet as PACKET_ZC_SKILLINFO_UPDATE:
            skillList.update(from: packet)
        case let packet as PACKET_ZC_SKILLINFO_UPDATE2:
            skillList.update(from: packet)
        case let packet as PACKET_ZC_ADD_SKILL:
            skillList.add(from: packet)
        case let packet as PACKET_ZC_SKILLINFO_DELETE:
            skillList.delete(from: packet)
        case let packet as PACKET_ZC_SKILL_POSTDELAY:
            let currentTime = CACurrentMediaTime()
            let cooldown = SkillCooldown(from: packet, startTime: currentTime)
            setSkillCooldown(cooldown)
        case let packet as PACKET_ZC_USESKILL_ACK:
            if let skillID = SkillID(rawValue: Int(packet.skillId)) {
                let element = Element(rawValue: Int(packet.element)) ?? .neutral
                let targetObjectID = packet.dstId != 0 ? packet.dstId : nil
                let gridPosition = SIMD2(Int(packet.x), Int(packet.y))
                mapScene?.onMapObjectSkillCast(
                    skillID: skillID,
                    sourceObjectID: packet.srcId,
                    targetObjectID: targetObjectID,
                    gridPosition: gridPosition,
                    element: element,
                    castTime: TimeInterval(packet.delayTime) / 1000
                )
            }
        case let packet as PACKET_ZC_WARPLIST:
            windowManager.open(.warpList(WarpList(from: packet)))
        case let packet as PACKET_ZC_ACK_REMEMBER_WARPPOINT:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_AUTORUN_SKILL:
            var skill = SkillInfo()
            skill.skillID = Int(packet.skill_id)
            skill.flag = Int(packet.skill_type)
            skill.level = Int(packet.skill_lv)
            skill.spCost = Int(packet.skill_sp)
            skill.attackRange = Int(packet.skill_range)
            mapScene?.useSkill(skill, level: skill.level)
        case let packet as PACKET_ZC_DISPEL:
            mapScene?.onMapObjectSkillCastCancelled(sourceObjectID: packet.gid)
        case let packet as PACKET_ZC_ACK_TOUSESKILL:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_USE_SKILL:
            if let skillID = SkillID(rawValue: Int(packet.SKID)) {
                mapScene?.onMapObjectSkillUsed(
                    skillID: skillID,
                    level: Int(packet.level),
                    sourceObjectID: packet.srcAID,
                    targetObjectID: packet.targetAID,
                    isSuccess: packet.result == 1
                )
            }
        case let packet as PACKET_ZC_NOTIFY_SKILL:
            let objectSkill = MapObjectSkill(from: packet)
            mapScene?.onMapObjectSkillPerformed(objectSkill: objectSkill)
        case let packet as PACKET_ZC_NOTIFY_GROUNDSKILL:
            if let skillID = SkillID(rawValue: Int(packet.SKID)) {
                let position = SIMD2(Int(packet.xPos), Int(packet.yPos))
                mapScene?.onGroundSkillCast(
                    skillID: skillID,
                    level: Int(packet.level),
                    sourceObjectID: packet.AID,
                    position: position
                )
            }
        case let packet as packet_skill_entry:
            let position = SIMD2(Int(packet.xPos), Int(packet.yPos))
            mapScene?.onSkillUnitEntered(
                objectID: packet.AID,
                creatorObjectID: packet.creatorAID,
                rawUnitID: Int(packet.job),
                gridPosition: position,
                range: Int(packet.RadiusRange),
                level: Int(packet.level),
                isVisible: packet.isVisible != 0
            )
        case let packet as PACKET_ZC_SKILL_DISAPPEAR:
            mapScene?.onSkillUnitDisappeared(objectID: packet.GID)
        case let packet as PACKET_ZC_SKILL_UPDATE:
            mapScene?.onSkillUnitUpdated(objectID: packet.GID)
        case let packet as PACKET_ZC_MSG_SKILL:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_SKILLMSG:
            messageCenter.addMessage(for: packet)

        // Shortcut
        case let packet as PACKET_ZC_SHORTCUT_KEY_LIST:
            shortcutList.update(from: packet)

        // Chat
        case let packet as PACKET_ZC_NOTIFY_CHAT:
            let message = ChatMessage(from: packet)
            messageCenter.add(message)
            mapScene?.onMapObjectChat(objectID: packet.GID, message: packet.Message)
        case let packet as PACKET_ZC_WHISPER:
            let message = ChatMessage(from: packet)
            messageCenter.add(message)
        case let packet as PACKET_ZC_NOTIFY_PLAYERCHAT:
            let message = ChatMessage(from: packet)
            messageCenter.add(message)
            mapScene?.onMapObjectChat(objectID: account.accountID, message: packet.Message)
        case let packet as PACKET_ZC_NPC_CHAT:
            let message = ChatMessage(from: packet)
            messageCenter.add(message)
            let color = packet.color != 0 ? MessageCenter.MessageColor(bgr: packet.color) : nil
            mapScene?.onMapObjectChat(objectID: packet.accountID, message: packet.message, color: color)
        case let packet as PACKET_ZC_SHOWSCRIPT:
            mapScene?.onMapObjectChat(objectID: packet.accountID, message: packet.message)
        case let packet as PACKET_ZC_EMOTION:
            mapScene?.onMapObjectEmotion(objectID: UInt32(bitPattern: packet.GID), emotionID: Int(packet.type))
        case let packet as PACKET_ZC_NOTIFY_CHAT_PARTY:
            let message = ChatMessage(from: packet)
            messageCenter.add(message)
            mapScene?.onMapObjectChat(objectID: UInt32(packet.AID), message: packet.chatMsg)
        case let packet as PACKET_ZC_GUILD_CHAT:
            let message = ChatMessage(from: packet)
            messageCenter.add(message)
        case let packet as PACKET_ZC_NOTIFY_CLAN_CHAT:
            let message = ChatMessage(from: packet)
            messageCenter.add(message)
        case let packet as PACKET_ZC_MSG:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_MSG_VALUE:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_MSG_COLOR:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_FORMATSTRING_MSG:
            messageCenter.addMessage(for: packet)

        // Broadcast
        case let packet as PACKET_ZC_BROADCAST:
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_BROADCAST2:
            messageCenter.addMessage(for: packet)

        // NPC Dialog
        case let packet as PACKET_ZC_SAY_DIALOG:
            if dialog?.npcID == packet.NpcID {
                dialog?.update(from: packet)
            } else {
                dialog = NPCDialog(from: packet)
            }
        case let packet as PACKET_ZC_WAIT_DIALOG:
            if dialog?.npcID == packet.NpcID {
                dialog?.update(from: packet)
            } else {
                dialog = NPCDialog(from: packet)
            }
        case let packet as PACKET_ZC_CLOSE_DIALOG:
            if dialog?.npcID == packet.npcId, dialog?.hasMessage == true {
                dialog?.update(from: packet)
            } else {
                dialog = nil
            }
        case let packet as PACKET_ZC_CLEAR_DIALOG:
            if dialog?.npcID == packet.GID {
                dialog = nil
            }
        case let packet as PACKET_ZC_MENU_LIST:
            if dialog?.npcID == packet.npcId {
                dialog?.update(from: packet)
            } else {
                dialog = NPCDialog(from: packet)
            }
        case let packet as PACKET_ZC_OPEN_EDITDLG:
            if dialog?.npcID == packet.npcId {
                dialog?.update(from: packet)
            } else {
                dialog = NPCDialog(from: packet)
            }
        case let packet as PACKET_ZC_OPEN_EDITDLGSTR:
            if dialog?.npcID == packet.npcId {
                dialog?.update(from: packet)
            } else {
                dialog = NPCDialog(from: packet)
            }
        case let packet as PACKET_ZC_DIALOG_TEXT_ALIGN:
            dialog?.update(from: packet)
        case let packet as PACKET_ZC_SHOW_IMAGE:
            if packet.type == 255 {
                illustration = nil
            } else if let illustration = NPCIllustration(from: packet) {
                self.illustration = illustration
            }
        case let packet as PACKET_ZC_READ_BOOK:
            windowManager.open(.book(Book(from: packet)))
        case _ as PACKET_ZC_COMPASS:
            break

        // NPC Shop
        case let packet as PACKET_ZC_SELECT_DEALTYPE:
            windowManager.open(.npcShopDealType(packet.npcId))
        case let packet as PACKET_ZC_PC_PURCHASE_ITEMLIST:
            windowManager.open(.npcShop(NPCShop(from: packet)))
        case let packet as PACKET_ZC_PC_SELL_ITEMLIST:
            windowManager.open(.npcShop(NPCShop(from: packet)))
        case let packet as PACKET_ZC_PC_PURCHASE_RESULT:
            windowManager.close(.npcShop)
            illustration = nil
            messageCenter.addMessage(for: packet)
        case let packet as PACKET_ZC_PC_SELL_RESULT:
            windowManager.close(.npcShop)
            illustration = nil
            messageCenter.addMessage(for: packet)

        // Other
        case _ as PACKET_ZC_ALL_ACH_LIST:
            break
        case _ as PACKET_ZC_ACH_UPDATE:
            break
        case _ as PACKET_ZC_FRIENDS_LIST:
            break
        case _ as PACKET_ZC_PARTY_CONFIG:
            break
        case _ as PACKET_ZC_REPUTE_INFO:
            break

        default:
            break
        }
    }

    // MARK: - Map

    func notifyMapLoaded() {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_NOTIFY_ACTORINIT()
        mapClient.sendPacket(packet)

        startKeepalive()
    }

    func resurrectInPlace() {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_STANDING_RESURRECTION()
        mapClient.sendPacket(packet)
    }

    func returnToLastSavePoint() {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_RESTART(type: 0)
        mapClient.sendPacket(packet)
    }

    func returnToCharacterSelect() {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_RESTART(type: 1)
        mapClient.sendPacket(packet)
    }

    func requestExit() {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_DISCONNECT()
        mapClient.sendPacket(packet)
    }

    // MARK: - Status

    // The official client gates status-up requests with `waitingReqStatusAck` until ack arrives; omitted here.
    func incrementStatusProperty(_ sp: StatusProperty, by amount: Int) {
        guard let mapClient else {
            return
        }

        switch sp {
        case .str, .agi, .vit, .int, .dex, .luk:
            let packet = PacketFactory.CZ_STATUS_CHANGE(property: sp, amount: amount)
            mapClient.sendPacket(packet)
        case .pow, .sta, .wis, .spl, .con, .crt:
            let packet = PacketFactory.CZ_ADVANCED_STATUS_CHANGE(property: sp, amount: amount)
            mapClient.sendPacket(packet)
        default:
            break
        }
    }

    /// A status which is already active keeps its place in the list.
    func setStatusChange(_ statusChange: StatusChange) {
        if let index = statusChanges.firstIndex(where: { $0.statusID == statusChange.statusID }) {
            statusChanges[index] = statusChange
        } else {
            statusChanges.append(statusChange)
        }
    }

    func removeStatusChange(statusID: Int) {
        statusChanges.removeAll(where: { $0.statusID == statusID })
    }

    // MARK: - Item

    func pickUpItem(objectID: GameObjectID) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_ITEM_PICKUP(objectID: objectID)
        mapClient.sendPacket(packet)
    }

    // The official client gates item use with `waitingUseItemAck` until ack arrives; omitted here.
    func useItem(at index: Int) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_USE_ITEM(index: index, accountID: account.accountID)
        mapClient.sendPacket(packet)
    }

    // The official client gates item throw with `waitingItemThrowAck` until ack arrives; omitted here.
    func throwItem(at index: Int, amount: Int) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_ITEM_THROW(index: index, amount: amount)
        mapClient.sendPacket(packet)
    }

    func equipItem(at index: Int, location: EquipPositions) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_WEAR_EQUIP(index: index, location: location)
        mapClient.sendPacket(packet)
    }

    func unequipItem(at index: Int) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_TAKEOFF_EQUIP(index: index)
        mapClient.sendPacket(packet)
    }

    func unequipAllItems() {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_TAKEOFF_EQUIP_ALL()
        mapClient.sendPacket(packet)
    }

    func addSwapEquipItem(at index: Int, location: EquipPositions) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_ADD_SWAP_EQUIPITEM(index: index, location: location)
        mapClient.sendPacket(packet)
    }

    func removeSwapEquipItem(at index: Int) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_REMOVE_SWAP_EQUIPITEM(index: index)
        mapClient.sendPacket(packet)
    }

    func swapAllEquipItems() {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_DO_SWAP_EQUIPITEM()
        mapClient.sendPacket(packet)
    }

    func swapEquipItem(at index: Int) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_SWAP_EQUIPITEM_1_ON_1(index: index)
        mapClient.sendPacket(packet)
    }

    func identifyItem(at index: Int) {
        guard let mapClient else {
            return
        }

        windowManager.close(.itemIdentify)

        let packet = PacketFactory.CZ_REQ_ITEMIDENTIFY(index: UInt16(index))
        mapClient.sendPacket(packet)
    }

    func cancelItemIdentify() {
        guard let mapClient else {
            return
        }

        windowManager.close(.itemIdentify)

        let packet = PacketFactory.CZ_REQ_ITEMIDENTIFY(index: UInt16(bitPattern: -1))
        mapClient.sendPacket(packet)
    }

    func requestItemCompositionList(forCardAt cardIndex: Int) {
        guard let mapClient else {
            return
        }

        pendingCompositionCardIndex = cardIndex

        let packet = PacketFactory.CZ_REQ_ITEMCOMPOSITION_LIST(cardIndex: cardIndex)
        mapClient.sendPacket(packet)
    }

    func composeItem(cardIndex: Int, equipIndex: Int) {
        guard let mapClient else {
            return
        }

        windowManager.close(.itemComposition)
        pendingCompositionCardIndex = nil

        let packet = PacketFactory.CZ_REQ_ITEMCOMPOSITION(cardIndex: UInt16(cardIndex), equipIndex: UInt16(equipIndex))
        mapClient.sendPacket(packet)
    }

    func cancelItemComposition() {
        guard let mapClient else {
            return
        }

        windowManager.close(.itemComposition)
        pendingCompositionCardIndex = nil

        let packet = PacketFactory.CZ_REQ_ITEMCOMPOSITION(
            cardIndex: UInt16(bitPattern: -1),
            equipIndex: UInt16(bitPattern: -1)
        )
        mapClient.sendPacket(packet)
    }

    func repairItem(_ item: RepairItem) {
        guard let mapClient else {
            return
        }

        windowManager.close(.itemRepair)

        let packet = PacketFactory.CZ_REQ_ITEMREPAIR(item: item)
        mapClient.sendPacket(packet)
    }

    func cancelItemRepair() {
        guard let mapClient else {
            return
        }

        windowManager.close(.itemRepair)

        let packet = PacketFactory.CZ_REQ_ITEMREPAIR(item: RepairItem(index: -1))
        mapClient.sendPacket(packet)
    }

    func refineWeapon(at index: Int) {
        guard let mapClient else {
            return
        }

        windowManager.close(.weaponRefine)

        let packet = PacketFactory.CZ_REQ_WEAPONREFINE(index: UInt32(index))
        mapClient.sendPacket(packet)
    }

    func cancelWeaponRefine() {
        guard let mapClient else {
            return
        }

        windowManager.close(.weaponRefine)

        let packet = PacketFactory.CZ_REQ_WEAPONREFINE(index: UInt32(bitPattern: -1))
        mapClient.sendPacket(packet)
    }

    func selectItemForRefinement(at index: Int) {
        guard let mapClient, windowManager.isOpen(.itemRefinement) else {
            return
        }

        let packet = PacketFactory.CZ_REFINING_SELECT_ITEM(index: index)
        mapClient.sendPacket(packet)
    }

    func refineItem(at index: Int, materialItemID: Int, useBlacksmithBlessing: Bool) {
        guard let mapClient,
              case .itemRefinementProcess(let itemRefinement) = windowManager.window(for: .itemRefinementProcess),
              !itemRefinement.isRequestPending else {
            return
        }

        itemRefinement.beginRequest()

        let packet = PacketFactory.CZ_REQ_REFINING(
            index: index,
            itemID: materialItemID,
            useBlacksmithBlessing: useBlacksmithBlessing
        )
        mapClient.sendPacket(packet)
    }

    func closeItemRefinementProcess() {
        guard case .itemRefinementProcess(let itemRefinement) = windowManager.window(for: .itemRefinementProcess),
              !itemRefinement.isRequestPending else {
            return
        }

        windowManager.close(.itemRefinementProcess)
    }

    func closeItemRefinement() {
        guard let mapClient, windowManager.isOpen(.itemRefinement) else {
            return
        }

        windowManager.close(.itemRefinementProcess)
        windowManager.close(.itemRefinement)

        let packet = PacketFactory.CZ_CLOSE_REFINING_UI()
        mapClient.sendPacket(packet)
    }

    func makeItem(itemID: Int) {
        guard let mapClient, case .itemMaking(let itemMakingList) = windowManager.close(.itemMaking) else {
            return
        }

        switch itemMakingList.kind {
        case .arrow:
            let packet = PacketFactory.CZ_REQ_MAKINGARROW(itemID: UInt32(itemID))
            mapClient.sendPacket(packet)
        case .item(let type):
            let packet = PacketFactory.CZ_REQ_MAKINGITEM(type: Int16(type), itemID: UInt32(itemID))
            mapClient.sendPacket(packet)
        case .makable:
            if JobID(rawValue: character.job)?.skipsItemMakingProcessWindow == true {
                let packet = PacketFactory.CZ_REQMAKINGITEM(itemID: UInt32(itemID))
                mapClient.sendPacket(packet)
            } else {
                windowManager.open(.itemMakingProcess(itemID))
            }
        }
    }

    func cancelItemMaking() {
        guard let mapClient, case .itemMaking(let itemMakingList) = windowManager.close(.itemMaking) else {
            return
        }

        switch itemMakingList.kind {
        case .arrow:
            let packet = PacketFactory.CZ_REQ_MAKINGARROW(itemID: UInt32(bitPattern: -1))
            mapClient.sendPacket(packet)
        case .item(let type):
            let packet = PacketFactory.CZ_REQ_MAKINGITEM(type: Int16(type), itemID: UInt32(bitPattern: -1))
            mapClient.sendPacket(packet)
        case .makable:
            let packet = PacketFactory.CZ_REQMAKINGITEM(itemID: 0)
            mapClient.sendPacket(packet)
        }
    }

    func confirmItemMakingProcess(materials: [Int]) {
        guard let mapClient, case .itemMakingProcess(let itemID) = windowManager.close(.itemMakingProcess) else {
            return
        }

        let packet = PacketFactory.CZ_REQMAKINGITEM(itemID: UInt32(itemID), materials: materials.map(UInt32.init))
        mapClient.sendPacket(packet)
    }

    func cancelItemMakingProcess() {
        guard let mapClient, windowManager.close(.itemMakingProcess) != nil else {
            return
        }

        let packet = PacketFactory.CZ_REQMAKINGITEM(itemID: 0)
        mapClient.sendPacket(packet)
    }

    func mergeItems(at indices: [Int]) {
        guard let mapClient else {
            return
        }

        guard indices.count >= 2 else {
            messageCenter.addItemMergeSelectionErrorMessage()
            return
        }

        let packet = PacketFactory.CZ_REQ_MERGE_ITEM(indices: indices)
        mapClient.sendPacket(packet)
    }

    func cancelItemMerge() {
        windowManager.close(.itemMerge)
    }

    // MARK: - Storage

    func moveItemToStorage(index: Int, amount: Int) {
        guard let mapClient, windowManager.isOpen(.storage) else {
            return
        }

        let packet = PacketFactory.CZ_MOVE_ITEM_FROM_BODY_TO_STORE(index: index, amount: amount)
        mapClient.sendPacket(packet)
    }

    func moveItemFromStorage(index: Int, amount: Int) {
        guard let mapClient, windowManager.isOpen(.storage) else {
            return
        }

        let packet = PacketFactory.CZ_MOVE_ITEM_FROM_STORE_TO_BODY(index: index, amount: amount)
        mapClient.sendPacket(packet)
    }

    func closeStorage() {
        guard let mapClient else {
            return
        }

        windowManager.close(.storage)

        let packet = PacketFactory.CZ_CLOSE_STORE()
        mapClient.sendPacket(packet)
    }

    // MARK: - Cart

    // MARK: - Action

    /// Request move to position.
    ///
    /// Send ``PACKET_CZ_REQUEST_MOVE``
    func requestMove(to position: SIMD2<Int>) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQUEST_MOVE(position: position)
        mapClient.sendPacket(packet)
    }

    /// Request action on target.
    ///
    /// Send ``PACKET_CZ_REQUEST_ACT``
    func requestAction(_ actionType: DamageType, onTarget targetID: GameObjectID = 0) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQUEST_ACT(targetID: targetID, actionType: actionType)
        mapClient.sendPacket(packet)
    }

    /// Change direction.
    ///
    /// Send ``PACKET_CZ_CHANGE_DIRECTION``
    ///
    /// Receive ``PACKET_ZC_CHANGE_DIRECTION``
    func changeDirection(direction: Direction, headDirection: HeadDirection) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_CHANGE_DIRECTION(
            headDirection: UInt16(headDirection.rawValue),
            direction: UInt8(direction.rawValue)
        )
        mapClient.sendPacket(packet)
    }

    // MARK: - Skill

    func upgradeSkillLevel(skillID: Int) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_UPGRADE_SKILLLEVEL(skillID: skillID)
        mapClient.sendPacket(packet)
    }

    func useSkill(skillID: Int, level: Int, onTarget targetID: GameObjectID) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_USE_SKILL(
            skillID: skillID,
            selectedLevel: max(level, 1),
            targetID: targetID
        )
        mapClient.sendPacket(packet)
    }

    func useSkill(skillID: Int, level: Int, toGround position: SIMD2<Int>) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_USE_SKILL_TOGROUND(
            skillID: skillID,
            selectedLevel: max(level, 1),
            position: position
        )
        mapClient.sendPacket(packet)
    }

    func setSkillCooldown(_ cooldown: SkillCooldown) {
        if let current = skillCooldowns[cooldown.skillID], current.endTime >= cooldown.endTime {
            return
        }
        skillCooldowns[cooldown.skillID] = cooldown
    }

    /// Puts every skill in the shortcut list on cooldown, such as after a skill with a cast delay.
    func setGlobalSkillCooldown(startTime: TimeInterval, duration: TimeInterval) {
        for shortcut in shortcutList.rows.joined() {
            if case .skill(let skillID, _) = shortcut {
                let cooldown = SkillCooldown(skillID: skillID, startTime: startTime, duration: duration)
                setSkillCooldown(cooldown)
            }
        }
    }

    func selectWarpPoint(mapName: String) {
        guard let mapClient, case .warpList(let warpList) = windowManager.close(.warpList) else {
            return
        }

        let packet = PacketFactory.CZ_SELECT_WARPPOINT(skillID: warpList.skillID, mapName: mapName)
        mapClient.sendPacket(packet)
    }

    func cancelWarpPoint() {
        selectWarpPoint(mapName: "cancel")
    }

    // MARK: - Shortcut

    func useShortcut(_ shortcut: Shortcut) {
        switch shortcut {
        case .empty:
            break
        case .item(let itemID):
            if let item = inventory.items.values.first(where: { $0.itemID == itemID }) {
                useItem(at: item.index)
            }
        case .skill(let skillID, let level):
            if let skill = skillList.skills[skillID] {
                mapScene?.useSkill(skill, level: level)
            }
        }
    }

    func setShortcut(_ shortcut: Shortcut, atRow row: Int, column: Int) {
        guard let mapClient else {
            return
        }

        var shortcutList = self.shortcutList
        shortcutList.setShortcut(shortcut, atRow: row, column: column)

        for change in shortcutList.changes(from: self.shortcutList) {
            let packet = PacketFactory.CZ_SHORTCUT_KEY_CHANGE2(change: change)
            mapClient.sendPacket(packet)
        }

        self.shortcutList = shortcutList
    }

    func removeShortcut(atRow row: Int, column: Int) {
        setShortcut(.empty, atRow: row, column: column)
    }

    func moveShortcut(
        _ shortcut: Shortcut,
        fromRow sourceRow: Int,
        column sourceColumn: Int,
        toRow targetRow: Int,
        column targetColumn: Int
    ) {
        guard let mapClient,
              shortcutList.rows[sourceRow][sourceColumn] == shortcut else {
            return
        }

        var shortcutList = self.shortcutList
        shortcutList.setShortcut(.empty, atRow: sourceRow, column: sourceColumn)
        shortcutList.setShortcut(shortcut, atRow: targetRow, column: targetColumn)

        for change in shortcutList.changes(from: self.shortcutList) {
            let packet = PacketFactory.CZ_SHORTCUT_KEY_CHANGE2(change: change)
            mapClient.sendPacket(packet)
        }

        self.shortcutList = shortcutList
    }

    func setShortcutRowShift(_ rowShift: Int) {
        guard let mapClient else {
            return
        }

        shortcutList.rowShift = rowShift

        let packet = PacketFactory.CZ_SHORTCUTKEYBAR_ROTATE2(rowShift: rowShift)
        mapClient.sendPacket(packet)
    }

    /// An item which is no longer in the inventory is dimmed, and cannot be used.
    func isShortcutAvailable(_ shortcut: Shortcut) -> Bool {
        switch shortcut {
        case .empty, .skill:
            true
        case .item(let itemID):
            inventory.items.values.contains(where: { $0.itemID == itemID })
        }
    }

    /// The number shown beside the icon: how many of an item are left, or the level a skill is used at.
    func shortcutLabel(_ shortcut: Shortcut) -> String? {
        switch shortcut {
        case .empty:
            nil
        case .item(let itemID):
            inventory.items.values.first(where: { $0.itemID == itemID }).map({ "\($0.amount)" })
        case .skill(_, let level):
            "\(level)"
        }
    }

    func skillCooldown(for shortcut: Shortcut) -> SkillCooldown? {
        switch shortcut {
        case .empty, .item:
            nil
        case .skill(let skillID, _):
            skillCooldowns[skillID]
        }
    }

    // MARK: - Chat

    func sendMessage(_ message: String) {
        guard let mapClient else {
            return
        }

        if message.hasPrefix("%") {
//            PACKET_CZ_REQUEST_CHAT_PARTY
        } else if message.hasPrefix("$") {
//            PACKET_CZ_GUILD_CHAT
        } else if message.hasPrefix("/cl") {
//            PACKET_CZ_CLAN_CHAT
        } else if message.hasPrefix("/") {
            performSlashCommand(message)
        } else {
            let packet = PacketFactory.CZ_REQUEST_CHAT(message: "\(character.name) : \(message)")
            mapClient.sendPacket(packet)
        }
    }

    func sendEmotion(_ emotionID: Int) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_REQ_EMOTION(emotionID: emotionID)
        mapClient.sendPacket(packet)
    }

    private func performSlashCommand(_ message: String) {
        if let slashCommand = SlashCommand(message: message) {
            switch slashCommand {
            case .where:
                if let mapScene {
                    let mapName = mapScene.mapName.replacingOccurrences(of: ".rsw", with: "")
                    let localizedMapName = context.mapInfoTable.localizedMapName(forMapName: mapName) ?? mapName
                    messageCenter.addLocationMessage(mapName: mapName, localizedMapName: localizedMapName, position: mapScene.world.player.gridPosition)
                }
            case .sit, .stand:
                mapScene?.toggleSit()
            case .help:
                messageCenter.addSlashCommandHelpMessages()
            }
        } else if let emotionID = mapScene?.emotionList?.emotionID(forSlashCommand: message, messageStringTable: context.messageStringTable) {
            sendEmotion(emotionID)
        } else {
            messageCenter.addUnknownSlashCommandMessage()
        }
    }

    // MARK: - NPC Dialog

    func talkToNPC(npcID: GameObjectID) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_CONTACTNPC(npcID: npcID)
        mapClient.sendPacket(packet)
    }

    func requestNextMessage() {
        guard let mapClient, let npcID = dialog?.npcID else {
            return
        }

        let packet = PacketFactory.CZ_REQ_NEXT_SCRIPT(npcID: npcID)
        mapClient.sendPacket(packet)

        dialog?.setNeedsClearMessage()
        dialog?.clearAction()
    }

    func closeDialog() {
        guard let mapClient, let npcID = dialog?.npcID else {
            return
        }

        dialog = nil

        let packet = PacketFactory.CZ_CLOSE_DIALOG(npcID: npcID)
        mapClient.sendPacket(packet)
    }

    func selectMenu(_ select: UInt8) {
        guard let mapClient, let dialog else {
            return
        }

        if dialog.hasMessage {
            self.dialog?.clearMenu()
        } else {
            self.dialog = nil
        }

        let packet = PacketFactory.CZ_CHOOSE_MENU(npcID: dialog.npcID, select: select)
        mapClient.sendPacket(packet)
    }

    func cancelMenu() {
        guard let mapClient, let npcID = dialog?.npcID else {
            return
        }

        dialog = nil
        illustration = nil

        let packet = PacketFactory.CZ_CHOOSE_MENU(npcID: npcID, select: 255)
        mapClient.sendPacket(packet)
    }

    func confirmInput(_ value: Int32) {
        guard let mapClient, let dialog else {
            return
        }

        if dialog.hasMessage {
            self.dialog?.clearInput()
        } else {
            self.dialog = nil
        }

        let packet = PacketFactory.CZ_INPUT_EDITDLG(npcID: dialog.npcID, value: value)
        mapClient.sendPacket(packet)
    }

    func confirmInput(_ value: String) {
        guard let mapClient, let dialog else {
            return
        }

        if dialog.hasMessage {
            self.dialog?.clearInput()
        } else {
            self.dialog = nil
        }

        let packet = PacketFactory.CZ_INPUT_EDITDLGSTR(npcID: dialog.npcID, value: value)
        mapClient.sendPacket(packet)
    }

    func closeIllustration() {
        illustration = nil
    }

    func closeBook() {
        windowManager.close(.book)
    }

    // MARK: - NPC Shop

    func selectDealType(_ dealType: NPCShopDealType) {
        guard let mapClient, case .npcShopDealType(let npcID) = windowManager.close(.npcShopDealType) else {
            return
        }

        let packet = PacketFactory.CZ_ACK_SELECT_DEALTYPE(npcID: npcID, dealType: dealType)
        mapClient.sendPacket(packet)
    }

    func cancelDealSelection() {
        windowManager.close(.npcShopDealType)
        illustration = nil
    }

    func purchaseItems(_ purchases: [NPCShopPurchase]) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_PC_PURCHASE_ITEMLIST(purchases: purchases)
        mapClient.sendPacket(packet)
    }

    func sellItems(_ sales: [NPCShopSale]) {
        guard let mapClient else {
            return
        }

        let packet = PacketFactory.CZ_PC_SELL_ITEMLIST(sales: sales)
        mapClient.sendPacket(packet)
    }

    func closeNPCShop() {
        guard let mapClient else {
            return
        }

        windowManager.close(.npcShop)
        illustration = nil

        let packet = PacketFactory.CZ_NPC_TRADE_QUIT()
        mapClient.sendPacket(packet)
    }

    // MARK: - Banking

    // MARK: - Quest

    // MARK: - Memorial Dungeon

    // MARK: - Pet

    // MARK: - Homunculus

    // MARK: - Mercenary
}

extension PlaySession {
    static let testing = PlaySession(context: .testing)

    convenience init(context: GameContext) {
        self.init(
            context: context,
            audioPlayer: GameAudioPlayer(resourceManager: context.resourceManager),
            account: AccountInfo(from: PACKET_AC_ACCEPT_LOGIN()),
            character: CharacterInfo()
        )
    }
}

private extension JobID {
    // The official client skips the secondary forging confirmation window only for Rune Knight and Dragon Knight.
    var skipsItemMakingProcessWindow: Bool {
        switch self {
        case .rune_knight, .rune_knight_t, .baby_rune_knight, .dragon_knight,
             .rune_knight2, .rune_knight_t2, .baby_rune_knight2, .dragon_knight2:
            true
        default:
            false
        }
    }
}

private extension EmotionList {
    func emotionID(forSlashCommand message: String, messageStringTable: MessageStringTable) -> Int? {
        guard message.hasPrefix("/"), let token = message.dropFirst().split(separator: " ", maxSplits: 1).first else {
            return nil
        }

        let name = String(token).lowercased()

        let matchedEmotionID: Int?
        if let emotionID = emotionID(forCommand: name) {
            matchedEmotionID = emotionID
        } else {
            let entry = entries.first(where: { entry in
                entry.messageStringIDs.contains(where: { messageStringID in
                    let command = messageStringTable[messageStringID].trimmingCharacters(in: .whitespaces)
                    let normalizedCommand = command.hasPrefix("/") ? String(command.dropFirst()).lowercased() : command.lowercased()
                    return normalizedCommand == name
                })
            })
            matchedEmotionID = entry?.emotionID
        }

        if let emotionID = matchedEmotionID {
            if emotionID == diceEmotionID {
                return emotionID + Int.random(in: 0..<6)
            } else if emotionID == yutEmotionID {
                return emotionID + Int.random(in: 0..<7)
            } else {
                return emotionID
            }
        } else if name == "dice", let diceEmotionID {
            return diceEmotionID + Int.random(in: 0..<6)
        } else if name == "yut", let yutEmotionID {
            return yutEmotionID + Int.random(in: 0..<7)
        } else {
            return nil
        }
    }
}
