//
//  SpriteParticle.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokConstants
import simd

/// ACT/SPR animated sprite particle rendered through `EffectPrimitiveBatchCollector`.
@MainActor
final class SpriteParticle {
    enum LoopMode: Int, Sendable, Equatable {
        case loop = 0
        case oneTime = 1
        case staticFrame = 2
        case manual = 3
    }

    var effectID: EffectID = .ef_none
    var actorID: EffectTargetID?
    var groupIndex: Int = 0
    var columnIndex: Int = 0
    var rowIndex: Int = 0

    var spritePath: String = ""
    var actionPath: String = ""

    var position: SIMD3<Float> = .zero
    var scale: Float = 1.0
    var angle: Float = 0.0

    var red: UInt8 = 255
    var green: UInt8 = 255
    var blue: UInt8 = 255
    var alpha: UInt8 = 255

    var animation: Int = 0
    var frame: Int = 0
    var frameDelay: Float = 2.0
    var elapsedFrames: Int = 0

    /// Lifetime in seconds (`0` = infinite, `< 0` = expired).
    var life: Float = 0.0
    var loopMode: LoopMode = .loop

    var flags: UInt32 = 0
    var renderOptions: UInt32 = 0
    var depthOffset: Float = 0.0
    var screenOffsetX: Float = 0.0
    var screenOffsetY: Float = 0.0
    var applyActorExtent: Bool = false
    var applyActorLift: Bool = false

    init(position: SIMD3<Float> = .zero, renderOptions: UInt32 = 0) {
        self.position = position
        self.renderOptions = renderOptions
    }

    var isActive: Bool {
        if life == 0 {
            return true
        }
        return life * 60.0 > Float(elapsedFrames)
    }

    func setSprite(_ path: String) {
        self.spritePath = path
    }

    func setAction(_ path: String) {
        self.actionPath = path
    }

    /// Advances the ACT frame index according to `frameDelay` and `loopMode`.
    func advanceFrame(assets: EffectAssetStore?) {
        guard loopMode != .manual else {
            return
        }
        guard !spritePath.isEmpty, !actionPath.isEmpty,
              let spriteAsset = assets?.spriteAsset(spritePath: spritePath, actionPath: actionPath) else {
            return
        }

        let frameCount = spriteAsset.frameCount(forAction: animation)
        guard frameCount > 0 else {
            return
        }

        let delay = Int(frameDelay)
        if delay == 0 || (elapsedFrames >= delay && elapsedFrames % delay == 0) {
            frame += 1
            if frame >= frameCount {
                switch loopMode {
                case .loop:
                    frame = 0
                case .oneTime:
                    life = -1.0
                    frame = frameCount - 1
                case .staticFrame:
                    frame = frameCount - 1
                case .manual:
                    break
                }
            }
        }
    }

    /// Emits billboard quads for all cells in the current ACT frame.
    func collect(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        guard isActive,
              !spritePath.isEmpty,
              !actionPath.isEmpty,
              let spriteAsset = context.assets?.spriteAsset(spritePath: spritePath, actionPath: actionPath),
              let actionFrame = spriteAsset.frame(actionIndex: animation, frameIndex: frame) else {
            return
        }

        let pixelToWorld: Float = 1.0 / 35.0
        let additiveFlags = EffectPrimitiveState.RenderFlag.alpha | EffectPrimitiveState.RenderFlag.customBlend
        let dstBlend: EffectBlendFactor = (flags == additiveFlags) ? .one : .oneMinusSourceAlpha
        let isTopmost = (flags & EffectPrimitiveState.RenderFlag.topmost) != 0
        let depthTest = !isTopmost && (flags & EffectPrimitiveState.RenderFlag.noDepth) == 0
        let renderState = EffectPrimitiveRenderState(
            srcBlend: .sourceAlpha,
            dstBlend: dstBlend,
            depthTest: depthTest,
            depthWrite: false,
            bucket: isTopmost ? .overlay : .translucent,
            depthBias: depthOffset
        )

        let particleAlpha = Float(alpha) / 255.0
        let particleColor = SIMD4<Float>(
            Float(red) / 255.0,
            Float(green) / 255.0,
            Float(blue) / 255.0,
            particleAlpha
        )
        let usesCellColor = (renderOptions & 0x200) != 0

        var resolvedScreenOffsetX = screenOffsetX
        var resolvedScreenOffsetY = screenOffsetY
        if (applyActorExtent || applyActorLift),
           let actorID,
           let targetState = context.world.targetState(for: actorID) {
            if applyActorExtent {
                resolvedScreenOffsetX += targetState.actorExtent.x
                resolvedScreenOffsetY += targetState.actorExtent.y
            }
            if applyActorLift {
                resolvedScreenOffsetY -= targetState.actorHoverOffset
            }
        }

        for cell in actionFrame.cells {
            guard let spriteImage = spriteAsset.spriteImage(
                spriteType: cell.spriteType,
                spriteIndex: cell.spriteIndex
            ) else {
                continue
            }

            let halfW = Float(spriteImage.width) * 0.5 * cell.scale.x * scale * pixelToWorld
            let halfH = Float(spriteImage.height) * 0.5 * cell.scale.y * scale * pixelToWorld
            let centerX = (cell.offset.x * scale + resolvedScreenOffsetX) * pixelToWorld
            let centerY = -(cell.offset.y * scale + resolvedScreenOffsetY) * pixelToWorld

            let radians = -(cell.rotationDegrees + angle) * (.pi / 180.0)
            let c = cosf(radians)
            let s = sinf(radians)
            func corner(_ x: Float, _ y: Float) -> SIMD2<Float> {
                [centerX + x * c - y * s, centerY + x * s + y * c]
            }

            let u0: Float = cell.isMirrored ? 1.0 : 0.0
            let u1: Float = cell.isMirrored ? 0.0 : 1.0

            let finalColor: SIMD4<Float>
            if usesCellColor {
                finalColor = [
                    cell.color.x,
                    cell.color.y,
                    cell.color.z,
                    cell.color.w * particleAlpha
                ]
            } else {
                finalColor = particleColor
            }

            collector.appendBillboardQuad(
                anchorEffectPosition: position,
                offset0: corner(-halfW, halfH),
                offset1: corner(halfW, halfH),
                offset2: corner(halfW, -halfH),
                offset3: corner(-halfW, -halfH),
                uv0: [u0, 0],
                uv1: [u1, 0],
                uv2: [u1, 1],
                uv3: [u0, 1],
                color: finalColor,
                texture: spriteImage.texture,
                renderState: renderState
            )
        }
    }
}
