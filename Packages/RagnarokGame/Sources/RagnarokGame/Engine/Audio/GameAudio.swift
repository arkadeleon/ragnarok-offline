//
//  GameAudio.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/9/2.
//

import AVFAudio
import simd

enum GameAudio {
    /// The format every sound effect is decoded into.
    static let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!

    /// How loud the background music plays.
    static let bgmVolume: Float = 0.8

    /// How loud sound effects play, before the distance to the listener is taken into account.
    static let soundEffectVolume: Float = 0.5

    /// Where a sound effect comes from, and how far it carries, in world units.
    /// Only x and z count toward what the listener hears.
    struct Source {
        var position: SIMD3<Float>
        var range: Float

        func distance(toListenerAtPosition listenerPosition: SIMD3<Float>) -> Float {
            simd_distance(
                SIMD2<Float>(position.x, position.z),
                SIMD2<Float>(listenerPosition.x, listenerPosition.z)
            )
        }

        func isInRange(ofListenerAtPosition listenerPosition: SIMD3<Float>) -> Bool {
            distance(toListenerAtPosition: listenerPosition).rounded(.down) <= range
        }
    }
}
