//
//  CombatText.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/5/31.
//

import Foundation
import RagnarokConstants
import RagnarokEffects
import RagnarokRendering
import simd

final class CombatText {
    struct Target: Sendable {
        let objectID: GameObjectID
        let initialWorldPosition: SIMD3<Float>
        let isPlayer: Bool
    }

    enum Kind: Sendable, Equatable {
        case hpRecovery
        case spRecovery
        case miss
        case damage
        case combo
        case finalCombo
        case effect(color: SIMD4<Float>)

        init?(effectID: EffectID) {
            switch effectID {
            case .ef_hptime, .ef_green_number:
                self = .effect(color: [0, 1, 0, 1])
            case .ef_sptime, .ef_blue_number:
                self = .effect(color: [0, 0, 1, 1])
            case .ef_red_number:
                self = .effect(color: [1, 0, 0, 1])
            case .ef_purple_number:
                self = .effect(color: [1, 0, 1, 1])
            case .ef_black_number:
                self = .effect(color: [0, 0, 0, 1])
            case .ef_white_number:
                self = .effect(color: [1, 1, 1, 1])
            case .ef_yellow_number:
                self = .effect(color: [1, 1, 0, 1])
            case .ef_pink_number:
                self = .effect(color: [1, 0x55 / 255.0, 0xB1 / 255.0, 1])
            default:
                return nil
            }
        }

        var isCombo: Bool {
            self == .combo || self == .finalCombo
        }
    }

    private static let effectToWorldScale: Float = 0.2
    private static let numberScaleFactor: Float = 0.8

    let target: CombatText.Target
    let amount: Int
    let kind: CombatText.Kind
    let delayTicks: Int
    let durationTicks: Int

    private var totalTicks: Int = 0
    private var lockedOrigin: SIMD3<Float>?
    private var lockedDrift: SIMD3<Float>?

    private(set) var worldPosition: SIMD3<Float>
    private(set) var scale: Float = 0
    private(set) var alpha: Float = 0
    private(set) var isVisible: Bool = false

    var isStarted: Bool {
        totalTicks > 0 && totalTicks >= delayTicks
    }

    var elapsedTicks: Int {
        totalTicks - delayTicks
    }

    var isExpired: Bool {
        elapsedTicks > durationTicks
    }

    var color: SIMD4<Float> {
        switch kind {
        case .hpRecovery:
            [0, 1, 0, 1]
        case .spRecovery:
            [0.13, 0.19, 0.75, 1]
        case .miss, .damage:
            target.isPlayer ? [1, 0, 0, 1] : [1, 1, 1, 1]
        case .combo, .finalCombo:
            [0.9, 0.9, 0.15, 1]
        case .effect(let color):
            color
        }
    }

    init(
        target: CombatText.Target,
        amount: Int,
        kind: CombatText.Kind? = nil,
        delay: TimeInterval
    ) {
        let resolvedKind = kind ?? (amount == 0 ? .miss : .damage)

        self.target = target
        self.amount = amount
        self.kind = resolvedKind
        self.delayTicks = max(0, Int((delay * FrameTimer.defaultTickRate).rounded()))
        self.durationTicks = switch resolvedKind {
        case .damage:
            70
        case .miss:
            80
        case .hpRecovery, .spRecovery, .effect, .combo, .finalCombo:
            120
        }
        self.worldPosition = target.initialWorldPosition
    }

    func stepOneTick(anchor: SIMD3<Float>, cameraAzimuth: Float) {
        totalTicks += 1

        guard elapsedTicks >= 0, elapsedTicks <= durationTicks else {
            isVisible = false
            return
        }

        if lockedOrigin == nil {
            lockedOrigin = anchor
        }
        if lockedDrift == nil {
            lockedDrift = makeDrift(azimuth: cameraAzimuth)
        }

        let origin = lockedOrigin ?? anchor
        let elapsed = Float(elapsedTicks)
        let s = Self.effectToWorldScale

        let nextWorldPosition: SIMD3<Float>
        let nextScale: Float
        let nextAlpha: Float

        switch kind {
        case .damage:
            let drift = lockedDrift ?? .zero
            let horizontalDistance = (elapsed / 3.0 + 3.0) * s
            let heightOffset = (4.0 + (2.0 - elapsed / 30.0) * elapsed) * s
            nextWorldPosition = [
                origin.x + drift.x * horizontalDistance,
                origin.y + heightOffset,
                origin.z + drift.z * horizontalDistance,
            ]
            nextScale = max(5.0 - elapsed * 0.24, 1.2) * Self.numberScaleFactor
            nextAlpha = max(0, (250.0 - elapsed * 3.4) / 255.0)

        case .miss:
            let heightOffset = (12.0 + elapsed * 0.54) * s
            nextWorldPosition = [
                origin.x,
                origin.y + heightOffset,
                origin.z,
            ]
            nextScale = 0.5
            nextAlpha = max(0, (250.0 - elapsed * 3.0) / 255.0)

        case .hpRecovery, .spRecovery, .effect:
            let heightOffset = (12.0 + elapsed * 0.18) * s
            nextWorldPosition = [
                origin.x,
                origin.y + heightOffset,
                origin.z,
            ]
            nextScale = max(5.0 - elapsed * 0.24, 1.0) * Self.numberScaleFactor
            nextAlpha = max(0, (250.0 - elapsed * 2.0) / 255.0)

        case .combo, .finalCombo:
            let heightOffset = (27.0 + elapsed * 0.1) * s
            nextWorldPosition = [
                origin.x,
                origin.y + heightOffset,
                origin.z,
            ]
            nextScale = min(elapsed * (elapsed + 1.0) * 0.09, 3.0)
            let fade: Float = elapsed > 90.0 ? (elapsed - 90.0) * 8.0 : 0
            nextAlpha = max(0, (250.0 - fade) / 255.0)
        }

        guard nextScale > 0, nextAlpha > 0 else {
            isVisible = false
            return
        }

        worldPosition = nextWorldPosition
        scale = nextScale
        alpha = nextAlpha
        isVisible = true
    }

    /// Locks the horizontal drift direction relative to the camera azimuth at spawn time.
    private func makeDrift(azimuth: Float) -> SIMD3<Float> {
        let cosAngle = cos(azimuth)
        let sinAngle = sin(azimuth)
        let localDrift = SIMD2<Float>(0.8, -0.8)
        let worldDrift = SIMD2<Float>(
            localDrift.x * cosAngle - localDrift.y * sinAngle,
            localDrift.x * sinAngle + localDrift.y * cosAngle
        )
        return [worldDrift.x, 0, worldDrift.y]
    }
}
