//
//  PACKET_ZC_ITEMIDENTIFY_LIST.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/25.
//

import BinaryIO

public let HEADER_ZC_ITEMIDENTIFY_LIST: Int16 = 0x177

public struct PACKET_ZC_ITEMIDENTIFY_LIST: DecodablePacket {
    public static var size: Int {
        -1
    }

    public var packetType: Int16
    public var packetLength: Int16
    public var indices: [UInt16]

    public init(from decoder: BinaryDecoder) throws {
        packetType = try decoder.decode(Int16.self)
        packetLength = try decoder.decode(Int16.self)
        let count = (Int(packetLength) - (2 + 2)) / 2
        indices = try decoder.decode([UInt16].self, count: count)
    }
}
