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

    let target: CombatText.Target
    let amount: Int
    let kind: CombatText.Kind
    let delayTicks: Int
    let durationTicks: Int

    private var totalTicks: Int = 0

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
        elapsedTicks > durationTicks + Int(FrameTimer.defaultTickRate)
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
        let duration: TimeInterval = switch resolvedKind {
        case .hpRecovery, .spRecovery, .damage, .effect:
            1.5
        case .miss:
            0.8
        case .combo, .finalCombo:
            3.0
        }

        self.target = target
        self.amount = amount
        self.kind = resolvedKind
        self.delayTicks = max(0, Int((delay * FrameTimer.defaultTickRate).rounded()))
        self.durationTicks = max(1, Int((duration * FrameTimer.defaultTickRate).rounded()))
        self.worldPosition = target.initialWorldPosition
    }

    func stepOneTick(anchor: SIMD3<Float>, cameraAzimuth: Float) {
        totalTicks += 1

        guard elapsedTicks >= 0, durationTicks > 0 else {
            isVisible = false
            return
        }

        let t = Float(elapsedTicks) / Float(durationTicks)
        guard t >= 0, t < 1 else {
            isVisible = false
            return
        }

        if kind == .combo, t > 0.15 {
            isVisible = false
            return
        }

        let nextScale: Float
        let nextWorldPosition: SIMD3<Float>
        switch kind {
        case .hpRecovery, .spRecovery, .effect:
            nextScale = max((1 - t * 2) * 3, 0.8)
            nextWorldPosition = [
                anchor.x,
                anchor.y + 2 + (t < 0.4 ? 0 : (t - 0.4) * 5),
                anchor.z,
            ]
        case .miss:
            nextScale = 0.5
            nextWorldPosition = [
                anchor.x,
                anchor.y + 3.5 + 7 * t,
                anchor.z,
            ]
        case .damage:
            nextScale = 4 * (1 - t)
            let drift = drift(azimuth: cameraAzimuth) * t
            nextWorldPosition = [
                anchor.x + drift.x,
                anchor.y + 2 + sin(-.pi / 2 + (.pi * (0.5 + 1.5 * t))) * 5,
                anchor.z + drift.z,
            ]
        case .combo, .finalCombo:
            nextScale = min(t, 0.05) * 70
            nextWorldPosition = [
                anchor.x,
                anchor.y + 7 + t,
                anchor.z,
            ]
        }

        guard nextScale > 0 else {
            isVisible = false
            return
        }

        worldPosition = nextWorldPosition
        scale = nextScale
        alpha = 1 - t
        isVisible = true
    }

    /// Damage numbers slide away from the camera's lower left.
    private func drift(azimuth: Float) -> SIMD3<Float> {
        let cosAngle = cos(azimuth)
        let sinAngle = sin(azimuth)
        let localDrift = SIMD2<Float>(4, -4)
        let worldDrift = SIMD2<Float>(
            localDrift.x * cosAngle - localDrift.y * sinAngle,
            localDrift.x * sinAngle + localDrift.y * cosAngle
        )
        return [worldDrift.x, 0, worldDrift.y]
    }
}
