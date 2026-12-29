//
//  NPCDialog.swift
//  RagnarokGame
//
//  Created by Leon Li on 2024/12/16.
//

import RagnarokPackets

enum NPCDialogAction: Sendable {
    case next
    case close
}

enum NPCDialogInput: Sendable {
    case number
    case text
}

enum NPCDialogHorizontalAlignment: UInt8, Sendable {
    case leading = 0
    case trailing = 1
    case center = 2
}

enum NPCDialogVerticalAlignment: UInt8, Sendable {
    case top = 3
    case center = 4
    case bottom = 5
}

struct NPCDialog {
    let npcID: UInt32

    private(set) var message: String
    private(set) var action: NPCDialogAction?
    private(set) var menu: [String]?
    private(set) var input: NPCDialogInput?
    private(set) var horizontalAlignment: NPCDialogHorizontalAlignment = .leading
    private(set) var verticalAlignment: NPCDialogVerticalAlignment = .top

    private var needsClearMessage = false

    var hasMessage: Bool {
        !message.isEmpty
    }

    init(npcID: UInt32, message: String = "", action: NPCDialogAction? = nil, menu: [String]? = nil, input: NPCDialogInput? = nil) {
        self.npcID = npcID
        self.message = message
        self.action = action
        self.menu = menu
        self.input = input
    }

    init(from packet: PACKET_ZC_SAY_DIALOG) {
        self.npcID = packet.NpcID
        self.message = packet.message
    }

    init(from packet: PACKET_ZC_WAIT_DIALOG) {
        self.npcID = packet.NpcID
        self.message = ""
        self.action = .next
    }

    init(from packet: PACKET_ZC_MENU_LIST) {
        self.npcID = packet.npcId
        self.message = ""
        self.menu = packet.menu.split(separator: ":").map(String.init)
    }

    init(from packet: PACKET_ZC_OPEN_EDITDLG) {
        self.npcID = packet.npcId
        self.message = ""
        self.input = .number
    }

    init(from packet: PACKET_ZC_OPEN_EDITDLGSTR) {
        self.npcID = packet.npcId
        self.message = ""
        self.input = .text
    }

    // MARK: - Update

    mutating func update(from packet: PACKET_ZC_SAY_DIALOG) {
        guard packet.NpcID == npcID else {
            return
        }

        clearMessageIfNeeded()
        append(message: packet.message)
    }

    mutating func update(from packet: PACKET_ZC_WAIT_DIALOG) {
        guard packet.NpcID == npcID else {
            return
        }

        action = .next
    }

    mutating func update(from packet: PACKET_ZC_CLOSE_DIALOG) {
        guard packet.npcId == npcID else {
            return
        }

        action = .close
        menu = nil
        input = nil
    }

    mutating func update(from packet: PACKET_ZC_MENU_LIST) {
        guard packet.npcId == npcID else {
            return
        }

        action = nil
        menu = packet.menu.split(separator: ":").map(String.init)
    }

    mutating func update(from packet: PACKET_ZC_OPEN_EDITDLG) {
        guard packet.npcId == npcID else {
            return
        }

        action = nil
        input = .number
    }

    mutating func update(from packet: PACKET_ZC_OPEN_EDITDLGSTR) {
        guard packet.npcId == npcID else {
            return
        }

        action = nil
        input = .text
    }

    mutating func update(from packet: PACKET_ZC_DIALOG_TEXT_ALIGN) {
        if let horizontalAlignment = NPCDialogHorizontalAlignment(rawValue: packet.align) {
            self.horizontalAlignment = horizontalAlignment
        } else if let verticalAlignment = NPCDialogVerticalAlignment(rawValue: packet.align) {
            self.verticalAlignment = verticalAlignment
        }
    }

    // MARK: - Clear

    mutating func setNeedsClearMessage() {
        needsClearMessage = true
    }

    mutating func clearAction() {
        action = nil
    }

    mutating func clearMenu() {
        menu = nil
    }

    mutating func clearInput() {
        input = nil
    }

    // MARK: - Private

    private mutating func clearMessageIfNeeded() {
        if needsClearMessage {
            message = ""
            needsClearMessage = false
        }
    }

    private mutating func append(message: String) {
        if !self.message.isEmpty {
            self.message.append("\n")
        }
        self.message.append(message)
    }
}
