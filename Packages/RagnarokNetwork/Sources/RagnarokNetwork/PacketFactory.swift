//
//  PacketFactory.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/1/9.
//

import Foundation
import RagnarokConstants
import RagnarokPackets

public enum PacketFactory {
}

// MARK: - CA (Client → Login Server)

extension PacketFactory {

    /// | `PACKET_CA_LOGIN` | `logclif_parse_reqauth_raw` |
    public static func CA_LOGIN(username: String, password: String) -> PACKET_CA_LOGIN {
        var packet = PACKET_CA_LOGIN()
        packet.packetType = HEADER_CA_LOGIN
        packet.version = 0
        packet.username = username
        packet.password = password
        packet.clienttype = 0
        return packet
    }

    /// | `PACKET_CA_CONNECT_INFO_CHANGED` | `logclif_parse_keepalive` |
    public static func CA_CONNECT_INFO_CHANGED(username: String) -> PACKET_CA_CONNECT_INFO_CHANGED {
        var packet = PACKET_CA_CONNECT_INFO_CHANGED()
        packet.packetType = HEADER_CA_CONNECT_INFO_CHANGED
        packet.name = username
        return packet
    }
}

// MARK: - CH (Client → Char Server)

extension PacketFactory {

    /// | `PACKET_CH_ENTER` | `chclif_parse_reqtoconnect` |
    public static func CH_ENTER(account: AccountInfo) -> PACKET_CH_ENTER {
        var packet = PACKET_CH_ENTER()
        packet.packetType = HEADER_CH_ENTER
        packet.accountID = account.accountID
        packet.loginID1 = account.loginID1
        packet.loginID2 = account.loginID2
        packet.clientType = account.langType
        packet.sex = UInt8(account.sex)
        return packet
    }

    /// | `PACKET_CH_SELECT_CHAR` | `chclif_parse_charselect` |
    public static func CH_SELECT_CHAR(slot: Int) -> PACKET_CH_SELECT_CHAR {
        var packet = PACKET_CH_SELECT_CHAR()
        packet.packetType = HEADER_CH_SELECT_CHAR
        packet.slot = UInt8(slot)
        return packet
    }

    /// | `PACKET_CH_MAKE_CHAR` | `chclif_parse_createnewchar` |
    public static func CH_MAKE_CHAR(character: CharacterInfo) -> PACKET_CH_MAKE_CHAR {
        var packet = PACKET_CH_MAKE_CHAR()
        packet.packetType = HEADER_CH_MAKE_CHAR
        packet.name = character.name
        packet.slot = UInt8(character.charNum)
        packet.hair_color = UInt16(character.headPalette)
        packet.hair_style = UInt16(character.head)
        packet.job = UInt32(character.job)
        packet.sex = UInt8(character.sex)
        return packet
    }

    /// | `PACKET_CH_DELETE_CHAR3_RESERVED` | `chclif_parse_char_delete2_req` |
    public static func CH_DELETE_CHAR3_RESERVED(charID: UInt32) -> PACKET_CH_DELETE_CHAR3_RESERVED {
        var packet = PACKET_CH_DELETE_CHAR3_RESERVED()
        packet.packetType = HEADER_CH_DELETE_CHAR3_RESERVED
        packet.CID = charID
        return packet
    }

    /// | `PACKET_CH_DELETE_CHAR3` | `chclif_parse_char_delete2_accept` |
    public static func CH_DELETE_CHAR3(charID: UInt32, birthdate: String) -> PACKET_CH_DELETE_CHAR3 {
        var packet = PACKET_CH_DELETE_CHAR3()
        packet.packetType = HEADER_CH_DELETE_CHAR3
        packet.CID = charID
        packet.birthdate = birthdate
        return packet
    }

    /// | `PACKET_PING` | `chclif_parse_keepalive` |
    public static func PING(accountID: UInt32) -> PACKET_PING {
        var packet = PACKET_PING()
        packet.packetType = HEADER_PING
        packet.AID = accountID
        return packet
    }
}

