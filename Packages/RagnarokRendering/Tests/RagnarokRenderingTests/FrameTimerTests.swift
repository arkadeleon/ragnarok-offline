//
//  FrameTimerTests.swift
//  RagnarokRenderingTests
//
//  Created by Leon Li on 2026/12/2.
//

import Foundation
import Testing
@testable import RagnarokRendering

@Suite("FrameTimer")
struct FrameTimerTests {
    @Test("60Hz fixed-tick accumulator steps accurately and clamps frame spikes")
    func fixedTickAccumulationAndClamp() {
        var timer = FrameTimer.default

        #expect(timer.advance(deltaTime: 0.008) == 0)
        #expect(timer.advance(deltaTime: 0.009) == 1)
        #expect(timer.advance(deltaTime: 0.05) == 3)
        #expect(timer.advance(deltaTime: 1.0) == timer.maxTicksPerUpdate)
        #expect(timer.advance(deltaTime: 0.001) == 0)
    }

    @Test("advance(atTime:) anchors first frame and advances monotonically")
    func advanceAtTimeAnchoring() {
        var timer = FrameTimer.default

        #expect(timer.advance(atTime: 10.0) == 0)
        #expect(timer.advance(atTime: 10.0 + (2.0 / 60.0)) == 2)
        #expect(timer.advance(atTime: 9.5) == 0)
    }

    @Test("advance(atTime:maxDeltaTime:scale:) scales delta time and resetTimestamp preserves remainder")
    func scaledAdvanceAndResetTimestamp() {
        var timer = FrameTimer.default

        #expect(timer.advance(atTime: 1.0, maxDeltaTime: 0.1, scale: 0.5) == 0)
        #expect(timer.advance(atTime: 1.02, maxDeltaTime: 0.1, scale: 0.5) == 0)

        timer.resetTimestamp()
        #expect(timer.advance(atTime: 5.0, maxDeltaTime: 0.1, scale: 0.5) == 0)
        #expect(timer.advance(atTime: 5.02, maxDeltaTime: 0.1, scale: 0.5) == 1)

        timer.reset()
        #expect(timer.advance(atTime: 10.0) == 0)
    }
}
