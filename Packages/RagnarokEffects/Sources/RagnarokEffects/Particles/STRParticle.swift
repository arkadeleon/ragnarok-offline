//
//  STRParticle.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokRendering
import simd

/// STR particle playback instance embedded inside `ParticleEffect` subclasses.
@MainActor
final class STRParticle {
    enum ProcessResult: Sendable, Equatable {
        case delayed
        case pending
        case playing
        case restartedLoop
        case restartedRepeat
        case holdingFinalFrame
        case completed
        case failed
    }

    var strPath: String = ""
    var position: SIMD3<Float>
    var offset: SIMD3<Float> = .zero
    var transform = STREffectTransform()

    var life: Float = 1.0
    var isLooping: Bool = false
    var holdLastFrame: Bool = false
    var repeatCount: Int = 0
    var delayMilliseconds: Int = 0
    var renderMode: STREffectRenderMode = .screen

    private(set) var playbackState = STREffectPlaybackState()
    private var loadedAsset: STREffectAsset?
    private var currentFrame: STREffectAsset.Frame?

    init(position: SIMD3<Float> = .zero) {
        self.position = position
    }

    func load(_ path: String) {
        strPath = path
        loadedAsset = nil
        currentFrame = nil
        playbackState = STREffectPlaybackState()
        life = 1.0
    }

    func stop() {
        life = -1.0
        currentFrame = nil
    }

    @discardableResult
    func process(assets: EffectAssetStore?, usesMinimalEffects: Bool = false) -> ProcessResult {
        guard life >= 0, !strPath.isEmpty else {
            return .completed
        }

        if delayMilliseconds > 0 {
            delayMilliseconds -= 16
            return .delayed
        }

        if loadedAsset == nil, let assets {
            if let asset = assets.strAsset(atPath: strPath, usesMinimalEffects: usesMinimalEffects) {
                loadedAsset = asset
            } else if assets.hasFailedSTRAsset(atPath: strPath, usesMinimalEffects: usesMinimalEffects) {
                life = -1.0
                return .failed
            }
        }

        guard let asset = loadedAsset else {
            return .pending
        }

        let str = asset.str
        if playbackState.step(str: str) {
            currentFrame = playbackState.makeFrame(for: str)
            return .playing
        } else if holdLastFrame {
            return .holdingFinalFrame
        } else if isLooping {
            playbackState.reset(for: str)
            if playbackState.step(str: str) {
                currentFrame = playbackState.makeFrame(for: str)
            }
            return .restartedLoop
        } else if repeatCount > 0 {
            repeatCount -= 1
            playbackState.reset(for: str)
            if playbackState.step(str: str) {
                currentFrame = playbackState.makeFrame(for: str)
            }
            return .restartedRepeat
        } else {
            life = -1.0
            currentFrame = nil
            return .completed
        }
    }

    func makeRenderPayload(
        worldPosition: SIMD3<Float>? = nil,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext
    ) -> STREffectRenderer.RenderPayload? {
        guard life >= 0,
              let asset = loadedAsset,
              let frame = currentFrame,
              !frame.sprites.isEmpty else {
            return nil
        }

        let resolvedWorldPosition = worldPosition ?? EffectSpace.toWorldPosition(position)

        return STREffectRenderer.RenderPayload(
            asset: asset,
            frame: frame,
            mode: renderMode,
            worldPosition: resolvedWorldPosition,
            transform: transform,
            fog: fog,
            modelMatrix: modelMatrix,
            terrainHeight: renderMode == .ground ? { world.worldTerrainHeight(atWorldX: $0, worldZ: $1) } : nil
        )
    }
}