// MARK: - CZ (Client → Map Server)

extension PacketFactory {

    // MARK: - Map

    /// | `PACKET_CZ_ENTER` | `clif_parse_LoadEndAck` |
    public static func CZ_ENTER(account: AccountInfo, charID: UInt32) -> PACKET_CZ_ENTER {
        var packet = PACKET_CZ_ENTER()
        packet.accountID = account.accountID
        packet.charID = charID
        packet.loginID1 = account.loginID1
        packet.clientTime = UInt32(Date.now.timeIntervalSince1970)
        packet.sex = UInt8(account.sex)
        return packet
    }

    /// | `PACKET_CZ_NOTIFY_ACTORINIT` | `clif_parse_LoadEndAck` |
    public static func CZ_NOTIFY_ACTORINIT() -> PACKET_CZ_NOTIFY_ACTORINIT {
        var packet = PACKET_CZ_NOTIFY_ACTORINIT()
        packet.packetType = HEADER_CZ_NOTIFY_ACTORINIT
        return packet
    }

    /// | `PACKET_CZ_REQUEST_TIME` | `clif_keepalive` |
    public static func CZ_REQUEST_TIME(clientTime: UInt32) -> PACKET_CZ_REQUEST_TIME {
        var packet = PACKET_CZ_REQUEST_TIME()
        packet.clientTime = clientTime
        return packet
    }

    /// | `PACKET_CZ_PING_LIVE` | `clif_parse_dull` |
    public static func CZ_PING_LIVE() -> PACKET_CZ_PING_LIVE {
        var packet = PACKET_CZ_PING_LIVE()
        packet.packetType = HEADER_CZ_PING_LIVE
        return packet
    }

    /// | `PACKET_CZ_RESTART` | `clif_parse_Restart` |
    public static func CZ_RESTART(type: UInt8) -> PACKET_CZ_RESTART {
        var packet = PACKET_CZ_RESTART()
        packet.type = type
        return packet
    }

    /// | `PACKET_CZ_STANDING_RESURRECTION` | `clif_parse_AutoRevive` |
    public static func CZ_STANDING_RESURRECTION() -> PACKET_CZ_STANDING_RESURRECTION {
        let packet = PACKET_CZ_STANDING_RESURRECTION()
        return packet
    }

    /// | `PACKET_CZ_REQ_DISCONNECT` | `clif_parse_QuitGame` |
    public static func CZ_REQ_DISCONNECT() -> PACKET_CZ_REQ_DISCONNECT {
        var packet = PACKET_CZ_REQ_DISCONNECT()
        packet.packetType = HEADER_CZ_REQ_DISCONNECT
        packet.type = 0
        return packet
    }

    // MARK: - Status

    /// | `PACKET_CZ_STATUS_CHANGE` | `clif_parse_StatusUp` |
    public static func CZ_STATUS_CHANGE(property: StatusProperty, amount: Int) -> PACKET_CZ_STATUS_CHANGE {
        var packet = PACKET_CZ_STATUS_CHANGE()
        packet.statusID = Int16(property.rawValue)
        packet.amount = Int8(amount)
        return packet
    }

    /// | `PACKET_CZ_ADVANCED_STATUS_CHANGE` | `clif_parse_traitstatus_up` |
    public static func CZ_ADVANCED_STATUS_CHANGE(property: StatusProperty, amount: Int) -> PACKET_CZ_ADVANCED_STATUS_CHANGE {
        var packet = PACKET_CZ_ADVANCED_STATUS_CHANGE()
        packet.packetType = HEADER_CZ_ADVANCED_STATUS_CHANGE
        packet.type = Int16(property.rawValue)
        packet.amount = Int16(amount)
        return packet
    }

    // MARK: - Item

