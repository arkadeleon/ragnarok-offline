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
    let creationTime: TimeInterval
    let fog: Fog

    public let camera: Camera

    public init(device: any MTLDevice, configuration: RenderConfiguration, animation: STREffectAnimation) throws {
        self.device = device
        self.configuration = configuration

        effectRenderer = try STREffectRenderer(device: device, configuration: configuration)
        effectAsset = STREffectAsset(device: device, animation: animation)
        creationTime = CACurrentMediaTime()
        fog = Fog()

        camera = Camera()
        camera.fovy = 15
        camera.nearZ = 1
        camera.farZ = 1000
        camera.defaultDistance = 75
        camera.minimumDistance = 50
        camera.maximumDistance = 100
    }

    public func makeCamera(atTime time: TimeInterval, viewport: MTLViewport) -> RenderCamera {
        camera.update(size: viewport.size)

        return RenderCamera(
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix
        )
    }

    public func render(frame: RenderFrame) {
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

        if let animationFrame = effectAsset.animation.frame(atElapsedTime: frame.time - creationTime) {
            for view in frame.views {
                renderCommandEncoder.setViewport(view.viewport)

                effectRenderer.render(
                    frame: animationFrame,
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
}
