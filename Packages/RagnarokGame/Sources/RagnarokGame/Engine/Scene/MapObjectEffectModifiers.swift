//
//  MapObjectEffectModifiers.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/11/26.
//

import Foundation
import RagnarokEffects
import RagnarokRendering
import simd

struct MapObjectEffectModifiers: Sendable {
    struct Timed<Value: Sendable>: Sendable {
        var value: Value
        var remainingTicks: Int
        var durationTicks: Int
    }

    struct AfterimageRequest: Sendable, Equatable {
        let style: EffectAfterimageStyle
        let tint: SIMD4<Float>?
        let durationTicks: Int
    }

    struct Outline: Sendable, Equatable {
        let color: SIMD4<Float>
        let spread: Float
        let layers: Int
    }

    struct FourWaySplit: Sendable, Equatable {
        let spread: Float
        let alpha: Float
    }

    var tint: Timed<SIMD4<Float>>?
    var flash: Timed<SIMD4<Float>>?
    var alpha: Timed<Float>?
    var cloakingAlpha: Timed<Float>?
    var scale: Timed<SIMD3<Float>>?
    var facingYawDegrees: Timed<Float>?
    var spriteRollDegrees: Timed<Float>?
    var spriteOffset: Timed<SIMD2<Float>>?
    var outline: Timed<Outline>?
    var fourWaySplit: Timed<FourWaySplit>?
    var shake: Timed<Float>?

    private var shakeElapsedTicks = 0
    private(set) var pendingAfterimages: [AfterimageRequest] = []

    var isEmpty: Bool {
        tint == nil
            && flash == nil
            && alpha == nil
            && cloakingAlpha == nil
            && scale == nil
            && facingYawDegrees == nil
            && spriteRollDegrees == nil
            && spriteOffset == nil
            && outline == nil
            && fourWaySplit == nil
            && shake == nil
            && pendingAfterimages.isEmpty
    }

    var effectiveTintColor: SIMD3<Float> {
        var color = SIMD3<Float>(repeating: 1)
        if let tint {
            color *= [tint.value.x, tint.value.y, tint.value.z]
        }
        if let flash {
            let ratio = Float(flash.remainingTicks) / Float(max(flash.durationTicks, 1))
            let weight = min(max(flash.value.w, 0), 1) * min(max(ratio, 0), 1)
            let flashRGB = SIMD3<Float>(flash.value.x, flash.value.y, flash.value.z)
            color = simd_mix(color, flashRGB, SIMD3<Float>(repeating: weight))
        }
        return color
    }

    var effectiveAlphaMultiplier: Float {
        var multiplier: Float = 1
        if let alpha {
            multiplier *= min(max(alpha.value, 0), 1)
        }
        if let cloakingAlpha {
            multiplier *= min(max(cloakingAlpha.value, 0), 1)
        }
        return min(max(multiplier, 0), 1)
    }

    var effectiveScale: SIMD2<Float> {
        if let scale {
            [scale.value.x, scale.value.y]
        } else {
            .one
        }
    }

    var effectiveFacingYawDegrees: Float {
        facingYawDegrees?.value ?? 0
    }

    var effectiveSpriteRollRadians: Float {
        (spriteRollDegrees?.value ?? 0) * .pi / 180
    }

    var effectiveSpriteOffset: SIMD2<Float> {
        spriteOffset?.value ?? .zero
    }

    var effectiveOutline: Outline? {
        outline?.value
    }

    var effectiveFourWaySplit: FourWaySplit? {
        fourWaySplit?.value
    }

    var effectiveWorldOffset: SIMD3<Float> {
        guard let shake else {
            return .zero
        }
        let decay = Float(shake.remainingTicks) / Float(max(shake.durationTicks, 1))
        let magnitude = shake.value * max(decay, 0) * 0.05
        let elapsed = Float(shakeElapsedTicks) / Float(FrameTimer.defaultTickRate)
        return [sin(elapsed * 60) * magnitude, 0, cos(elapsed * 47) * magnitude]
    }

