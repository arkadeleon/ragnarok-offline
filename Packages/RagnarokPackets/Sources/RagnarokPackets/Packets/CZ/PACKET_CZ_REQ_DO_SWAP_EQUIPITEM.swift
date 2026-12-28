//
//  PACKET_CZ_REQ_DO_SWAP_EQUIPITEM.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/28.
//

import BinaryIO

public let HEADER_CZ_REQ_DO_SWAP_EQUIPITEM: Int16 = 0xa9c

// See `clif_parse_equipswitch_request`
public struct PACKET_CZ_REQ_DO_SWAP_EQUIPITEM: EncodablePacket {
    public var packetType: Int16 = 0

    public init() {
    }

    public func encode(to encoder: BinaryEncoder) throws {
        try encoder.encode(packetType)
    }
}
