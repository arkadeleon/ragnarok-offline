//
//  PACKET_ZC_ITEMCOMPOSITION_LIST.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/26.
//

import BinaryIO

public let HEADER_ZC_ITEMCOMPOSITION_LIST: Int16 = 0x17b

public struct PACKET_ZC_ITEMCOMPOSITION_LIST: DecodablePacket {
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
