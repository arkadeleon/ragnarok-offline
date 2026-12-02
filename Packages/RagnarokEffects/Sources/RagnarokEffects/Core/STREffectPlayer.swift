//
//  STREffectPlayer.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokRendering
import simd

/// Standalone 60Hz playback controller for rendering a `STREffectAsset` outside `EffectManager`.
public struct STREffectPlayer: Sendable {
    public let asset: STREffectAsset
    public var isLooping: Bool

    private var playbackState = STREffectPlaybackState()
    private var currentFrame: STREffectAsset.Frame?
    private var frameTimer: FrameTimer = .default

    public init(asset: STREffectAsset, isLooping: Bool = true) {
        self.asset = asset
        self.isLooping = isLooping
        step()
    }

    public mutating func update(atTime time: TimeInterval) {
        let ticks = frameTimer.advance(atTime: time)
        for _ in 0..<ticks {
            step()
        }
    }

    public func makeRenderPayload(
        mode: STREffectRenderMode = .billboard,
        worldPosition: SIMD3<Float> = .zero,
        transform: STREffectTransform = STREffectTransform(offset: [0, -80]),
        fog: Fog = Fog(),
        modelMatrix: simd_float4x4 = matrix_identity_float4x4
    ) -> STREffectRenderer.RenderPayload? {
        guard let currentFrame, !currentFrame.sprites.isEmpty else {
            return nil
        }

        return STREffectRenderer.RenderPayload(
            asset: asset,
            frame: currentFrame,
            mode: mode,
            worldPosition: worldPosition,
            transform: transform,
            fog: fog,
            modelMatrix: modelMatrix
        )
    }

    private mutating func step() {
        let str = asset.str
        if playbackState.step(str: str) {
            currentFrame = playbackState.makeFrame(for: str)
        } else if isLooping {
            playbackState.reset(for: str)
            if playbackState.step(str: str) {
                currentFrame = playbackState.makeFrame(for: str)
            } else {
                currentFrame = nil
            }
        } else {
            currentFrame = nil
        }
    }
}
