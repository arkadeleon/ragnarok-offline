//
//  CharacterStatus.swift
//  RagnarokGame
//
//  Created by Leon Li on 2024/12/13.
//

import RagnarokConstants
import RagnarokNetwork
import RagnarokPackets

struct CharacterStatus {
    var hp = 0
    var maxHp = 0
    var sp = 0
    var maxSp = 0
    var ap = 0
    var maxAp = 0

    var baseLevel = 0
    var baseExp = 0
    var baseExpNext = 0

    var jobLevel = 0
    var jobExp = 0
    var jobExpNext = 0

    var weight = 0
    var maxWeight = 0

    var zeny = 0
    var manner = 0

    var str = 0
    var str2 = 0
    var str3 = 0
    var agi = 0
    var agi2 = 0
    var agi3 = 0
    var vit = 0
    var vit2 = 0
    var vit3 = 0
    var int = 0
    var int2 = 0
    var int3 = 0
    var dex = 0
    var dex2 = 0
    var dex3 = 0
    var luk = 0
    var luk2 = 0
    var luk3 = 0

    var pow = 0
    var pow2 = 0
    var pow3 = 0
    var sta = 0
    var sta2 = 0
    var sta3 = 0
    var wis = 0
    var wis2 = 0
    var wis3 = 0
    var spl = 0
    var spl2 = 0
    var spl3 = 0
    var con = 0
    var con2 = 0
    var con3 = 0
    var crt = 0
    var crt2 = 0
    var crt3 = 0

    var atk = 0
    var atk2 = 0
    var def = 0
    var def2 = 0
    var matk = 0
    var matk2 = 0
    var mdef = 0
    var mdef2 = 0
    var hit = 0
    var flee = 0
    var flee2 = 0
    var critical = 0
    var aspd = 0
    var statusPoint = 0

    var patk = 0
    var smatk = 0
    var res = 0
    var mres = 0
    var hplus = 0
    var crate = 0
    var traitPoint = 0

    var skillPoint = 0

    var attackRange = 0

    init() {
    }

    init(from character: CharacterInfo) {
        hp = character.hp
        maxHp = character.maxHp
        sp = character.sp
        maxSp = character.maxSp

        baseLevel = character.level
        baseExp = character.exp

        jobLevel = character.jobLevel
        jobExp = character.jobExp

        zeny = character.money

        str = character.str
        agi = character.agi
        vit = character.vit
        int = character.int
        dex = character.dex
        luk = character.luk
    }

    mutating func update(from basicStatus: CharacterBasicStatus) {
        str = basicStatus.str
        str3 = basicStatus.str3
        agi = basicStatus.agi
        agi3 = basicStatus.agi3
        vit = basicStatus.vit
        vit3 = basicStatus.vit3
        int = basicStatus.int
        int3 = basicStatus.int3
        dex = basicStatus.dex
        dex3 = basicStatus.dex3
        luk = basicStatus.luk
        luk3 = basicStatus.luk3

        atk = basicStatus.atk
        atk2 = basicStatus.atk2
        def = basicStatus.def
        def2 = basicStatus.def2
        matk = basicStatus.matk
        matk2 = basicStatus.matk2
        mdef = basicStatus.mdef
        mdef2 = basicStatus.mdef2
        hit = basicStatus.hit
        flee = basicStatus.flee
        flee2 = basicStatus.flee2
        critical = basicStatus.critical
        aspd = basicStatus.aspd
        statusPoint = basicStatus.statusPoint
    }

    mutating func update(property: StatusProperty, value: Int) {
        switch property {
        case .hp:
            hp = value
        case .maxhp:
            maxHp = value
        case .sp:
            sp = value
        case .maxsp:
            maxSp = value
        case .ap:
            ap = value
        case .maxap:
            maxAp = value
        case .baselevel:
            baseLevel = value
        case .baseexp:
            baseExp = value
        case .nextbaseexp:
            baseExpNext = value
        case .joblevel:
            jobLevel = value
        case .jobexp:
            jobExp = value
        case .nextjobexp:
            jobExpNext = value
        case .weight:
            weight = value
        case .maxweight:
            maxWeight = value
        case .zeny:
            zeny = value
        case .manner:
            manner = value
        case .str:
            str = value
        case .agi:
            agi = value
        case .vit:
            vit = value
        case .int:
            int = value
        case .dex:
            dex = value
        case .luk:
            luk = value
        case .ustr:
            str3 = value
        case .uagi:
            agi3 = value
        case .uvit:
            vit3 = value
        case .uint:
            int3 = value
        case .udex:
            dex3 = value
        case .uluk:
            luk3 = value
        case .pow:
            pow = value
        case .sta:
            sta = value
        case .wis:
            wis = value
        case .spl:
            spl = value
        case .con:
            con = value
        case .crt:
            crt = value
        case .upow:
            pow3 = value
        case .usta:
            sta3 = value
        case .uwis:
            wis3 = value
        case .uspl:
            spl3 = value
        case .ucon:
            con3 = value
        case .ucrt:
            crt3 = value
        case .atk1:
            atk = value
        case .atk2:
            atk2 = value
        case .def1:
            def = value
        case .def2:
            def2 = value
        case .matk1:
            matk = value
        case .matk2:
            matk2 = value
        case .mdef1:
            mdef = value
        case .mdef2:
            mdef2 = value
        case .hit:
            hit = value
        case .flee1:
            flee = value
        case .flee2:
            flee2 = value
        case .critical:
            critical = value
        case .aspd:
            aspd = value
        case .statuspoint:
            statusPoint = value
        case .patk:
            patk = value
        case .smatk:
            smatk = value
        case .res:
            res = value
        case .mres:
            mres = value
        case .hplus:
            hplus = value
        case .crate:
            crate = value
        case .traitpoint:
            traitPoint = value
        case .skillpoint:
            skillPoint = value
        default:
            break
        }
    }

    mutating func update(property: StatusProperty, value: Int, value2: Int) {
        switch property {
        case .str:
            str = value
            str2 = value2
        case .agi:
            agi = value
            agi2 = value2
        case .vit:
            vit = value
            vit2 = value2
        case .int:
            int = value
            int2 = value2
        case .dex:
            dex = value
            dex2 = value2
        case .luk:
            luk = value
            luk2 = value2
        case .pow:
            pow = value
            pow2 = value2
        case .sta:
            sta = value
            sta2 = value2
        case .wis:
            wis = value
            wis2 = value2
        case .spl:
            spl = value
            spl2 = value2
        case .con:
            con = value
            con2 = value2
        case .crt:
            crt = value
            crt2 = value2
        default:
            break
        }
    }

    mutating func update(from packet: PACKET_ZC_ATTACK_RANGE) {
        attackRange = Int(packet.currentAttRange)
    }
}
