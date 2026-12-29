//
//  Book.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/25.
//

import RagnarokPackets

public struct Book: Equatable, Sendable {
    public let bookID: Int
    public let page: Int

    public init(bookID: Int, page: Int = 1) {
        self.bookID = bookID
        self.page = page
    }

    public init(from packet: PACKET_ZC_READ_BOOK) {
        self.bookID = Int(packet.bookID)
        self.page = packet.page == 0 ? 1 : Int(packet.page)
    }
}
