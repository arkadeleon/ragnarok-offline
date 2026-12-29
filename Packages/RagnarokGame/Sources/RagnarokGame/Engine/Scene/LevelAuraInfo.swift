//
//  LevelAuraInfo.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/1.
//

import RagnarokConstants
import RagnarokEffects
import RagnarokNetwork
import RagnarokSprites

enum LevelAura: Equatable, Sendable {
    case level99
    case level150
    case level160
    case level185
    case level4th

    var effectIDs: (primary: EffectID, secondary: EffectID) {
        switch self {
        case .level99:
            (.ef_level99, .ef_level99_orb1)
        case .level150:
            (.ef_level150, .ef_level150_sub)
        case .level160:
            (.ef_level160, .ef_level160_sub)
        case .level185:
            (.ef_level185, .ef_level185_sub)
        case .level4th:
            (.ef_level4th, .ef_level4th_sub)
        }
    }

    static func aura(
        forJob job: Int,
        objectType: MapObjectType,
        baseLevel: Int,
        isDead: Bool,
        effectState: StatusChangeOption
    ) -> LevelAura? {
        guard !isDead,
              !effectState.contains(.hide),
              !effectState.contains(.cloak),
              !effectState.contains(.invisible) else {
            return nil
        }

        guard objectType == .pc || objectType == .hom else {
            return nil
        }

        let spriteJob = SpriteJob(rawValue: job)

        if spriteJob.isHomunculus {
            if baseLevel >= 275 {
                return .level150
            }
            if baseLevel >= 99, !spriteJob.isHomunculusS {
                return .level99
            }
            return nil
        }

        guard spriteJob.isPlayer else {
            return nil
        }

        if spriteJob.isFourthJob {
            return baseLevel >= 275 ? .level4th : nil
        }

        if spriteJob.isThirdJob {
            return baseLevel >= 200 ? .level185 : nil
        }

        if spriteJob.isSuperNovice2 || spriteJob.isExpandedUpperJob || spriteJob.isDoram {
            return baseLevel >= 200 ? .level160 : nil
        }

        return baseLevel >= 99 ? .level99 : nil
    }
}

private extension SpriteJob {
    var isFourthJob: Bool {
        switch rawValue {
        case 4252...4281, 4302...4316: true
        default: false
        }
    }

    var isThirdJob: Bool {
        switch rawValue {
        case 4054...4112, 4332...4344: true
        default: false
        }
    }

    var isSuperNovice2: Bool {
        (4190...4193).contains(rawValue)
    }

    var isExpandedUpperJob: Bool {
        switch rawValue {
        case 4211...4216, 4223, 4224, 4229, 4239...4248: true
        default: false
        }
    }

    var isHomunculusS: Bool {
        (6048...6052).contains(rawValue)
    }
}
