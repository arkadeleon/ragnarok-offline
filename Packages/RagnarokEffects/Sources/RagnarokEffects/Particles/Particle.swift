//
//  Particle.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import simd

/// Star/spark auxiliary motion state attached to a `Particle`.
struct StarParticleState: Sendable, Equatable {
    var angle: Float = 0
    var angleSpeed: Float = 0
    var radius: Float = 0
    var radiusSpeed: Float = 0
    var speed: Float = 0
    var targetPosition: SIMD3<Float> = .zero

    init() {}
}

/// Textured 3D quad particle submitted to `EffectPrimitiveBatchCollector`.
@MainActor
final class Particle {
    var active: Bool = false
    var effectID: EffectID = .ef_none
    var groupIndex: Int = 0
    var columnIndex: Int = 0
    var rowIndex: Int = 0

    var position: SIMD3<Float> = .zero
    var velocity: SIMD3<Float> = .zero
    var acceleration: SIMD3<Float> = .zero
    var offset: SIMD3<Float> = .zero

    var scale: Float = 1.0
    var width: Float = 1.0
    var height: Float = 1.0
    var angleX: Float = 0
    var angleY: Float = 0
    var angleZ: Float = 0
    var animationParameter: Float = 0

    var life: Float = 0
    var elapsedFrames: Int = 0

    var red: UInt8 = 255
    var green: UInt8 = 255
    var blue: UInt8 = 255
    var alpha: UInt8 = 255

    var sourceBlend: Int32 = EffectBlendFactor.sourceAlpha.rawValue
    var destinationBlend: Int32 = EffectBlendFactor.one.rawValue
    var texturePath: String = ""

    /// Local quad vertices matching the client's unit quad `(-1, 1, 1)...(1, -1, 1)`.
    var localVertices: (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) = (
        SIMD3<Float>(-1, 1, 1),
        SIMD3<Float>(1, 1, 1),
        SIMD3<Float>(-1, -1, 1),
        SIMD3<Float>(1, -1, 1)
    )

    /// Column-vector affine transform applied to `localVertices`.
    var transform: simd_float4x4 = matrix_identity_float4x4

    var starState = StarParticleState()

    init(position: SIMD3<Float> = .zero) {
        self.position = position
    }

    func reset(position: SIMD3<Float> = .zero) {
        self.active = false
        self.position = position
        self.velocity = .zero
        self.acceleration = .zero
        self.offset = .zero
        self.scale = 1.0
        self.width = 1.0
        self.height = 1.0
        self.angleX = 0
        self.angleY = 0
        self.angleZ = 0
        self.animationParameter = 0
        self.life = 0
        self.elapsedFrames = 0
        self.red = 255
        self.green = 255
        self.blue = 255
        self.alpha = 255
        self.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
        self.destinationBlend = EffectBlendFactor.one.rawValue
        self.transform = matrix_identity_float4x4
        self.localVertices = (
            SIMD3<Float>(-1, 1, 1),
            SIMD3<Float>(1, 1, 1),
            SIMD3<Float>(-1, -1, 1),
            SIMD3<Float>(1, -1, 1)
        )
    }

    func setColor(_ red: UInt8, _ green: UInt8, _ blue: UInt8) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    func setTexture(_ path: String) {
        self.texturePath = path
    }

    /// Submits the particle quad to `collector`.
    /// - Parameter usesTransformDirectly: When `false`, appends camera-yaw rotation and `position` translation
    ///   around `transform` (billboard placement). When `true`, uses `transform` directly in effect space.
    func render(
        into collector: inout EffectPrimitiveBatchCollector,
        world: any EffectWorldContext,
        assets: EffectAssetStore?,
        usesTransformDirectly: Bool = false,
        uvTop: Float = 0.0,
        uvBottom: Float = 1.0,
        uvLeft: Float = 0.0,
        uvRight: Float = 1.0,
        depthTest: Bool = true
    ) {
        let placedTransform: simd_float4x4
        if usesTransformDirectly {
            placedTransform = transform
        } else {
            let cameraYawRadians = world.cameraYawDegrees / 180.0 * EffectSpace.clientPi
            let yawMatrix = EffectSpace.rotationY(radians: cameraYawRadians)
            let translationMatrix = ParticleMath.makeTranslationMatrix(position)
            placedTransform = translationMatrix * yawMatrix * transform
        }

        let pTL = EffectSpace.transformPoint(localVertices.0, by: placedTransform)
        let pTR = EffectSpace.transformPoint(localVertices.1, by: placedTransform)
        let pBL = EffectSpace.transformPoint(localVertices.2, by: placedTransform)
        let pBR = EffectSpace.transformPoint(localVertices.3, by: placedTransform)

        let color = SIMD4<Float>(
            Float(red) / 255.0,
            Float(green) / 255.0,
            Float(blue) / 255.0,
            Float(alpha) / 255.0
        )

        let texture = texturePath.isEmpty ? nil : assets?.texture(atPath: texturePath)
        if !texturePath.isEmpty && assets != nil && texture == nil {
            return
        }
        let renderState = EffectPrimitiveRenderState(
            srcBlend: EffectBlendFactor(d3dBlend: sourceBlend),
            dstBlend: EffectBlendFactor(d3dBlend: destinationBlend),
            depthTest: depthTest,
            depthWrite: false
        )

        collector.appendEffectQuad(
            p0: pTL,
            p1: pTR,
            p2: pBR,
            p3: pBL,
            uv0: SIMD2<Float>(uvLeft, uvTop),
            uv1: SIMD2<Float>(uvRight, uvTop),
            uv2: SIMD2<Float>(uvRight, uvBottom),
            uv3: SIMD2<Float>(uvLeft, uvBottom),
            color0: color,
            color1: color,
            color2: color,
            color3: color,
            texture: texture,
            renderState: renderState,
            effectCenter: position
        )
    }
}
