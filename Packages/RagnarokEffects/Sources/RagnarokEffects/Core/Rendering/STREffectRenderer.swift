//
//  STREffectRenderer.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2023/11/24.
//

import Foundation
import Metal
import RagnarokCore
import RagnarokRenderAssets
import RagnarokRendering
import simd

struct STREffectVertex {
    var position: SIMD3<Float>
    var textureCoordinate: SIMD2<Float>
}

struct STREffectVertexUniforms {
    var modelMatrix: simd_float4x4
    var viewMatrix: simd_float4x4
    var projectionMatrix: simd_float4x4
    var spriteAngle: simd_float4x4
    var spritePosition: SIMD3<Float>
    var spriteOffset: SIMD2<Float>
    var screenScale: SIMD2<Float>
    var depthBias: Float
    var renderMode: Int32
}

struct STREffectFragmentUniforms {
    var spriteColor: SIMD4<Float>
    var fogUse: Int32
    var fogNear: Float
    var fogFar: Float
    var fogColor: SIMD3<Float>
}

protocol STREffectRenderable: EffectInstance {
    func makeSTRRenderPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext
    ) -> [STREffectRenderer.RenderPayload]
}

public enum STREffectRenderMode: Int32, Sendable, Hashable {
    case billboard = 0
    case ground = 1
    case screen = 2
}

/// Runtime transform overrides matching `CEZ2STRParticle` (`scale`, `alpha`, `angle`/`pitch`/`yaw`, `flip`, `lift`, `offset`).
public struct STREffectTransform: Sendable, Equatable {
    public static let identity = STREffectTransform()

    public var scale: Float
    public var alpha: Float
    public var angle: Float
    public var pitch: Float
    public var yaw: Float
    public var flipX: Bool
    public var flipY: Bool
    public var lift: Float
    public var offset: SIMD2<Float>

    public init(
        scale: Float = 1,
        alpha: Float = 1,
        angle: Float = 0,
        pitch: Float = 0,
        yaw: Float = 0,
        flipX: Bool = false,
        flipY: Bool = false,
        lift: Float = 0,
        offset: SIMD2<Float> = .zero
    ) {
        self.scale = scale
        self.alpha = alpha
        self.angle = angle
        self.pitch = pitch
        self.yaw = yaw
        self.flipX = flipX
        self.flipY = flipY
        self.lift = lift
        self.offset = offset
    }
}

public final class STREffectRenderer {
    public struct RenderPayload {
        let asset: STREffectAsset
        let frame: STREffectAsset.Frame
        let mode: STREffectRenderMode
        let worldPosition: SIMD3<Float>
        let transform: STREffectTransform
        let fog: Fog
        let modelMatrix: simd_float4x4
        let terrainHeight: ((_ worldX: Float, _ worldZ: Float) -> Float)?

        init(
            asset: STREffectAsset,
            frame: STREffectAsset.Frame,
            mode: STREffectRenderMode = .billboard,
            worldPosition: SIMD3<Float>,
            transform: STREffectTransform = .identity,
            fog: Fog,
            modelMatrix: simd_float4x4 = matrix_identity_float4x4,
            terrainHeight: ((_ worldX: Float, _ worldZ: Float) -> Float)? = nil
        ) {
            self.asset = asset
            self.frame = frame
            self.mode = mode
            self.worldPosition = worldPosition
            self.transform = transform
            self.fog = fog
            self.modelMatrix = modelMatrix
            self.terrainHeight = terrainHeight
        }
    }

    private static let pixelRatio: Float = 1.0 / 35.0
    private static let groundHeightOffset: Float = 0.08
    private static let groundCliffClampDelta: Float = 1.0

    public let device: any MTLDevice
    public let configuration: RenderConfiguration

    private let library: any MTLLibrary
    private var renderPipelineStates: [EffectBlendKey : any MTLRenderPipelineState] = [:]
    private let depthStencilState: (any MTLDepthStencilState)?
    private let screenDepthStencilState: (any MTLDepthStencilState)?

    public init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device
        self.configuration = configuration
        self.library = try device.makeDefaultLibrary(bundle: .module)

        let depthStencilDescriptor = MTLDepthStencilDescriptor()
        depthStencilDescriptor.depthCompareFunction = configuration.depthCompareFunction
        depthStencilDescriptor.isDepthWriteEnabled = false
        depthStencilState = device.makeDepthStencilState(descriptor: depthStencilDescriptor)

        let screenDepthDescriptor = MTLDepthStencilDescriptor()
        screenDepthDescriptor.depthCompareFunction = .always
        screenDepthDescriptor.isDepthWriteEnabled = false
        screenDepthStencilState = device.makeDepthStencilState(descriptor: screenDepthDescriptor)

