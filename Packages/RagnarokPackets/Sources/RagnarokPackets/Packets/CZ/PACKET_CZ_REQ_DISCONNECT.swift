//
//  PACKET_CZ_REQ_DISCONNECT.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/25.
//

import BinaryIO

public let HEADER_CZ_REQ_DISCONNECT: Int16 = 0x18a

// See `clif_parse_QuitGame`
public struct PACKET_CZ_REQ_DISCONNECT: EncodablePacket {
    public var packetType: Int16 = 0
    public var type: UInt16 = 0

    public init() {
    }

    public func encode(to encoder: BinaryEncoder) throws {
        try encoder.encode(packetType)
        try encoder.encode(type)
    }
}