    /// | `PACKET_CZ_ITEM_PICKUP` | `clif_parse_TakeItem` |
    public static func CZ_ITEM_PICKUP(objectID: UInt32) -> PACKET_CZ_ITEM_PICKUP {
        var packet = PACKET_CZ_ITEM_PICKUP()
        packet.objectID = objectID
        return packet
    }

    /// | `PACKET_CZ_USE_ITEM` | `clif_parse_UseItem` |
    public static func CZ_USE_ITEM(index: Int, accountID: UInt32) -> PACKET_CZ_USE_ITEM {
        var packet = PACKET_CZ_USE_ITEM()
        packet.index = UInt16(index)
        packet.accountID = accountID
        return packet
    }

    /// | `PACKET_CZ_ITEM_THROW` | `clif_parse_DropItem` |
    public static func CZ_ITEM_THROW(index: Int, amount: Int) -> PACKET_CZ_ITEM_THROW {
        var packet = PACKET_CZ_ITEM_THROW()
        packet.index = UInt16(index)
        packet.amount = Int16(amount)
        return packet
    }

    /// | `PACKET_CZ_REQ_WEAR_EQUIP` | `clif_parse_EquipItem` |
    public static func CZ_REQ_WEAR_EQUIP(index: Int, location: EquipPositions) -> PACKET_CZ_REQ_WEAR_EQUIP {
        var packet = PACKET_CZ_REQ_WEAR_EQUIP()
        packet.packetType = HEADER_CZ_REQ_WEAR_EQUIP
        packet.index = UInt16(index)
        packet.position = UInt32(location.rawValue)
        return packet
    }

    /// | `PACKET_CZ_REQ_TAKEOFF_EQUIP` | `clif_parse_UnequipItem` |
    public static func CZ_REQ_TAKEOFF_EQUIP(index: Int) -> PACKET_CZ_REQ_TAKEOFF_EQUIP {
        var packet = PACKET_CZ_REQ_TAKEOFF_EQUIP()
        packet.index = UInt16(index)
        return packet
    }

    /// | `PACKET_CZ_REQ_TAKEOFF_EQUIP_ALL` | `clif_parse_unequipall` |
    public static func CZ_REQ_TAKEOFF_EQUIP_ALL() -> PACKET_CZ_REQ_TAKEOFF_EQUIP_ALL {
        var packet = PACKET_CZ_REQ_TAKEOFF_EQUIP_ALL()
        packet.packetType = HEADER_CZ_REQ_TAKEOFF_EQUIP_ALL
        return packet
    }

    /// | `PACKET_CZ_REQ_ADD_SWAP_EQUIPITEM` | `clif_parse_equipswitch_add` |
    public static func CZ_REQ_ADD_SWAP_EQUIPITEM(index: Int, location: EquipPositions) -> PACKET_CZ_REQ_ADD_SWAP_EQUIPITEM {
        var packet = PACKET_CZ_REQ_ADD_SWAP_EQUIPITEM()
        packet.packetType = HEADER_CZ_REQ_ADD_SWAP_EQUIPITEM
        packet.index = UInt16(index)
        packet.position = UInt32(location.rawValue)
        return packet
    }

    /// | `PACKET_CZ_REQ_REMOVE_SWAP_EQUIPITEM` | `clif_parse_equipswitch_remove` |
    public static func CZ_REQ_REMOVE_SWAP_EQUIPITEM(index: Int) -> PACKET_CZ_REQ_REMOVE_SWAP_EQUIPITEM {
        var packet = PACKET_CZ_REQ_REMOVE_SWAP_EQUIPITEM()
        packet.packetType = HEADER_CZ_REQ_REMOVE_SWAP_EQUIPITEM
        packet.index = UInt16(index)
        return packet
    }

