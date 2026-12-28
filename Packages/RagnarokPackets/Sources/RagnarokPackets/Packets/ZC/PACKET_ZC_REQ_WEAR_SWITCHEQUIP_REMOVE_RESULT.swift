//
//  PACKET_ZC_REQ_WEAR_SWITCHEQUIP_REMOVE_RESULT.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/28.
//

import BinaryIO

public let HEADER_ZC_REQ_WEAR_SWITCHEQUIP_REMOVE_RESULT: Int16 = 0xa9a

// See `clif_equipswitch_remove`
public struct PACKET_ZC_REQ_WEAR_SWITCHEQUIP_REMOVE_RESULT: DecodablePacket {
    public static var size: Int {
        2 + 2 + 4 + 2
    }

    public var packetType: Int16
    public var index: UInt16
    public var position: UInt32
    public var failure: UInt16

    public init(from decoder: BinaryDecoder) throws {
        packetType = try decoder.decode(Int16.self)
        index = try decoder.decode(UInt16.self)
        position = try decoder.decode(UInt32.self)
        failure = try decoder.decode(UInt16.self)
    }
}
