//
//  BannedMessage.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2025/6/30.
//

import RagnarokPackets

public struct BannedMessage: Sendable {
    public let messageID: Int

    public init(from packet: PACKET_SC_NOTIFY_BAN) {
        let messageID = switch packet.result {
        case   0: 3     // Server closed
        case   1: 4     // Server closed
        case   2: 5     // Someone has already logged in with this id
        case   3: 241   // You've been disconnected due to a time gap between you and the server.
        case   4: 264   // Server is jammed due to over population. Please try again shortly.
        case   5: 305   // You are underaged and cannot join this server.
        case   6: 438   // You didn't pay for this ID. Would you like to pay for it now?
        case   7: 439   // Server is jammed due to overpopulation. Please try again after few minutes.
        case   8: 440   // Server still recognizes your last login
        case   9: 529   // IP capacity of this Internet Cafe is full. Would you like to pay the personal base?
        case  10: 530   // You are out of available paid playing time. Game will be shut down automatically. (528)
        case  15: 579   // You have been forced to disconnect by the Game Master Team
        case 101: 1178  // More than 30 players sharing the same IP have logged into the game for an hour.
        case 102: 1179  // More than 10 connections sharing the same IP have logged into the game for an hour. (1176)
        default : 3
        }

        self.messageID = messageID
    }
}