    /// | `PACKET_CZ_REQ_DO_SWAP_EQUIPITEM` | `clif_parse_equipswitch_request` |
    public static func CZ_REQ_DO_SWAP_EQUIPITEM() -> PACKET_CZ_REQ_DO_SWAP_EQUIPITEM {
        var packet = PACKET_CZ_REQ_DO_SWAP_EQUIPITEM()
        packet.packetType = HEADER_CZ_REQ_DO_SWAP_EQUIPITEM
        return packet
    }

    /// | `PACKET_CZ_REQ_SWAP_EQUIPITEM_1_ON_1` | `clif_parse_equipswitch_request_single` |
    public static func CZ_REQ_SWAP_EQUIPITEM_1_ON_1(index: Int) -> PACKET_CZ_REQ_SWAP_EQUIPITEM_1_ON_1 {
        var packet = PACKET_CZ_REQ_SWAP_EQUIPITEM_1_ON_1()
        packet.packetType = HEADER_CZ_REQ_SWAP_EQUIPITEM_1_ON_1
        packet.index = UInt16(index)
        return packet
    }

    /// | `PACKET_CZ_REQ_ITEMIDENTIFY` | `clif_parse_ItemIdentify` |
    public static func CZ_REQ_ITEMIDENTIFY(index: UInt16) -> PACKET_CZ_REQ_ITEMIDENTIFY {
        var packet = PACKET_CZ_REQ_ITEMIDENTIFY()
        packet.packetType = HEADER_CZ_REQ_ITEMIDENTIFY
        packet.index = index
        return packet
    }

    /// | `PACKET_CZ_REQ_ITEMCOMPOSITION_LIST` | `clif_parse_UseCard` |
    public static func CZ_REQ_ITEMCOMPOSITION_LIST(cardIndex: Int) -> PACKET_CZ_REQ_ITEMCOMPOSITION_LIST {
        var packet = PACKET_CZ_REQ_ITEMCOMPOSITION_LIST()
        packet.packetType = HEADER_CZ_REQ_ITEMCOMPOSITION_LIST
        packet.index = UInt16(cardIndex)
        return packet
    }

    /// | `PACKET_CZ_REQ_ITEMCOMPOSITION` | `clif_parse_InsertCard` |
    public static func CZ_REQ_ITEMCOMPOSITION(cardIndex: UInt16, equipIndex: UInt16) -> PACKET_CZ_REQ_ITEMCOMPOSITION {
        var packet = PACKET_CZ_REQ_ITEMCOMPOSITION()
        packet.packetType = HEADER_CZ_REQ_ITEMCOMPOSITION
        packet.index_card = cardIndex
        packet.index_equip = equipIndex
        return packet
    }

    /// | `PACKET_CZ_REQ_ITEMREPAIR2` | `clif_parse_RepairItem` |
    public static func CZ_REQ_ITEMREPAIR(item: RepairItem) -> PACKET_CZ_REQ_ITEMREPAIR2 {
        var packet = PACKET_CZ_REQ_ITEMREPAIR2()
        packet.packetType = HEADER_CZ_REQ_ITEMREPAIR2
        packet.item = REPAIRITEM_INFO2(from: item)
        return packet
    }

    /// | `PACKET_CZ_REQ_WEAPONREFINE` | `clif_parse_WeaponRefine` |
    public static func CZ_REQ_WEAPONREFINE(index: UInt32) -> PACKET_CZ_REQ_WEAPONREFINE {
        var packet = PACKET_CZ_REQ_WEAPONREFINE()
        packet.packetType = HEADER_CZ_REQ_WEAPONREFINE
        packet.index = index
        return packet
    }

    /// | `PACKET_CZ_REFINING_SELECT_ITEM` | `clif_parse_refineui_add` |
    public static func CZ_REFINING_SELECT_ITEM(index: Int) -> PACKET_CZ_REFINING_SELECT_ITEM {
        var packet = PACKET_CZ_REFINING_SELECT_ITEM()
        packet.packetType = HEADER_CZ_REFINING_SELECT_ITEM
        packet.index = Int16(index)
        return packet
    }

