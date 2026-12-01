//
//  WindBombEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Curved Bezier throw for Wind Bomb (`ef_unk_2468`).
final class WindBombEffect: BezierArcThrowEffect {
    override var strPath: String {
        "DRUID\\DR_WIND_BOMB\\wind_bomb_tornado\\wind_bomb_tornado.str"
    }
}
