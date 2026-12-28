//
//  PACKET_ZC_REQ_FULLSWITCH_RESULT.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/28.
//

import BinaryIO

public let HEADER_ZC_REQ_FULLSWITCH_RESULT: Int16 = 0xa9d

// See `clif_equipswitch_reply`
public struct PACKET_ZC_REQ_FULLSWITCH_RESULT: DecodablePacket {
    public static var size: Int {
        2 + 2
    }

    public var packetType: Int16
    public var failed: UInt16

    public init(from decoder: BinaryDecoder) throws {
        packetType = try decoder.decode(Int16.self)
        failed = try decoder.decode(UInt16.self)
    }
}
