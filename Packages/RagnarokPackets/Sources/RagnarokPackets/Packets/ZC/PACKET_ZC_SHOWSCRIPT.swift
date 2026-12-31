//
//  PACKET_ZC_SHOWSCRIPT.swift
//  RagnarokPackets
//
//  Created by Leon Li on 2026/12/31.
//

import BinaryIO
import Foundation

public let HEADER_ZC_SHOWSCRIPT: Int16 = 0x8b3

public struct PACKET_ZC_SHOWSCRIPT: DecodablePacket {
    public static var size: Int {
        -1
    }

    public var packetType: Int16
    public var packetLength: Int16
    public var accountID: UInt32
    public var message: String

    public init(from decoder: BinaryDecoder) throws {
        packetType = try decoder.decode(Int16.self)
        packetLength = try decoder.decode(Int16.self)
        accountID = try decoder.decode(UInt32.self)
        message = try decoder.decode(String.self, lengthOfBytes: Int(packetLength - 8), encoding: .utf8)
    }
}
