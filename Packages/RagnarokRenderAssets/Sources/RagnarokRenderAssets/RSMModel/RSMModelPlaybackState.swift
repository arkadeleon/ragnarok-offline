//
//  RSMModelPlaybackState.swift
//  RagnarokRenderAssets
//
//  Created by Leon Li on 2026/12/21.
//

import Foundation

public enum RSMModelPlaybackMode: Int32, Sendable, Hashable {
    case none = 0
    case once = 1
    case loop = 2
}

/// Lightweight playback clock for advancing an `RSMModelAnimation`.
public struct RSMModelPlaybackState: Sendable {
    public let framesPerSecond: Float
    public let durationInFrames: Int32
    public let playbackMode: RSMModelPlaybackMode
    public let speed: Float

    public private(set) var currentFrame: Double = 0

    public var isFinished: Bool {
        playbackMode == .once && durationInFrames > 0 && currentFrame >= Double(durationInFrames - 1)
    }

    public init(
        animation: RSMModelAnimation,
        playbackMode: RSMModelPlaybackMode = .loop,
        speed: Float = 1
    ) {
        self.framesPerSecond = animation.framesPerSecond
        self.durationInFrames = animation.durationInFrames
        self.playbackMode = playbackMode
        self.speed = speed
    }

    public mutating func advance(deltaTime: Double) {
        let duration = Double(durationInFrames)
        guard playbackMode != .none, duration > 0, deltaTime > 0, speed > 0 else {
            return
        }

        let frameStep = Double(framesPerSecond) * deltaTime * Double(speed)

        switch playbackMode {
        case .none:
            break
        case .once:
            currentFrame = min(currentFrame + frameStep, Double(durationInFrames - 1))
        case .loop:
            var nextFrame = (currentFrame + frameStep).truncatingRemainder(dividingBy: duration)
            if nextFrame < 0 {
                nextFrame += duration
            }
            currentFrame = nextFrame
        }
    }

    public mutating func step(tickRate: Double = 60) {
        guard tickRate > 0 else {
            return
        }
        advance(deltaTime: 1 / tickRate)
    }
}
