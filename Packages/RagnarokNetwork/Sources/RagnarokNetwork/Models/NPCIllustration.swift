//
//  NPCIllustration.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/24.
//

import RagnarokPackets

public enum NPCIllustrationPosition: UInt8, Sendable {
    case bottomLeft = 0
    case bottomCenter = 1
    case bottomRight = 2
    case centerTitled = 3
    case centerClosable = 4
    case multiCenter = 10
    case multiBottomLeft = 12
    case multiBottomCenter = 13
    case multiBottomRight = 14
}

public struct NPCIllustration: Equatable, Sendable {
    public let imageName: String
    public let position: NPCIllustrationPosition

    public var isClosable: Bool {
        position == .centerTitled || position == .centerClosable
    }

    public var hasTitleBar: Bool {
        position == .centerTitled
    }

    public init(imageName: String, position: NPCIllustrationPosition) {
        self.imageName = imageName
        self.position = position
    }

    public init?(from packet: PACKET_ZC_SHOW_IMAGE) {
        guard !packet.image.isEmpty, let position = NPCIllustrationPosition(rawValue: packet.type) else {
            return nil
        }

        self.imageName = packet.image
        self.position = position
    }
}