    /// | `PACKET_CZ_REQ_REFINING` | `clif_parse_refineui_refine` |
    public static func CZ_REQ_REFINING(index: Int, itemID: Int, useBlacksmithBlessing: Bool) -> PACKET_CZ_REQ_REFINING {
        var packet = PACKET_CZ_REQ_REFINING()
        packet.packetType = HEADER_CZ_REQ_REFINING
        packet.index = Int16(index)
        packet.itemId = UInt32(itemID)
        packet.blacksmithBlessing = useBlacksmithBlessing ? 1 : 0
        return packet
    }

    /// | `PACKET_CZ_CLOSE_REFINING_UI` | `clif_parse_refineui_close` |
    public static func CZ_CLOSE_REFINING_UI() -> PACKET_CZ_CLOSE_REFINING_UI {
        var packet = PACKET_CZ_CLOSE_REFINING_UI()
        packet.packetType = HEADER_CZ_CLOSE_REFINING_UI
        return packet
    }

    /// | `PACKET_CZ_REQ_MAKINGARROW` | `clif_parse_SelectArrow` |
    public static func CZ_REQ_MAKINGARROW(itemID: UInt32) -> PACKET_CZ_REQ_MAKINGARROW {
        var packet = PACKET_CZ_REQ_MAKINGARROW()
        packet.packetType = HEADER_CZ_REQ_MAKINGARROW
        packet.itemId = itemID
        return packet
    }

    /// | `PACKET_CZ_REQ_MAKINGITEM` | `clif_parse_Cooking` |
    public static func CZ_REQ_MAKINGITEM(type: Int16, itemID: UInt32) -> PACKET_CZ_REQ_MAKINGITEM {
        var packet = PACKET_CZ_REQ_MAKINGITEM()
        packet.packetType = HEADER_CZ_REQ_MAKINGITEM
        packet.type = type
        packet.itemId = itemID
        return packet
    }

    /// | `PACKET_CZ_REQMAKINGITEM` | `clif_parse_ProduceMix` |
    public static func CZ_REQMAKINGITEM(itemID: UInt32, materials: [UInt32] = [0, 0, 0]) -> PACKET_CZ_REQMAKINGITEM {
        var packet = PACKET_CZ_REQMAKINGITEM()
        packet.packetType = HEADER_CZ_REQMAKINGITEM
        packet.itemId = itemID
        packet.material = materials
        return packet
    }

    /// | `PACKET_CZ_REQ_MERGE_ITEM` | `clif_parse_merge_item_req` |
    public static func CZ_REQ_MERGE_ITEM(indices: [Int]) -> PACKET_CZ_REQ_MERGE_ITEM {
        var packet = PACKET_CZ_REQ_MERGE_ITEM()
        packet.packetType = HEADER_CZ_REQ_MERGE_ITEM
        packet.packetLength = Int16(2 + 2 + indices.count * 2)
        packet.indices = indices.map(UInt16.init)
        return packet
    }

    // MARK: - Storage

    /// | `PACKET_CZ_MOVE_ITEM_FROM_BODY_TO_STORE` | `clif_parse_MoveToKafra` |
    public static func CZ_MOVE_ITEM_FROM_BODY_TO_STORE(index: Int, amount: Int) -> PACKET_CZ_MOVE_ITEM_FROM_BODY_TO_STORE {
        var packet = PACKET_CZ_MOVE_ITEM_FROM_BODY_TO_STORE()
        packet.index = UInt16(index)
        packet.amount = Int32(amount)
        return packet
    }

    /// | `PACKET_CZ_MOVE_ITEM_FROM_STORE_TO_BODY` | `clif_parse_MoveFromKafra` |
    public static func CZ_MOVE_ITEM_FROM_STORE_TO_BODY(index: Int, amount: Int) -> PACKET_CZ_MOVE_ITEM_FROM_STORE_TO_BODY {
        var packet = PACKET_CZ_MOVE_ITEM_FROM_STORE_TO_BODY()
        packet.index = UInt16(index)
        packet.amount = Int32(amount)
        return packet
    }

