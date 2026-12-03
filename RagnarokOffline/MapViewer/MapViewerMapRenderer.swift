//
//  MapViewerMapRenderer.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import Metal
import RagnarokCore
import RagnarokEffects
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import RagnarokScript
import simd

@MainActor
private final class MapViewerEffectWorldContext: EffectWorldContext {
    var cameraWorldPosition: SIMD3<Float> = .zero
    var cameraYawDegrees: Float = 0
    var cameraPitchDegrees: Float = 90

    func terrainHeight(atEffectX x: Float, effectZ z: Float) -> Float {
        0
    }

    func targetState(for targetID: EffectTargetID) -> EffectTargetState? {
        nil
    }

    func isWithinRange(ofEffectPosition position: SIMD3<Float>, maxDistance: Float) -> Bool {
        true
    }

    func playSound(named name: String, atWorldPosition position: SIMD3<Float>?, delay: TimeInterval) {
    }

    func shakeCamera(amplitude: Float, duration: TimeInterval, frequency: Float) {
    }

    func applyTargetModifier(_ modifier: EffectTargetModifier, to targetID: EffectTargetID) {
    }

    func spawnChildEffect(_ request: EffectSpawnRequest) {
    }
}

@MainActor
final class MapViewerMapRenderer: Renderer {
    private enum RenderPayload {
        case world(WorldRenderer.RenderPayload)
        case strEffect(STREffectRenderer.RenderPayload)
        case primitiveEffect(EffectPrimitiveBatchRenderer.RenderPayload)
    }

    let device: any MTLDevice
    let configuration: RenderConfiguration

    private let renderQueue = RenderQueue<RenderPayload>()
    private let worldRenderer: WorldRenderer
    private let worldResource: WorldRenderResource
    private let groundWidth: Int
    private let groundHeight: Int
    private let fog: Fog

    private let strEffectRenderer: STREffectRenderer
    private let primitiveBatchRenderer: EffectPrimitiveBatchRenderer
    private let effectManager: EffectManager
    private let effectWorldContext: MapViewerEffectWorldContext
    private var frameTimer: FrameTimer = .default

    let camera: OrbitalCamera

    private var lastModelMatrix = matrix_identity_float4x4
    private var lastCamera: RenderCamera?
    private var lastBounds: CGRect = .zero

    init(
        device: any MTLDevice,
        configuration: RenderConfiguration,
        worldAsset: WorldAsset,
        resourceManager: ResourceManager,
        ez2strEffectTable: EZ2STREffectTable? = nil,
        mapEffectScript: MapEffectScript? = nil
    ) throws {
        self.device = device
        self.configuration = configuration

        worldRenderer = try WorldRenderer(device: device, configuration: configuration)
        worldResource = WorldRenderResource(device: device, asset: worldAsset)
        groundWidth = worldAsset.ground.width
        groundHeight = worldAsset.ground.height
        fog = Fog()

        let assetStore = EffectAssetStore(device: device, resourceManager: resourceManager)
        effectManager = EffectManager(
            assetStore: assetStore,
            ez2strEffectTable: ez2strEffectTable
        )
        effectManager.spawnWorldEffects(
            worldAsset.effects,
            mapEffectScript: mapEffectScript,
            mapWidth: worldAsset.ground.width / 2,
            mapHeight: worldAsset.ground.height / 2
        )
        effectWorldContext = MapViewerEffectWorldContext()
        strEffectRenderer = try STREffectRenderer(device: device, configuration: configuration)
        primitiveBatchRenderer = try EffectPrimitiveBatchRenderer(device: device, configuration: configuration)

        let defaultDistance = -worldAsset.ground.altitude / 5 + 200
        camera = OrbitalCamera(distance: defaultDistance)
        camera.elevation = .pi / 2
        camera.minimumDistance = defaultDistance - 190
        camera.maximumDistance = defaultDistance + 200
        camera.farZ = 500
    }

    func focusTile(at screenPoint: CGPoint) {
        guard let tileCenter = tileCenter(at: screenPoint) else {
            return
        }
        camera.animatePan(to: [tileCenter.x, 0, tileCenter.z])
    }

    func makeCamera(atTime time: TimeInterval, viewport: MTLViewport) -> RenderCamera {
        camera.update(atTime: time)
        camera.update(size: viewport.size)

        let inverseView = camera.viewMatrix.inverse
        effectWorldContext.cameraWorldPosition = [
            inverseView.columns.3.x,
            inverseView.columns.3.y,
            inverseView.columns.3.z,
        ]
        effectWorldContext.cameraYawDegrees = degrees(camera.azimuth)
        effectWorldContext.cameraPitchDegrees = degrees(camera.elevation)

        return RenderCamera(
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix,
            azimuth: camera.azimuth,
            elevation: camera.elevation
        )
    }

