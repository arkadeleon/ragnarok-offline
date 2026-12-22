//
//  MapSceneSound.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/9/2.
//

import Foundation
import RagnarokFileFormats
import RagnarokRendering

final class MapSceneSound {
    let name: String

    /// Where the sound sits, in world units. Only x and z count toward what the listener hears.
    let position: SIMD3<Float>

    /// How far the sound carries, in cells.
    let range: Float

    /// How many 60Hz ticks to wait between two plays.
    let playIntervalTicks: Int

    /// Remaining 60Hz ticks before the sound may play again. It plays as soon as the player walks into range.
    private(set) var cooldownTicks = 0

    var isReadyToPlay: Bool {
        cooldownTicks <= 0
    }

    init(sound: RSW.Objects.Sound, gnd: GND) {
        name = sound.filename

        position = [
            sound.position.x / 5 + Float(gnd.width),
            -sound.position.y / 5,
            -(sound.position.z / 5 + Float(gnd.height)),
        ]

        range = sound.range / 5

        // RSW before 2.0 carries no cycle, and repeat every 7 seconds.
        let playInterval = sound.cycle > 0 ? TimeInterval(sound.cycle) : 7
        playIntervalTicks = max(1, Int((playInterval * FrameTimer.defaultTickRate).rounded()))
    }

    func tick() {
        if cooldownTicks > 0 {
            cooldownTicks -= 1
        }
    }

    func markPlayed() {
        cooldownTicks = playIntervalTicks
    }
}