    /// | `PACKET_CZ_CLOSE_STORE` | `clif_parse_CloseKafra` |
    public static func CZ_CLOSE_STORE() -> PACKET_CZ_CLOSE_STORE {
        let packet = PACKET_CZ_CLOSE_STORE()
        return packet
    }

    // MARK: - Cart

    // MARK: - Action

    /// | `PACKET_CZ_REQUEST_MOVE` | `clif_parse_WalkToXY` |
    public static func CZ_REQUEST_MOVE(position: SIMD2<Int>) -> PACKET_CZ_REQUEST_MOVE {
        var packet = PACKET_CZ_REQUEST_MOVE()
        packet.x = Int16(position.x)
        packet.y = Int16(position.y)
        return packet
    }

    /// | `PACKET_CZ_REQUEST_ACT` | `clif_parse_ActionRequest` |
    public static func CZ_REQUEST_ACT(targetID: UInt32, actionType: DamageType) -> PACKET_CZ_REQUEST_ACT {
        var packet = PACKET_CZ_REQUEST_ACT()
        packet.targetID = targetID
        packet.action = UInt8(actionType.rawValue)
        return packet
    }

    /// | `PACKET_CZ_CHANGE_DIRECTION` | `clif_parse_ChangeDir` |
    public static func CZ_CHANGE_DIRECTION(headDirection: UInt16, direction: UInt8) -> PACKET_CZ_CHANGE_DIRECTION {
        var packet = PACKET_CZ_CHANGE_DIRECTION()
        packet.headDirection = headDirection
        packet.direction = direction
        return packet
    }

    // MARK: - Skill

    /// | `PACKET_CZ_UPGRADE_SKILLLEVEL` | `clif_parse_SkillUp` |
    public static func CZ_UPGRADE_SKILLLEVEL(skillID: Int) -> PACKET_CZ_UPGRADE_SKILLLEVEL {
        var packet = PACKET_CZ_UPGRADE_SKILLLEVEL()
        packet.skillId = UInt16(skillID)
        return packet
    }

    /// | `PACKET_CZ_USE_SKILL` | `clif_parse_UseSkillToId` |
    public static func CZ_USE_SKILL(skillID: Int, selectedLevel: Int, targetID: UInt32) -> PACKET_CZ_USE_SKILL {
        var packet = PACKET_CZ_USE_SKILL()
        packet.selectedLevel = UInt16(selectedLevel)
        packet.skillId = UInt16(skillID)
        packet.targetId = targetID
        return packet
    }

    /// | `PACKET_CZ_USE_SKILL_TOGROUND` | `clif_parse_UseSkillToPos` |
    public static func CZ_USE_SKILL_TOGROUND(skillID: Int, selectedLevel: Int, position: SIMD2<Int>) -> PACKET_CZ_USE_SKILL_TOGROUND {
        var packet = PACKET_CZ_USE_SKILL_TOGROUND()
        packet.selectedLevel = UInt16(selectedLevel)
        packet.skillId = UInt16(skillID)
        packet.xPos = Int16(position.x)
        packet.yPos = Int16(position.y)
        return packet
    }

    /// | `PACKET_CZ_SELECT_WARPPOINT` | `clif_parse_UseSkillMap` |
    public static func CZ_SELECT_WARPPOINT(skillID: Int, mapName: String) -> PACKET_CZ_SELECT_WARPPOINT {
        var packet = PACKET_CZ_SELECT_WARPPOINT()
        packet.packetType = HEADER_CZ_SELECT_WARPPOINT
        packet.skill_id = Int16(skillID)
        packet.mapname = mapName
        return packet
    }

    // MARK: - Shortcut

