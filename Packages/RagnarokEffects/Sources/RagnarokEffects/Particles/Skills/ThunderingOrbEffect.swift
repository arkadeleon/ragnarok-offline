//
//  ThunderingOrbEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Curved Bezier throw for Thundering Orb (`ef_kr_thundering_orb`).
final class ThunderingOrbEffect: BezierArcThrowEffect {
    override var strPath: String {
        "DRUID\\KR_THUNDERING_ORB\\thundering_orb_orb\\thundering_orb_small.str"
    }
}