    mutating func apply(_ modifier: EffectTargetModifier) {
        switch modifier {
        case .tint(let color, let durationTicks):
            let ticks = max(1, durationTicks)
            tint = Timed(value: color, remainingTicks: ticks, durationTicks: ticks)
        case .flash(let color, let durationTicks):
            let ticks = max(1, durationTicks)
            flash = Timed(value: color, remainingTicks: ticks, durationTicks: ticks)
        case .alpha(let value, let durationTicks):
            let ticks = max(1, durationTicks)
            let clamped = min(max(value, 0), 1)
            alpha = Timed(value: clamped, remainingTicks: ticks, durationTicks: ticks)
        case .cloaking(let value):
            let clamped = min(max(value, 0), 1)
            cloakingAlpha = Timed(value: clamped, remainingTicks: 2, durationTicks: 2)
        case .scale(let value, let durationTicks):
            let ticks = max(1, durationTicks)
            let clamped = simd_max(value, SIMD3<Float>(repeating: 0.01))
            scale = Timed(value: clamped, remainingTicks: ticks, durationTicks: ticks)
        case .facingYaw(let degrees, let durationTicks):
            let ticks = max(1, durationTicks)
            facingYawDegrees = Timed(value: degrees, remainingTicks: ticks, durationTicks: ticks)
        case .spriteRoll(let degrees, let durationTicks):
            let ticks = max(1, durationTicks)
            spriteRollDegrees = Timed(value: degrees, remainingTicks: ticks, durationTicks: ticks)
        case .spriteOffset(let offset, let durationTicks):
            let ticks = max(1, durationTicks)
            spriteOffset = Timed(value: offset, remainingTicks: ticks, durationTicks: ticks)
        case .outline(let color, let spread, let layers, let durationTicks):
            let ticks = max(1, durationTicks)
            let value = Outline(color: color, spread: max(spread, 0), layers: max(layers, 1))
            outline = Timed(value: value, remainingTicks: ticks, durationTicks: ticks)
        case .fourWaySplit(let spread, let alpha, let durationTicks):
            let ticks = max(1, durationTicks)
            let value = FourWaySplit(spread: max(spread, 0), alpha: min(max(alpha, 0), 1))
            fourWaySplit = Timed(value: value, remainingTicks: ticks, durationTicks: ticks)
        case .shake(let amplitude, let durationTicks):
            let ticks = max(1, durationTicks)
            shake = Timed(value: amplitude, remainingTicks: ticks, durationTicks: ticks)
        case .afterimage(let style, let tint, let durationTicks):
            let ticks = max(1, durationTicks)
            pendingAfterimages.append(AfterimageRequest(style: style, tint: tint, durationTicks: ticks))
        }
    }

    mutating func tick() {
        Self.decay(&tint)
        Self.decay(&flash)
        Self.decay(&alpha)
        Self.decay(&cloakingAlpha)
        Self.decay(&scale)
        Self.decay(&facingYawDegrees)
        Self.decay(&spriteRollDegrees)
        Self.decay(&spriteOffset)
        Self.decay(&outline)
        Self.decay(&fourWaySplit)
        Self.decay(&shake)

        if shake != nil {
            shakeElapsedTicks += 1
        } else {
            shakeElapsedTicks = 0
        }
    }

    mutating func takePendingAfterimages() -> [AfterimageRequest] {
        guard !pendingAfterimages.isEmpty else {
            return []
        }
        let requests = pendingAfterimages
        pendingAfterimages.removeAll(keepingCapacity: true)
        return requests
    }

    private static func decay<Value>(_ channel: inout Timed<Value>?) {
        guard var current = channel else {
            return
        }
        current.remainingTicks -= 1
        channel = current.remainingTicks > 0 ? current : nil
    }
}
