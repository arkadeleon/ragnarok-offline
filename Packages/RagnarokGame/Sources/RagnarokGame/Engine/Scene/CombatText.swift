//
//  CombatText.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/5/31.
//

import Foundation
import RagnarokConstants
import RagnarokEffects
import simd

final class CombatText: Sendable {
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

    let creationTime: TimeInterval
    let target: CombatText.Target
    let amount: Int
    let kind: CombatText.Kind
    let delay: TimeInterval

    var startTime: TimeInterval {
        creationTime + delay
    }

    var duration: TimeInterval {
        switch kind {
        case .hpRecovery, .spRecovery, .damage, .effect:
            1.5
        case .miss:
            0.8
        case .combo, .finalCombo:
            3.0
        }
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
        creationTime: TimeInterval,
        target: CombatText.Target,
        amount: Int,
        kind: CombatText.Kind? = nil,
        delay: TimeInterval
    ) {
        self.creationTime = creationTime
        self.target = target
        self.amount = amount
        self.kind = kind ?? (amount == 0 ? .miss : .damage)
        self.delay = delay
    }

    func isExpired(atTime time: TimeInterval) -> Bool {
        time - startTime > duration + 1
    }
}
