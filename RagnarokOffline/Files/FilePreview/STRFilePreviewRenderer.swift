//
//  STRFilePreviewRenderer.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2023/11/24.
//

import CoreGraphics
import Foundation
import Metal
import QuartzCore
import RagnarokCore
import RagnarokEffects
import RagnarokRenderAssets
import RagnarokRendering
import simd

public class STRFilePreviewRenderer: Renderer {
    public let device: any MTLDevice
    public let configuration: RenderConfiguration

    let effectRenderer: STREffectRenderer
    let effectAsset: STREffectAsset
    let fog: Fog

    private var playbackState = STREffectPlaybackState()
    private var currentFrame: STREffectAsset.Frame?
    private var lastRenderTime: TimeInterval?
    private var tickAccumulator: TimeInterval = 0

    public let camera: Camera

    public init(device: any MTLDevice, configuration: RenderConfiguration, asset: STREffectAsset) throws {
        self.device = device
        self.configuration = configuration

        effectRenderer = try STREffectRenderer(device: device, configuration: configuration)
        effectAsset = asset
        fog = Fog()

        camera = Camera()
        camera.fovy = 15
        camera.nearZ = 1
        camera.farZ = 1000
        camera.defaultDistance = 75
        camera.minimumDistance = 50
        camera.maximumDistance = 100

        stepPlayback()
    }

    public func makeCamera(atTime time: TimeInterval, viewport: MTLViewport) -> RenderCamera {
        camera.update(size: viewport.size)

        return RenderCamera(
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix
        )
    }

    public func render(frame: RenderFrame) {
        advancePlayback(atTime: frame.time)

        let renderPassDescriptor = frame.renderPassDescriptor
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        renderPassDescriptor.colorAttachments[0].storeAction = .store
        renderPassDescriptor.depthAttachment.clearDepth = configuration.clearDepth

        var modelMatrix = matrix_identity_float4x4
        modelMatrix = matrix_translate(modelMatrix, [0, -3, 0])

        guard let renderCommandEncoder = frame.commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }

        if let currentFrame {
            for view in frame.views {
                renderCommandEncoder.setViewport(view.viewport)

                effectRenderer.render(
                    frame: currentFrame,
                    textures: effectAsset.textures,
                    mode: .billboard,
                    worldPosition: .zero,
                    transform: STREffectTransform(offset: [0, -80]),
                    fog: fog,
                    modelMatrix: modelMatrix,
                    terrainHeight: nil,
                    camera: view.camera,
                    renderCommandEncoder: renderCommandEncoder
                )
            }
        }

        renderCommandEncoder.endEncoding()
    }

    private func advancePlayback(atTime time: TimeInterval) {
        guard let previousTime = lastRenderTime else {
            lastRenderTime = time
            return
        }
        lastRenderTime = time

        let deltaTime = max(0, time - previousTime)
        guard deltaTime > 0 else {
            return
        }

        let epsilon: TimeInterval = 1e-9
        tickAccumulator += deltaTime

        var ticks = 0
        while tickAccumulator + epsilon >= EffectManager.tickDuration && ticks < EffectManager.maxTicksPerUpdate {
            tickAccumulator = max(0, tickAccumulator - EffectManager.tickDuration)
            stepPlayback()
            ticks += 1
        }

        if ticks == EffectManager.maxTicksPerUpdate && tickAccumulator + epsilon >= EffectManager.tickDuration {
            tickAccumulator = tickAccumulator.truncatingRemainder(dividingBy: EffectManager.tickDuration)
        }
    }

    private func stepPlayback() {
        let str = effectAsset.str
        if playbackState.step(str: str) {
            currentFrame = playbackState.makeFrame(for: str)
        } else {
            playbackState.reset(for: str)
            if playbackState.step(str: str) {
                currentFrame = playbackState.makeFrame(for: str)
            } else {
                currentFrame = nil
            }
        }
    }
}
