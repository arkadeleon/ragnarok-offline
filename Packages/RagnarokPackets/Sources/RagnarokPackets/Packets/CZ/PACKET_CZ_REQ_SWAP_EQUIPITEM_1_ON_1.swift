//
//  PACKET_CZ_REQ_SWAP_EQUIPITEM_1_ON_1.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/28.
//

import BinaryIO

public let HEADER_CZ_REQ_SWAP_EQUIPITEM_1_ON_1: Int16 = 0xace

// See `clif_parse_equipswitch_request_single`
public struct PACKET_CZ_REQ_SWAP_EQUIPITEM_1_ON_1: EncodablePacket {
    public var packetType: Int16 = 0
    public var index: UInt16 = 0

    public init() {
    }

    public func encode(to encoder: BinaryEncoder) throws {
        try encoder.encode(packetType)
        try encoder.encode(index)
    }
}
