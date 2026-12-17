//
//  BashEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Screen-space radial rays and spinning spark wedges for bash impacts.
final class BashEffect: ParticleEffect {
    private struct Ray {
        let columnIndex: Int
        let angle: Int
        let scale: Float
        let fadeFrame: Int
        let maxAlpha: Int
        var alphaStep: Float
        var alpha: Int
        var elapsedFrames: Int
    }

    private struct Spark {
        var angle: Float
        var speed: Float
        let acceleration: Float
        let width: Float
        var radius: Float
        let growth: Float
        let maxAlpha: Int
        var alphaStep: Float
        let fadeFrame: Int
        var alpha: Int
        var elapsedFrames: Int
    }

    private var rays: [Ray] = []
    private var sparks: [Spark] = []
    private var anchorPosition: SIMD3<Float> = .zero

    override func open(context: EffectTickContext) {
        effectLifetime = 40
        anchorPosition = position
        rays.removeAll()
        sparks.removeAll()

        createRays()
        createSparks()
    }

    override func close() {
        rays.removeAll()
        sparks.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        for index in rays.indices {
            updateRay(at: index)
            rays[index].elapsedFrames += 1
        }

        for index in sparks.indices {
            updateSpark(at: index)
            sparks[index].elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        let renderState = EffectPrimitiveRenderState(
            srcBlend: .sourceAlpha,
            dstBlend: .one,
            depthTest: false,
            depthWrite: false,
            bucket: .overlay
        )
        let centerOffset: SIMD2<Float> = [0.0, -40.0]

        let rayTexturePath = "effect\\alpha_down.tga"
        let rayTexture = context.assets?.texture(atPath: rayTexturePath)
        if context.assets == nil || rayTexture != nil {
            for ray in rays where ray.alpha > 0 {
                let cosine = EffectSpace.cosine(degrees: ray.angle)
                let sine = EffectSpace.sine(degrees: ray.angle)
                let nextCosine = EffectSpace.cosine(degrees: ray.angle + 36)
                let nextSine = EffectSpace.sine(degrees: ray.angle + 36)
                let left = Float(ray.columnIndex % 4) * 0.25
                let color: SIMD4<Float> = [1.0, 1.0, 1.0, Float(ray.alpha) / 255.0]

                let outer0 = SIMD2<Float>(ray.scale * cosine, -ray.scale * sine) + centerOffset
                let outer1 = SIMD2<Float>(ray.scale * nextCosine, -ray.scale * nextSine) + centerOffset

                collector.appendScreen2DTriangle(
                    anchorEffectPosition: anchorPosition,
                    offset0: outer0,
                    offset1: outer1,
                    offset2: centerOffset,
                    uv0: [left, 0.0],
                    uv1: [left + 0.25, 0.0],
                    uv2: [left, 1.0],
                    color0: color,
                    color1: color,
                    color2: color,
                    texture: rayTexture,
                    renderState: renderState
                )
            }
        }

        let sparkTexturePath = "effect\\alpha_center.tga"
        let sparkTexture = context.assets?.texture(atPath: sparkTexturePath)
        if context.assets == nil || sparkTexture != nil {
            for spark in sparks where spark.alpha > 0 {
                let first = Int(spark.angle - spark.width)
                let firstCosine = EffectSpace.cosine(degrees: first)
                let firstSine = EffectSpace.sine(degrees: first)
                let second = Int(spark.angle + spark.width)
                let secondCosine = EffectSpace.cosine(degrees: second)
                let secondSine = EffectSpace.sine(degrees: second)
                let color: SIMD4<Float> = [1.0, 1.0, 1.0, Float(spark.alpha) / 255.0]

                let outer0 = SIMD2<Float>(firstCosine * spark.radius, -firstSine * spark.radius) + centerOffset
                let outer1 = SIMD2<Float>(secondCosine * spark.radius, -secondSine * spark.radius) + centerOffset

                collector.appendScreen2DTriangle(
                    anchorEffectPosition: anchorPosition,
                    offset0: centerOffset,
                    offset1: outer0,
                    offset2: outer1,
                    uv0: [0.5, 0.0],
                    uv1: [1.0, 1.0],
                    uv2: [0.0, 1.0],
                    color0: color,
                    color1: color,
                    color2: color,
                    texture: sparkTexture,
                    renderState: renderState
                )
            }
        }
    }

    private func createRays() {
        let fadeFrame = effectLifetime - 10
        for index in 0..<10 {
            rays.append(
                Ray(
                    columnIndex: index,
                    angle: index * 36,
                    scale: 100.0,
                    fadeFrame: fadeFrame,
                    maxAlpha: 170,
                    alphaStep: 28.333334,
                    alpha: 0,
                    elapsedFrames: 0
                )
            )
        }
    }

    private func createSparks() {
        let fadeFrame = effectLifetime - effectLifetime / 3
        for _ in 0..<20 {
            let angle = Float(Int.random(in: 0..<360))
            let speed = Float(Int.random(in: 0..<60) + 10) / 10.0
            let acceleration = -(speed / Float(effectLifetime)) / 1.5
            let width = Float(Int.random(in: 0..<25) + 5) / 10.0
            let radius = Float(Int.random(in: 0..<40) + 20)
            let growth = Float(Int.random(in: 0..<30) + 20) / 10.0

            sparks.append(
                Spark(
                    angle: angle,
                    speed: speed,
                    acceleration: acceleration,
                    width: width,
                    radius: radius,
                    growth: growth,
                    maxAlpha: 200,
                    alphaStep: 20.0,
                    fadeFrame: fadeFrame,
                    alpha: 0,
                    elapsedFrames: 0
                )
            )
        }
    }

    private func updateRay(at index: Int) {
        let fadeFrame = rays[index].fadeFrame
        var step = rays[index].alphaStep
        let limit = rays[index].maxAlpha
        var alpha = rays[index].alpha

        if frame == fadeFrame {
            let remaining = max(1, effectLifetime - frame)
            step = Float(-(alpha / remaining))
        }

        alpha = Int(Float(alpha) + step)
        if alpha < 0 {
            alpha = 0
        }
        if alpha > limit {
            alpha = limit
        }

        rays[index].alphaStep = step
        rays[index].alpha = alpha
    }

    private func updateSpark(at index: Int) {
        let fadeFrame = sparks[index].fadeFrame
        let limit = sparks[index].maxAlpha
        let speed = sparks[index].acceleration + sparks[index].speed
        let angle = speed + sparks[index].angle
        let radius = sparks[index].growth + sparks[index].radius
        var step = sparks[index].alphaStep
        let oldAlpha = sparks[index].alpha

        if frame == fadeFrame {
            let remaining = max(1, effectLifetime - frame)
            step = Float(-(oldAlpha / remaining))
        }

        var alpha = Int(Float(oldAlpha) + step)
        if alpha < 0 {
            alpha = 0
        }

        sparks[index].angle = angle
        sparks[index].speed = speed
        sparks[index].radius = radius
        sparks[index].alphaStep = step
        sparks[index].alpha = min(alpha, limit)
    }
}
