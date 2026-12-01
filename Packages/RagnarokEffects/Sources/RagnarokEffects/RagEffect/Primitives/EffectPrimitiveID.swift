//
//  EffectPrimitiveID.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/24.
//

/// Primitive type identifier used by `EffectPrimitive`, covering named `pp_*` constants
/// as well as unnamed numeric primitive IDs dispatched by `RagEffect`.
struct EffectPrimitiveID: RawRepresentable, Hashable, Comparable, Sendable, ExpressibleByIntegerLiteral {
    let rawValue: Int

    init(rawValue: Int) {
        self.rawValue = rawValue
    }

    init(integerLiteral value: Int) {
        self.rawValue = value
    }

    static func < (lhs: EffectPrimitiveID, rhs: EffectPrimitiveID) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension EffectPrimitiveID {
    static let pp_2dtexture = EffectPrimitiveID(rawValue: 0)
    static let pp_2dtextureorbit = EffectPrimitiveID(rawValue: 1)
    static let pp_2dquad = EffectPrimitiveID(rawValue: 2)
    static let pp_2dflash = EffectPrimitiveID(rawValue: 3)
    static let pp_2dcircle = EffectPrimitiveID(rawValue: 4)
    static let pp_3dparticle = EffectPrimitiveID(rawValue: 5)
    static let pp_3dparticlegravity = EffectPrimitiveID(rawValue: 6)
    static let pp_3dparticleorbit = EffectPrimitiveID(rawValue: 7)
    static let pp_3dparticlespline = EffectPrimitiveID(rawValue: 8)
    static let pp_3dquadhorn = EffectPrimitiveID(rawValue: 9)
    static let pp_3dspline = EffectPrimitiveID(rawValue: 10)
    static let pp_3dspiral = EffectPrimitiveID(rawValue: 11)
    static let pp_3dcircle = EffectPrimitiveID(rawValue: 12)
    static let pp_3dcylinder = EffectPrimitiveID(rawValue: 13)
    static let pp_3dsphere = EffectPrimitiveID(rawValue: 14)
    static let pp_3dtexture = EffectPrimitiveID(rawValue: 15)
    static let pp_3dcrosstexture = EffectPrimitiveID(rawValue: 16)
    static let pp_3dcylinderhalf = EffectPrimitiveID(rawValue: 18)
    static let pp_3dflash = EffectPrimitiveID(rawValue: 19)
    static let pp_3dline = EffectPrimitiveID(rawValue: 20)
    static let pp_3dparticle_nomaster = EffectPrimitiveID(rawValue: 21)
    static let pp_3dtexture_nomaster = EffectPrimitiveID(rawValue: 22)
    static let pp_3dcasting = EffectPrimitiveID(rawValue: 23)
    static let pp_3dcasting_2 = EffectPrimitiveID(rawValue: 24)
    static let pp_3dcasting_3 = EffectPrimitiveID(rawValue: 25)
    static let pp_mapparticle = EffectPrimitiveID(rawValue: 27)
    static let pp_gi_3 = EffectPrimitiveID(rawValue: 34)
    static let pp_grandcross2 = EffectPrimitiveID(rawValue: 37)
    static let pp_linelink = EffectPrimitiveID(rawValue: 38)
    static let pp_sakura = EffectPrimitiveID(rawValue: 40)
    static let pp_shieldboomerang = EffectPrimitiveID(rawValue: 42)
    static let pp_intimidate = EffectPrimitiveID(rawValue: 43)
    static let pp_teihit2 = EffectPrimitiveID(rawValue: 45)
    static let pp_bottom = EffectPrimitiveID(rawValue: 47)
    static let pp_bottom2 = EffectPrimitiveID(rawValue: 48)
    static let pp_bottomout = EffectPrimitiveID(rawValue: 49)
    static let pp_pokjuk = EffectPrimitiveID(rawValue: 52)
    static let pp_throwitem = EffectPrimitiveID(rawValue: 53)
    static let pp_chemicalprotection = EffectPrimitiveID(rawValue: 54)
    static let pp_chemical2 = EffectPrimitiveID(rawValue: 55)
    static let pp_chemical3 = EffectPrimitiveID(rawValue: 56)
    static let pp_firstaid = EffectPrimitiveID(rawValue: 58)
    static let pp_particle_up = EffectPrimitiveID(rawValue: 59)
    static let pp_guard = EffectPrimitiveID(rawValue: 61)
    static let pp_wind = EffectPrimitiveID(rawValue: 62)
    static let pp_rect_up = EffectPrimitiveID(rawValue: 64)
    static let pp_3dcasting_4 = EffectPrimitiveID(rawValue: 65)
    static let pp_forest = EffectPrimitiveID(rawValue: 66)
    static let pp_asuracasting = EffectPrimitiveID(rawValue: 68)
    static let pp_hitline = EffectPrimitiveID(rawValue: 70)
    static let pp_blind = EffectPrimitiveID(rawValue: 71)
    static let pp_magnum2 = EffectPrimitiveID(rawValue: 73)
    static let pp_slash1 = EffectPrimitiveID(rawValue: 75)
    static let pp_saintwing = EffectPrimitiveID(rawValue: 76)
    static let pp_spherewind = EffectPrimitiveID(rawValue: 77)
    static let pp_colorpaper = EffectPrimitiveID(rawValue: 78)
    static let pp_ghost = EffectPrimitiveID(rawValue: 84)
    static let pp_superangel = EffectPrimitiveID(rawValue: 85)
    static let pp_rect_up2 = EffectPrimitiveID(rawValue: 90)
    static let pp_spherewind2 = EffectPrimitiveID(rawValue: 91)
    static let pp_rainbow = EffectPrimitiveID(rawValue: 93)
    static let pp_peong = EffectPrimitiveID(rawValue: 94)
    static let pp_effecttexture2 = EffectPrimitiveID(rawValue: 95)
    static let pp_peongup = EffectPrimitiveID(rawValue: 96)
    static let pp_tanji2 = EffectPrimitiveID(rawValue: 97)
    static let pp_doublegumgang = EffectPrimitiveID(rawValue: 99)
    static let pp_hitline3 = EffectPrimitiveID(rawValue: 100)
    static let pp_electric = EffectPrimitiveID(rawValue: 101)
    static let pp_electric2 = EffectPrimitiveID(rawValue: 102)
    static let pp_halfsphere = EffectPrimitiveID(rawValue: 104)
    static let pp_attackenergy2 = EffectPrimitiveID(rawValue: 106)
    static let pp_3dcasting_5 = EffectPrimitiveID(rawValue: 107)
    static let pp_flowercast = EffectPrimitiveID(rawValue: 108)
    static let pp_soullink = EffectPrimitiveID(rawValue: 109)
    static let pp_heal_low = EffectPrimitiveID(rawValue: 110)
    static let pp_soulparticle = EffectPrimitiveID(rawValue: 111)
    static let pp_hermode = EffectPrimitiveID(rawValue: 114)
    static let pp_shieldboomerang3 = EffectPrimitiveID(rawValue: 116)
    static let pp_3dquadhorn2 = EffectPrimitiveID(rawValue: 117)
    static let pp_aciddemon = EffectPrimitiveID(rawValue: 118)
    static let pp_sma = EffectPrimitiveID(rawValue: 120)
    static let pp_sma2 = EffectPrimitiveID(rawValue: 121)
    static let pp_twilight = EffectPrimitiveID(rawValue: 123)
    static let pp_kouenka = EffectPrimitiveID(rawValue: 124)
    static let pp_stin4 = EffectPrimitiveID(rawValue: 125)
    static let pp_bubble_drop = EffectPrimitiveID(rawValue: 127)
    static let pp_effecttexture_ani = EffectPrimitiveID(rawValue: 128)
}
