//
//  PACKET_CZ_REQ_WEAPONREFINE.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/26.
//

import BinaryIO

public let HEADER_CZ_REQ_WEAPONREFINE: Int16 = 0x222

// See `clif_parse_WeaponRefine`
public struct PACKET_CZ_REQ_WEAPONREFINE: EncodablePacket {
    public var packetType: Int16 = 0
    public var index: UInt32 = 0

    public init() {
    }

    public func encode(to encoder: BinaryEncoder) throws {
        try encoder.encode(packetType)
        try encoder.encode(index)
    }
}
