//
//  FrameTimer.swift
//  RagnarokRendering
//
//  Created by Leon Li on 2026/12/2.
//

import Foundation

/// Accumulates frame time and emits discrete fixed-rate ticks.
public struct FrameTimer: Sendable {
    public static let defaultTickRate: Double = 60
    public static let defaultMaxTicksPerUpdate: Int = 4

    public static let `default` = FrameTimer(
        tickRate: defaultTickRate,
        maxTicksPerUpdate: defaultMaxTicksPerUpdate
    )

    public let tickRate: Double
    public let tickDuration: TimeInterval
    public let maxTicksPerUpdate: Int

    private var lastTime: TimeInterval?
    private var accumulator: TimeInterval = 0

    public init(tickRate: Double, maxTicksPerUpdate: Int) {
        self.tickRate = tickRate
        self.tickDuration = 1.0 / tickRate
        self.maxTicksPerUpdate = maxTicksPerUpdate
    }

    public mutating func reset() {
        lastTime = nil
        accumulator = 0
    }

    public mutating func resetTimestamp() {
        lastTime = nil
    }

    /// Advances the timer to `time` and returns the number of ticks to step.
    /// The first call anchors the timestamp and returns `0`.
    public mutating func advance(
        atTime time: TimeInterval,
        maxDeltaTime: TimeInterval? = nil,
        scale: Double = 1.0
    ) -> Int {
        guard let previousTime = lastTime else {
            lastTime = time
            return 0
        }
        lastTime = time

        var deltaTime = max(0, time - previousTime)
        if let maxDeltaTime {
            deltaTime = min(deltaTime, maxDeltaTime)
        }
        return advance(deltaTime: deltaTime * scale)
    }

    /// Accumulates `deltaTime` and returns the number of ticks to step (capped at `maxTicksPerUpdate`).
    public mutating func advance(deltaTime: TimeInterval) -> Int {
        guard deltaTime > 0 else {
            return 0
        }

        let epsilon: TimeInterval = 1e-9
        accumulator += deltaTime

        var ticks = 0
        while accumulator + epsilon >= tickDuration && ticks < maxTicksPerUpdate {
            accumulator = max(0, accumulator - tickDuration)
            ticks += 1
        }

        if ticks == maxTicksPerUpdate && accumulator + epsilon >= tickDuration {
            accumulator = accumulator.truncatingRemainder(dividingBy: tickDuration)
        }

        return ticks
    }
}
