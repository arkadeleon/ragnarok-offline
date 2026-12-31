//
//  MapObjectChat.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/31.
//

import Foundation
import RagnarokRendering

struct MapObjectChat {
    let message: String
    let color: MessageCenter.MessageColor?
    let durationTicks: Int
    private(set) var elapsedTicks: Int = 0

    var isExpired: Bool {
        elapsedTicks >= durationTicks
    }

    init(
        message: String,
        color: MessageCenter.MessageColor? = nil,
        duration: TimeInterval = 5
    ) {
        self.message = message
        self.color = color
        self.durationTicks = Int((duration * FrameTimer.defaultTickRate).rounded())
    }

    mutating func tick() {
        elapsedTicks += 1
    }
}
