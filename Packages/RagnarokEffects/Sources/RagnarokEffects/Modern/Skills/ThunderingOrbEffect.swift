//
//  ThunderingOrbEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Curved Bezier throw for Thundering Orb (`ef_unk_2441`).
@MainActor
public final class ThunderingOrbEffect: BezierArcThrowEffect {
    public override var strPath: String {
        "DRUID\\KR_THUNDERING_ORB\\thundering_orb_orb\\thundering_orb_small.str"
    }
}