    func render(frame: RenderFrame) {
        let renderPassDescriptor = frame.renderPassDescriptor
        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        renderPassDescriptor.colorAttachments[0].storeAction = .store
        renderPassDescriptor.depthAttachment.clearDepth = configuration.clearDepth

        guard let renderCommandEncoder = frame.commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }

        lastBounds = frame.bounds

        let modelMatrix = matrix_translate(
            matrix_identity_float4x4,
            [-Float(groundWidth / 2), 0, Float(groundHeight / 2)]
        )

        let ticks = frameTimer.advance(atTime: frame.time)
        for _ in 0..<ticks {
            worldResource.tick()
            effectManager.tick(world: effectWorldContext)
        }

        renderQueue.removeAll()
        worldRenderer.submit(
            resource: worldResource,
            fog: fog,
            modelMatrix: modelMatrix,
            includeWater: true,
            into: renderQueue,
            transform: RenderPayload.world
        )

        for payload in effectManager.collectSTRPayloads(fog: fog, modelMatrix: modelMatrix, world: effectWorldContext) {
            strEffectRenderer.submit(
                payload: payload,
                into: renderQueue,
                transformPayload: RenderPayload.strEffect
            )
        }

        for payload in effectManager.collectPrimitivePayloads(fog: fog, modelMatrix: modelMatrix, world: effectWorldContext) {
            primitiveBatchRenderer.submit(
                payload: payload,
                into: renderQueue,
                transformPayload: RenderPayload.primitiveEffect
            )
        }

        for view in frame.views {
            renderCommandEncoder.setViewport(view.viewport)

            lastModelMatrix = modelMatrix
            lastCamera = view.camera

            renderQueue.sort(camera: view.camera)

            for bucket in RenderPassBucket.allCases {
                for item in renderQueue.items(in: bucket) {
                    switch item.payload {
                    case .world(let payload):
                        worldRenderer.render(
                            payload: payload,
                            camera: view.camera,
                            renderCommandEncoder: renderCommandEncoder
                        )
                    case .strEffect(let payload):
                        strEffectRenderer.render(
                            payload: payload,
                            camera: view.camera,
                            renderCommandEncoder: renderCommandEncoder
                        )
                    case .primitiveEffect(let payload):
                        primitiveBatchRenderer.render(
                            payload: payload,
                            viewport: view.viewport,
                            camera: view.camera,
                            renderCommandEncoder: renderCommandEncoder
                        )
                    }
                }
            }
        }

        renderCommandEncoder.endEncoding()
    }
}

extension MapViewerMapRenderer {
    private func tileCenter(at screenPoint: CGPoint) -> SIMD3<Float>? {
        guard let camera = lastCamera,
              let ray = camera.ray(through: screenPoint, in: lastBounds) else {
            return nil
        }

        let inverseModelMatrix = lastModelMatrix.inverse
        let localOrigin4 = inverseModelMatrix * SIMD4<Float>(ray.origin, 1)
        let localDirection4 = inverseModelMatrix * SIMD4<Float>(ray.direction, 0)

        let localOrigin = SIMD3<Float>(localOrigin4.x, localOrigin4.y, localOrigin4.z) / localOrigin4.w
        let localDirection = simd_normalize(SIMD3<Float>(localDirection4.x, localDirection4.y, localDirection4.z))

        guard abs(localDirection.y) > .leastNonzeroMagnitude else {
            return nil
        }

        let distance = -localOrigin.y / localDirection.y
        guard distance >= 0 else {
            return nil
        }

        let localHit = localOrigin + localDirection * distance
        let tileX = Int(floor(localHit.x / 2))
        let tileY = Int(floor(-localHit.z / 2))
        let gndWidth = groundWidth / 2
        let gndHeight = groundHeight / 2

        guard (0..<gndWidth).contains(tileX), (0..<gndHeight).contains(tileY) else {
            return nil
        }

        let localCenter = SIMD4<Float>(
            (Float(tileX) + 0.5) * 2,
            0,
            -(Float(tileY) + 0.5) * 2,
            1
        )
        let center = lastModelMatrix * localCenter
        return SIMD3<Float>(center.x, center.y, center.z) / center.w
    }
}
