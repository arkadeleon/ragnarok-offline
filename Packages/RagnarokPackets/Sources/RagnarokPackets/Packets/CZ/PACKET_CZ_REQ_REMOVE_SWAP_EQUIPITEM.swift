//
//  PACKET_CZ_REQ_REMOVE_SWAP_EQUIPITEM.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/28.
//

import BinaryIO

public let HEADER_CZ_REQ_REMOVE_SWAP_EQUIPITEM: Int16 = 0xa99

// See `clif_parse_equipswitch_remove`
public struct PACKET_CZ_REQ_REMOVE_SWAP_EQUIPITEM: EncodablePacket {
    public var packetType: Int16 = 0
    public var index: UInt16 = 0

    public init() {
    }

    public func encode(to encoder: BinaryEncoder) throws {
        try encoder.encode(packetType)
        try encoder.encode(index)
    }
}