        let commonBlendKey = EffectBlendKey(srcBlend: .sourceAlpha, dstBlend: .oneMinusSourceAlpha)
        renderPipelineStates[commonBlendKey] = try makeRenderPipelineState(for: commonBlendKey)
    }

    // MARK: - RenderQueue Submission

    public func submit<Payload>(
        payload: RenderPayload,
        into queue: RenderQueue<Payload>,
        transformPayload: (RenderPayload) -> Payload
    ) {
        let bucket: RenderPassBucket = switch payload.mode {
        case .ground:
            .groundDecal
        case .billboard:
            .translucent
        case .screen:
            .overlay
        }

        queue.submit(
            bucket: bucket,
            worldCenter: payload.worldPosition,
            modelMatrix: payload.modelMatrix,
            payload: transformPayload(payload)
        )
    }

    public func render(
        payload: RenderPayload,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        render(
            frame: payload.frame,
            textures: payload.asset.textures,
            mode: payload.mode,
            worldPosition: payload.worldPosition,
            transform: payload.transform,
            fog: payload.fog,
            modelMatrix: payload.modelMatrix,
            terrainHeight: payload.terrainHeight,
            camera: camera,
            renderCommandEncoder: renderCommandEncoder
        )
    }

    // MARK: - Rendering

    func render(
        frame: STREffectAsset.Frame,
        textures: [String : any MTLTexture],
        mode: STREffectRenderMode,
        worldPosition: SIMD3<Float>,
        transform: STREffectTransform,
        fog: Fog,
        modelMatrix: simd_float4x4,
        terrainHeight: ((_ worldX: Float, _ worldZ: Float) -> Float)?,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        guard !frame.sprites.isEmpty else {
            return
        }

        renderCommandEncoder.setDepthStencilState(mode == .ground ? depthStencilState : screenDepthStencilState)

        for sprite in frame.sprites {
            guard let texture = textures[sprite.textureName] else {
                continue
            }

            let blendKey = EffectBlendKey(
                d3dSourceBlend: sprite.sourceAlpha,
                d3dDestinationBlend: sprite.destinationAlpha
            )
            guard let renderPipelineState = renderPipelineState(for: blendKey) else {
                continue
            }

            let vertices: [STREffectVertex]
            switch mode {
            case .billboard, .screen:
                vertices = makeQuadVertices(for: sprite)
            case .ground:
                vertices = makeGroundVertices(
                    for: sprite,
                    worldPosition: worldPosition,
                    transform: transform,
                    cameraAzimuth: camera.azimuth,
                    terrainHeight: terrainHeight
                )
            }

            let spriteRotation = makeSpriteTransformMatrix(spriteAngleDegrees: sprite.angle, transform: transform)
            let adjustedOffset = makeSpriteOffset(for: sprite, transform: transform)

            var vertexUniforms = STREffectVertexUniforms(
                modelMatrix: modelMatrix,
                viewMatrix: camera.viewMatrix,
                projectionMatrix: camera.projectionMatrix,
                spriteAngle: spriteRotation,
                spritePosition: worldPosition,
                spriteOffset: adjustedOffset,
                screenScale: [1.0 / 320.0, 1.0 / 240.0],
                depthBias: mode == .billboard ? (0.1 + transform.lift * 0.001) : 0.0,
                renderMode: mode.rawValue
            )

            // D3DBLEND_ONE and classic D3DBLEND_DESTALPHA as destination are additive; blending fog color in would brighten them.
            let isAdditive = blendKey.isAdditive || blendKey.dstBlend == .destinationAlpha
            let modulatedColor = SIMD4<Float>(
                sprite.color.x,
                sprite.color.y,
                sprite.color.z,
                sprite.color.w * transform.alpha
            )

            var fragmentUniforms = STREffectFragmentUniforms(
                spriteColor: modulatedColor,
                fogUse: (mode != .screen && fog.isEnabled && !isAdditive) ? 1 : 0,
                fogNear: fog.near,
                fogFar: fog.far,
                fogColor: fog.color
            )

            renderCommandEncoder.setRenderPipelineState(renderPipelineState)
            vertices.withUnsafeBytes { bytes in
                renderCommandEncoder.setVertexBytes(bytes.baseAddress!, length: bytes.count, index: 0)
            }
            renderCommandEncoder.setVertexBytes(
                &vertexUniforms,
                length: MemoryLayout<STREffectVertexUniforms>.stride,
                index: 1
            )
            renderCommandEncoder.setFragmentBytes(
                &fragmentUniforms,
                length: MemoryLayout<STREffectFragmentUniforms>.stride,
                index: 0
            )
            renderCommandEncoder.setFragmentTexture(texture, index: 0)
            renderCommandEncoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: vertices.count)
        }
    }

    // MARK: - Geometry & Pipeline Helpers

    func makeGroundVertices(
        for sprite: STREffectAsset.Sprite,
        worldPosition: SIMD3<Float>,
        transform: STREffectTransform,
        cameraAzimuth: Float = 0,
        terrainHeight: ((_ worldX: Float, _ worldZ: Float) -> Float)?
    ) -> [STREffectVertex] {
        let rawCorners = clipCorners(for: sprite)

        let spriteAngle = radians(-sprite.angle)
        let cosSprite = cosf(spriteAngle)
        let sinSprite = sinf(spriteAngle)

        let worldYaw = cameraAzimuth + radians(transform.angle)
        let cosYaw = cosf(worldYaw)
        let sinYaw = sinf(worldYaw)

        let scaleX = transform.flipX ? -transform.scale : transform.scale
        let scaleY = transform.flipY ? -transform.scale : transform.scale
        let centerOffset = sprite.position - SIMD2<Float>(320, 240)
        let heightOffset = Self.groundHeightOffset + transform.lift * Self.pixelRatio
        let centerY = (terrainHeight?(worldPosition.x, worldPosition.z) ?? worldPosition.y) + heightOffset
        let minGroundY = centerY - Self.groundCliffClampDelta
        let maxGroundY = centerY + Self.groundCliffClampDelta

        return rawCorners.map { corner, uv in
            let rx = corner.x * cosSprite - corner.y * sinSprite
            let ry = corner.x * sinSprite + corner.y * cosSprite

            let localX = (rx + centerOffset.x + transform.offset.x) * scaleX * Self.pixelRatio
            let localZ = (ry + centerOffset.y + transform.offset.y) * scaleY * Self.pixelRatio

            let worldX = worldPosition.x + localX * cosYaw - localZ * sinYaw
            let worldZ = worldPosition.z + localX * sinYaw + localZ * cosYaw

            let rawWorldY = (terrainHeight?(worldX, worldZ) ?? worldPosition.y) + heightOffset
            let worldY = min(max(rawWorldY, minGroundY), maxGroundY)

            return STREffectVertex(position: [worldX, worldY, worldZ], textureCoordinate: uv)
        }
    }

    private func makeSpriteTransformMatrix(
        spriteAngleDegrees: Float,
        transform: STREffectTransform
    ) -> simd_float4x4 {
        let scaleX = transform.flipX ? -transform.scale : transform.scale
        let scaleY = transform.flipY ? -transform.scale : transform.scale

        var matrix = matrix_identity_float4x4
        if transform.yaw != 0 {
            matrix = matrix_rotate(matrix, radians(transform.yaw), [0, 1, 0])
        }
        if transform.pitch != 0 {
            matrix = matrix_rotate(matrix, radians(transform.pitch), [1, 0, 0])
        }
        let totalAngle = -spriteAngleDegrees + transform.angle
        if totalAngle != 0 {
            matrix = matrix_rotate(matrix, radians(totalAngle), [0, 0, 1])
        }
        if scaleX != 1 || scaleY != 1 {
            matrix = matrix_scale(matrix, [scaleX, scaleY, 1])
        }
        return matrix
    }

    func makeSpriteOffset(
        for sprite: STREffectAsset.Sprite,
        transform: STREffectTransform
    ) -> SIMD2<Float> {
        let localOffset = (sprite.position - SIMD2<Float>(320, 240)) * transform.scale + transform.offset
        return [localOffset.x, localOffset.y - transform.lift]
    }

    func makeQuadVertices(for sprite: STREffectAsset.Sprite) -> [STREffectVertex] {
        clipCorners(for: sprite).map { corner, uv in
            STREffectVertex(position: [corner.x, corner.y, 0], textureCoordinate: uv)
        }
    }

    private func clipCorners(for sprite: STREffectAsset.Sprite) -> [(SIMD2<Float>, SIMD2<Float>)] {
        let xy = sprite.xy
        let u0 = sprite.uv[0]
        let v0 = sprite.uv[1]
        let u1 = u0 + sprite.uv[2]
        let v1 = v0 + sprite.uv[3]
        return [
            ([xy[0], xy[4]], [u0, v0]),
            ([xy[1], xy[5]], [u1, v0]),
            ([xy[3], xy[7]], [u0, v1]),
            ([xy[2], xy[6]], [u1, v1]),
        ]
    }

    private func renderPipelineState(for blendKey: EffectBlendKey) -> (any MTLRenderPipelineState)? {
        if let renderPipelineState = renderPipelineStates[blendKey] {
            return renderPipelineState
        }

        guard let renderPipelineState = try? makeRenderPipelineState(for: blendKey) else {
            return nil
        }

        renderPipelineStates[blendKey] = renderPipelineState
        return renderPipelineState
    }

    private func makeRenderPipelineState(for blendKey: EffectBlendKey) throws -> any MTLRenderPipelineState {
        let renderPipelineDescriptor = MTLRenderPipelineDescriptor()
        renderPipelineDescriptor.vertexFunction = library.makeFunction(name: "strEffectVertexShader")
        renderPipelineDescriptor.fragmentFunction = library.makeFunction(name: "strEffectFragmentShader")
        renderPipelineDescriptor.maxVertexAmplificationCount = configuration.amplificationCount
        renderPipelineDescriptor.colorAttachments[0].pixelFormat = configuration.colorPixelFormat
        renderPipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
        renderPipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = blendKey.srcBlend.mtlBlendFactor
        renderPipelineDescriptor.colorAttachments[0].sourceAlphaBlendFactor = .one
        renderPipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = blendKey.dstBlend.mtlBlendFactor
        renderPipelineDescriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
        renderPipelineDescriptor.depthAttachmentPixelFormat = configuration.depthStencilPixelFormat

        return try device.makeRenderPipelineState(descriptor: renderPipelineDescriptor)
    }
}
