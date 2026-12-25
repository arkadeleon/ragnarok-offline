//
//  PACKET_ZC_READ_BOOK.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/25.
//

import BinaryIO

public let HEADER_ZC_READ_BOOK: Int16 = 0x294

public struct PACKET_ZC_READ_BOOK: DecodablePacket {
    public static var size: Int {
        2 + 4 + 4
    }

    public var packetType: Int16
    public var bookID: UInt32
    public var page: UInt32

    public init(from decoder: BinaryDecoder) throws {
        packetType = try decoder.decode(Int16.self)
        bookID = try decoder.decode(UInt32.self)
        page = try decoder.decode(UInt32.self)
    }
}