    /// | `PACKET_CZ_SHORTCUT_KEY_CHANGE2` | `clif_parse_Hotkey` |
    public static func CZ_SHORTCUT_KEY_CHANGE2(change: ShortcutChange) -> PACKET_CZ_SHORTCUT_KEY_CHANGE2 {
        var packet = PACKET_CZ_SHORTCUT_KEY_CHANGE2()
        packet.packetType = HEADER_CZ_SHORTCUT_KEY_CHANGE2
        packet.tab = 0
        packet.index = UInt16(change.index)
        packet.hotkey = hotkey_data(from: change.shortcut)
        return packet
    }

    /// | `PACKET_CZ_SHORTCUTKEYBAR_ROTATE2` | `clif_parse_HotkeyRowShift` |
    public static func CZ_SHORTCUTKEYBAR_ROTATE2(rowShift: Int) -> PACKET_CZ_SHORTCUTKEYBAR_ROTATE2 {
        var packet = PACKET_CZ_SHORTCUTKEYBAR_ROTATE2()
        packet.packetType = HEADER_CZ_SHORTCUTKEYBAR_ROTATE2
        packet.tab = 0
        packet.rowshift = UInt8(rowShift)
        return packet
    }

    // MARK: - Chat

    /// | `PACKET_CZ_REQUEST_CHAT` | `clif_parse_GlobalMessage` |
    public static func CZ_REQUEST_CHAT(message: String) -> PACKET_CZ_REQUEST_CHAT {
        var packet = PACKET_CZ_REQUEST_CHAT()
        packet.message = message
        return packet
    }

    /// | `PACKET_CZ_REQ_EMOTION` | `clif_parse_Emotion` |
    public static func CZ_REQ_EMOTION(emotionID: Int) -> PACKET_CZ_REQ_EMOTION {
        var packet = PACKET_CZ_REQ_EMOTION()
        packet.packetType = HEADER_CZ_REQ_EMOTION
        packet.emotion_type = UInt8(emotionID)
        return packet
    }

    // MARK: - NPC Dialog

    /// | `PACKET_CZ_CONTACTNPC` | `clif_parse_NpcClicked` |
    public static func CZ_CONTACTNPC(npcID: UInt32) -> PACKET_CZ_CONTACTNPC {
        var packet = PACKET_CZ_CONTACTNPC()
        packet.packetType = HEADER_CZ_CONTACTNPC
        packet.AID = npcID
        packet.type = 1
        return packet
    }

    /// | `PACKET_CZ_REQ_NEXT_SCRIPT` | `clif_parse_NpcNextClicked` |
    public static func CZ_REQ_NEXT_SCRIPT(npcID: UInt32) -> PACKET_CZ_REQ_NEXT_SCRIPT {
        var packet = PACKET_CZ_REQ_NEXT_SCRIPT()
        packet.packetType = HEADER_CZ_REQ_NEXT_SCRIPT
        packet.npcID = npcID
        return packet
    }

    /// | `PACKET_CZ_CLOSE_DIALOG` | `clif_parse_NpcCloseClicked` |
    public static func CZ_CLOSE_DIALOG(npcID: UInt32) -> PACKET_CZ_CLOSE_DIALOG {
        var packet = PACKET_CZ_CLOSE_DIALOG()
        packet.packetType = HEADER_CZ_CLOSE_DIALOG
        packet.GID = npcID
        return packet
    }

    /// | `PACKET_CZ_CHOOSE_MENU` | `clif_parse_NpcSelectMenu` |
    public static func CZ_CHOOSE_MENU(npcID: UInt32, select: UInt8) -> PACKET_CZ_CHOOSE_MENU {
        var packet = PACKET_CZ_CHOOSE_MENU()
        packet.packetType = HEADER_CZ_CHOOSE_MENU
        packet.npcID = npcID
        packet.select = select
        return packet
    }

    /// | `PACKET_CZ_INPUT_EDITDLG` | `clif_parse_NpcAmountInput` |
    public static func CZ_INPUT_EDITDLG(npcID: UInt32, value: Int32) -> PACKET_CZ_INPUT_EDITDLG {
        var packet = PACKET_CZ_INPUT_EDITDLG()
        packet.packetType = HEADER_CZ_INPUT_EDITDLG
        packet.GID = npcID
        packet.value = value
        return packet
    }

    /// | `PACKET_CZ_INPUT_EDITDLGSTR` | `clif_parse_NpcStringInput` |
    public static func CZ_INPUT_EDITDLGSTR(npcID: UInt32, value: String) -> PACKET_CZ_INPUT_EDITDLGSTR {
        var packet = PACKET_CZ_INPUT_EDITDLGSTR()
        packet.packetType = HEADER_CZ_INPUT_EDITDLGSTR
        packet.packetLength = Int16(2 + 2 + 4 + value.utf8.count)
        packet.GID = Int32(npcID)
        packet.value = value
        return packet
    }

    // MARK: - NPC Shop

    /// | `PACKET_CZ_ACK_SELECT_DEALTYPE` | `clif_parse_NpcBuySellSelected` |
    public static func CZ_ACK_SELECT_DEALTYPE(npcID: UInt32, dealType: NPCShopDealType) -> PACKET_CZ_ACK_SELECT_DEALTYPE {
        var packet = PACKET_CZ_ACK_SELECT_DEALTYPE()
        packet.packetType = HEADER_CZ_ACK_SELECT_DEALTYPE
        packet.GID = npcID
        packet.type = dealType.rawValue
        return packet
    }

    /// | `PACKET_CZ_PC_PURCHASE_ITEMLIST` | `clif_parse_NpcBuyListSend` |
    public static func CZ_PC_PURCHASE_ITEMLIST(purchases: [NPCShopPurchase]) -> PACKET_CZ_PC_PURCHASE_ITEMLIST {
        var packet = PACKET_CZ_PC_PURCHASE_ITEMLIST()
        packet.packetType = 0xc8
        packet.packetLength = Int16(2 + 2 + purchases.count * PACKET_CZ_PC_PURCHASE_ITEMLIST_sub.size)
        packet.items = purchases.map { purchase in
            var item = PACKET_CZ_PC_PURCHASE_ITEMLIST_sub()
            item.amount = UInt16(purchase.amount)
            item.itemId = UInt32(purchase.itemID)
            return item
        }
        return packet
    }

    /// | `PACKET_CZ_PC_SELL_ITEMLIST` | `clif_parse_NpcSellListSend` |
    public static func CZ_PC_SELL_ITEMLIST(sales: [NPCShopSale]) -> PACKET_CZ_PC_SELL_ITEMLIST {
        var packet = PACKET_CZ_PC_SELL_ITEMLIST()
        packet.packetType = HEADER_CZ_PC_SELL_ITEMLIST
        packet.packetLength = Int16(2 + 2 + sales.count * PACKET_CZ_PC_SELL_ITEMLIST_sub.size)
        packet.sellList = sales.map { sale in
            var item = PACKET_CZ_PC_SELL_ITEMLIST_sub()
            item.index = UInt16(sale.index)
            item.amount = UInt16(sale.amount)
            return item
        }
        return packet
    }

    /// | `PACKET_CZ_NPC_TRADE_QUIT` | `clif_parse_NPCShopClosed` |
    public static func CZ_NPC_TRADE_QUIT() -> PACKET_CZ_NPC_TRADE_QUIT {
        var packet = PACKET_CZ_NPC_TRADE_QUIT()
        packet.packetType = HEADER_CZ_NPC_TRADE_QUIT
        return packet
    }

    // MARK: - Banking

    // MARK: - Quest

    // MARK: - Memorial Dungeon

    // MARK: - Pet

    // MARK: - Homunculus

    // MARK: - Mercenary
}
