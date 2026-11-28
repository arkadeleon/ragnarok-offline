//
//  MapEffectScript.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokLua
import RagnarokResources
import simd

final public class MapEffectScript: Resource {
    public struct EmitterInfo: Equatable, Sendable {
        public let index: Int
        public var velocityMin: SIMD3<Float>?
        public var velocityMax: SIMD3<Float>?
        public var acceleration: SIMD3<Float>?
        public var position: SIMD3<Float>?
        public var spread: SIMD3<Float>?
        public var color: SIMD4<UInt8>?
        public var rateMin: Float?
        public var rateMax: Float?
        public var scaleMin: Float?
        public var scaleMax: Float?
        public var lifeMin: Float?
        public var lifeMax: Float?
        public var texturePath: String?
        public var particleSpeed: Float?
        public var sourceBlend: Int32?
        public var destinationBlend: Int32?
        public var count: Int?
        public var depthTest: Bool?
        public var usesWorldOrientation: Bool?
        public var rotation: SIMD3<Float>?
        public var fixedAlpha: Bool?
        public var width: Float?
        public var height: Float?
        public var resetsParticles: Bool = false
    }

    public struct MagicFloorInfo: Equatable, Sendable {
        public let index: Int
        public var areaSize: Float?
        public var scaleParameter: Float?
        public var baseAngle: Double?
        public var rotationParameter: Float?
        public var baseAlpha: Double?
        public var fadeAlpha: Double?
        public var heights: [Int : Float] = [:]
        public var resetsParticles: Bool = false
    }

    public struct EvilsPawInfo: Equatable, Sendable {
        public let index: Int
        public var offset: SIMD3<Float>?
        public var size: Int?
        public var frameDelay: Int?
        public var resetsParticles: Bool = false
    }

    public struct OtherEffectInfo: Equatable, Sendable {
        public let effectID: Int
        public let index: Int
        public var areaSize: Float?
        public var scaleParameter: Float?
        public var baseAngle: Double?
        public var rotationParameter: Float?
        public var baseAlpha: Double?
        public var fadeAlpha: Double?
        public var heights: [Int : Float] = [:]
        public var resetsParticles: Bool = false
    }

    public struct EZ2STRInfo: Equatable, Sendable {
        public let index: Int
        public var strPath: String?
        public var renderFlags: UInt32?
        public var scale: Float?
        public var alpha: Float?
    }

    public struct WindEffectInfo: Equatable, Sendable {
        public let index: Int
        public var position: SIMD3<Float>?
        public var ringCount: UInt16?
        public var color: SIMD4<UInt8>?
        public var particleScale: Float?
        public var width: Float?
        public var height: Float?
        public var angleSpeed: Float?
        public var arcLength: UInt16?
        public var rotation: SIMD3<Float>?
        public var sourceBlend: Int32?
        public var destinationBlend: Int32?
        public var texturePath: String?
        public var resetsParticles: Bool = false
    }

    public let version: Int
    public let emitters: [EmitterInfo]
    public let animatedEmitters: [EmitterInfo]
    public let magicFloors: [MagicFloorInfo]
    public let evilsPaws: [EvilsPawInfo]
    public let otherEffects: [OtherEffectInfo]
    public let ez2strs: [EZ2STRInfo]
    public let windEffects: [WindEffectInfo]

    public var isEmpty: Bool {
        emitters.isEmpty
            && animatedEmitters.isEmpty
            && magicFloors.isEmpty
            && evilsPaws.isEmpty
            && otherEffects.isEmpty
            && ez2strs.isEmpty
            && windEffects.isEmpty
    }

    public init(
        version: Int = 0,
        emitters: [EmitterInfo] = [],
        animatedEmitters: [EmitterInfo] = [],
        magicFloors: [MagicFloorInfo] = [],
        evilsPaws: [EvilsPawInfo] = [],
        otherEffects: [OtherEffectInfo] = [],
        ez2strs: [EZ2STRInfo] = [],
        windEffects: [WindEffectInfo] = []
    ) {
        self.version = version
        self.emitters = emitters
        self.animatedEmitters = animatedEmitters
        self.magicFloors = magicFloors
        self.evilsPaws = evilsPaws
        self.otherEffects = otherEffects
        self.ez2strs = ez2strs
        self.windEffects = windEffects
    }

    public static func scriptName(forMapName mapName: String) -> String {
        var name = mapName
        if let atIndex = name.lastIndex(of: "@") {
            let offset = name.distance(from: name.startIndex, to: atIndex)
            if offset >= 4 {
                let start = name.index(name.startIndex, offsetBy: offset - 4)
                let end = name.index(start, offsetBy: 3)
                name.removeSubrange(start..<end)
            }
        }
        if let dotIndex = name.firstIndex(of: ".") {
            name = String(name[..<dotIndex])
        }
        return name
    }
}

extension ResourceManager {
    public func mapEffectScript(forMapName mapName: String) async -> MapEffectScript {
        let scriptName = MapEffectScript.scriptName(forMapName: mapName)
        guard !scriptName.isEmpty else {
            return MapEffectScript()
        }
        return await cachedResource(forIdentifier: "MapEffectScript.\(scriptName)") { [self] in
            let loader = MapEffectScriptLoader()
            return await loader.mapEffectScript(forScriptName: scriptName, using: self)
        }
    }
}

private struct MapEffectScriptLoader {
    private enum MessageID {
        static let setInit = 0
        static let setSpawnDir1 = 1
        static let setSpawnDir2 = 2
        static let setGravity = 3
        static let setPos = 4
        static let setEmitRadius = 5
        static let setColor = 6
        static let setEmitRate = 7
        static let setSize = 8
        static let setLifetime = 9
        static let setTexture = 10
        static let setSpeed = 11
        static let setSrcMode = 12
        static let setDestMode = 13
        static let setMaxParticle = 14
        static let setArea = 16
        static let setAngle = 17
        static let setRiseAngle = 18
        static let setAlpha = 19
        static let setFDA = 20
        static let setHeight0 = 21
        static let setHeight20 = 41
        static let setSize2 = 42
        static let setZEnable = 43
        static let setOffsetPos = 44
        static let setBillboardOff = 45
        static let setRotateAngle = 46
        static let setSTRFilename = 47
        static let setRenderFlag = 48
        static let setScaleRatio = 49
        static let setAlphaRatio = 50
        static let setEternity = 51
        static let setScale = 52
        static let setNumber = 53
    }

    private let utilityScriptNames = [
        "effectmsgid",
        "effectfunc",
        "EffectToolUtil_ver_2",
    ]

    func mapEffectScript(forScriptName scriptName: String, using resourceManager: ResourceManager) async -> MapEffectScript {
        guard let mapScript = await resourceManager.script(at: ["EffectTool", scriptName]) else {
            return MapEffectScript()
        }

        let context = LuaContext()

        do {
            try context.evaluate("""
            __recordedMapEffectCalls = {}
            local function __record(kind, ...)
                local entry = { kind, ... }
                __recordedMapEffectCalls[#__recordedMapEffectCalls + 1] = entry
            end
            function SetEmitterInfo(...) __record("emitter", ...) end
            function SetMagicFloorInfo(...) __record("magicFloor", ...) end
            function SetEvilsPawInfo(...) __record("evilsPaw", ...) end
            function SetOtherEffectInfo(...) __record("other", ...) end
            function SetAnimatedEmitterInfo(...) __record("animatedEmitter", ...) end
            function SetEZ2STRInfo(...) __record("ez2str", ...) end
            function SetWindEffectInfo(...) __record("wind", ...) end
            function GetRecordedMapEffectCalls()
                return __recordedMapEffectCalls
            end
            """)
        } catch {
            logger.warning("\(error)")
            return MapEffectScript()
        }

        for utilityName in utilityScriptNames {
            guard let script = await resourceManager.script(at: ["EffectTool", utilityName]) else {
                continue
            }
            do {
                try context.load(script)
            } catch {
                logger.warning("\(error)")
            }
        }

        do {
            try context.load(mapScript)
        } catch {
            logger.warning("\(error)")
            return MapEffectScript()
        }

        let versionKey = emitterKey(scriptName, suffix: "effect_version")
        let emitterInfoKey = emitterKey(scriptName, suffix: "emitterInfo")
        let hasVersion = call("IsExistValue", with: [.string(versionKey)], in: context).booleanValue ?? false
        let hasEmitter = call("IsExistValue", with: [.string(emitterInfoKey)], in: context).booleanValue ?? false
        guard hasVersion || hasEmitter else {
            return MapEffectScript()
        }

        let version = call("GetValue", with: [.string(versionKey)], in: context).intValue ?? 0
        switch version {
        case 0, 1:
            _ = call("ReadEmitterInfoz_ver_1_0", with: [.string(emitterInfoKey)], in: context)
            _ = call("ReadEffectInfoz", with: [.string(effectFunctionName(scriptName))], in: context)
        case 2:
            _ = call("ReadEmitterInfoz", with: [.string(emitterInfoKey)], in: context)
            _ = call("ReadMagicFloorInfoz", with: [.string(emitterKey(scriptName, suffix: "magicfloorInfo"))], in: context)
            _ = call("ReadEvilsPawInfoz", with: [.string(emitterKey(scriptName, suffix: "evilsPawInfo"))], in: context)
            _ = call("ReadAnimatedEmitterInfoz", with: [.string(emitterKey(scriptName, suffix: "animatedEmitterInfo"))], in: context)
            _ = call("ReadEZ2STRInfoz", with: [.string(emitterKey(scriptName, suffix: "ez2strInfo"))], in: context)
            _ = call("ReadWindEffectInfoz", with: [.string(emitterKey(scriptName, suffix: "windEffectInfo"))], in: context)
        default:
            break
        }

        let recordedCalls = call("GetRecordedMapEffectCalls", with: [], in: context).arrayValue ?? []
        return decode(calls: recordedCalls, version: version)
    }

    private func decode(calls: [LuaValue], version: Int) -> MapEffectScript {
        var emittersByIndex: [Int : MapEffectScript.EmitterInfo] = [:]
        var animatedEmittersByIndex: [Int : MapEffectScript.EmitterInfo] = [:]
        var magicFloorsByIndex: [Int : MapEffectScript.MagicFloorInfo] = [:]
        var evilsPawsByIndex: [Int : MapEffectScript.EvilsPawInfo] = [:]
        var otherEffectsByKey: [OtherEffectKey : MapEffectScript.OtherEffectInfo] = [:]
        var ez2strsByIndex: [Int : MapEffectScript.EZ2STRInfo] = [:]
        var windEffectsByIndex: [Int : MapEffectScript.WindEffectInfo] = [:]

        for callValue in calls {
            guard let args = callValue.arrayValue,
                  args.count >= 3,
                  let kind = args[0].stringValue else {
                continue
            }

            switch kind {
            case "emitter":
                guard let index = args[1].intValue, let key = args[2].intValue else {
                    continue
                }
                var info = emittersByIndex[index] ?? MapEffectScript.EmitterInfo(index: index)
                applyEmitterMessage(key: key, args: args, to: &info, supportsExtendedFields: true)
                emittersByIndex[index] = info

            case "animatedEmitter":
                guard let index = args[1].intValue, let key = args[2].intValue else {
                    continue
                }
                var info = animatedEmittersByIndex[index] ?? MapEffectScript.EmitterInfo(index: index)
                applyEmitterMessage(key: key, args: args, to: &info, supportsExtendedFields: false)
                animatedEmittersByIndex[index] = info

            case "magicFloor":
                guard let index = args[1].intValue, let key = args[2].intValue else {
                    continue
                }
                var info = magicFloorsByIndex[index] ?? MapEffectScript.MagicFloorInfo(index: index)
                applyMagicFloorMessage(key: key, valueArg: args.count > 3 ? args[3] : .nil, to: &info)
                magicFloorsByIndex[index] = info

            case "evilsPaw":
                guard let index = args[1].intValue, let key = args[2].intValue else {
                    continue
                }
                var info = evilsPawsByIndex[index] ?? MapEffectScript.EvilsPawInfo(index: index)
                applyEvilsPawMessage(key: key, args: args, to: &info)
                evilsPawsByIndex[index] = info

            case "other":
                guard args.count >= 4,
                      let effectID = args[1].intValue,
                      let index = args[2].intValue,
                      let key = args[3].intValue else {
                    continue
                }
                let lookupKey = OtherEffectKey(effectID: effectID, index: index)
                var info = otherEffectsByKey[lookupKey] ?? MapEffectScript.OtherEffectInfo(effectID: effectID, index: index)
                applyOtherEffectMessage(key: key, valueArg: args.count > 4 ? args[4] : .nil, to: &info)
                otherEffectsByKey[lookupKey] = info

            case "ez2str":
                guard let index = args[1].intValue, let key = args[2].intValue else {
                    continue
                }
                var info = ez2strsByIndex[index] ?? MapEffectScript.EZ2STRInfo(index: index)
                applyEZ2STRMessage(key: key, args: args, to: &info)
                ez2strsByIndex[index] = info

            case "wind":
                guard let index = args[1].intValue, let key = args[2].intValue else {
                    continue
                }
                var info = windEffectsByIndex[index] ?? MapEffectScript.WindEffectInfo(index: index)
                applyWindEffectMessage(key: key, args: args, to: &info)
                windEffectsByIndex[index] = info

            default:
                break
            }
        }

        return MapEffectScript(
            version: version,
            emitters: emittersByIndex.values.sorted { $0.index < $1.index },
            animatedEmitters: animatedEmittersByIndex.values.sorted { $0.index < $1.index },
            magicFloors: magicFloorsByIndex.values.sorted { $0.index < $1.index },
            evilsPaws: evilsPawsByIndex.values.sorted { $0.index < $1.index },
            otherEffects: otherEffectsByKey.values.sorted {
                $0.effectID != $1.effectID ? $0.effectID < $1.effectID : $0.index < $1.index
            },
            ez2strs: ez2strsByIndex.values.sorted { $0.index < $1.index },
            windEffects: windEffectsByIndex.values.sorted { $0.index < $1.index }
        )
    }

    private struct OtherEffectKey: Hashable {
        let effectID: Int
        let index: Int
    }

    private func applyEmitterMessage(
        key: Int,
        args: [LuaValue],
        to info: inout MapEffectScript.EmitterInfo,
        supportsExtendedFields: Bool
    ) {
        switch key {
        case MessageID.setInit:
            info.resetsParticles = true
        case MessageID.setSpawnDir1, MessageID.setSpawnDir2, MessageID.setGravity, MessageID.setPos, MessageID.setEmitRadius:
            guard args.count >= 6,
                  let x = args[3].numberValue,
                  let y = args[4].numberValue,
                  let z = args[5].numberValue else {
                return
            }
            let vector = SIMD3<Float>(Float(x), Float(y), Float(z))
            switch key {
            case MessageID.setSpawnDir1: info.velocityMin = vector
            case MessageID.setSpawnDir2: info.velocityMax = vector
            case MessageID.setGravity: info.acceleration = vector
            case MessageID.setPos: info.position = vector
            case MessageID.setEmitRadius: info.spread = vector
            default: break
            }
        case MessageID.setColor:
            guard args.count >= 7,
                  let r = args[3].intValue,
                  let g = args[4].intValue,
                  let b = args[5].intValue,
                  let a = args[6].intValue else {
                return
            }
            info.color = SIMD4<UInt8>(
                UInt8(clamping: min(r, 255)),
                UInt8(clamping: min(g, 255)),
                UInt8(clamping: min(b, 255)),
                UInt8(clamping: min(a, 255))
            )
        case MessageID.setEmitRate, MessageID.setSize, MessageID.setLifetime:
            guard args.count >= 5,
                  let minimum = args[3].numberValue,
                  let maximum = args[4].numberValue else {
                return
            }
            switch key {
            case MessageID.setEmitRate:
                info.rateMin = Float(minimum)
                info.rateMax = Float(maximum)
            case MessageID.setSize:
                info.scaleMin = Float(minimum)
                info.scaleMax = Float(maximum)
            case MessageID.setLifetime:
                info.lifeMin = Float(minimum)
                info.lifeMax = Float(maximum)
            default:
                break
            }
        case MessageID.setTexture:
            if args.count >= 4, let texture = args[3].stringValue {
                info.texturePath = texture
            }
        case MessageID.setSpeed:
            if args.count >= 4, let speed = args[3].numberValue {
                info.particleSpeed = Float(speed)
            }
        case MessageID.setSrcMode:
            if args.count >= 4, let mode = args[3].intValue {
                info.sourceBlend = Int32(mode)
            }
        case MessageID.setDestMode:
            if args.count >= 4, let mode = args[3].intValue {
                info.destinationBlend = Int32(mode)
            }
        case MessageID.setMaxParticle:
            if args.count >= 4, let count = args[3].intValue {
                info.count = count
            }
        case MessageID.setZEnable:
            if args.count >= 4, let flag = args[3].intValue {
                info.depthTest = flag != 0
            }
        case MessageID.setBillboardOff where supportsExtendedFields:
            if args.count >= 4, let flag = args[3].intValue {
                info.usesWorldOrientation = flag != 0
            }
        case MessageID.setRotateAngle where supportsExtendedFields:
            guard args.count >= 6,
                  let x = args[3].numberValue,
                  let y = args[4].numberValue,
                  let z = args[5].numberValue else {
                return
            }
            info.rotation = SIMD3<Float>(Float(x), Float(y), Float(z))
        case MessageID.setEternity where supportsExtendedFields:
            if args.count >= 4, let flag = args[3].intValue {
                info.fixedAlpha = flag == 1
            }
        case MessageID.setScale where supportsExtendedFields:
            guard args.count >= 5,
                  let width = args[3].numberValue,
                  let height = args[4].numberValue else {
                return
            }
            info.width = Float(width)
            info.height = Float(height)
        default:
            break
        }
    }

    private func applyMagicFloorMessage(
        key: Int,
        valueArg: LuaValue,
        to info: inout MapEffectScript.MagicFloorInfo
    ) {
        switch key {
        case MessageID.setInit:
            info.resetsParticles = true
        case MessageID.setArea:
            if let value = valueArg.numberValue {
                info.areaSize = Float(value)
            }
        case MessageID.setSize2:
            if let value = valueArg.numberValue {
                info.scaleParameter = Float(value)
            }
        case MessageID.setAngle:
            if let value = valueArg.numberValue {
                info.baseAngle = value
            }
        case MessageID.setRiseAngle:
            if let value = valueArg.intValue {
                info.rotationParameter = Float(value)
            }
        case MessageID.setAlpha:
            if let value = valueArg.numberValue {
                info.baseAlpha = value
            }
        case MessageID.setFDA:
            if let value = valueArg.numberValue {
                info.fadeAlpha = value
            }
        case MessageID.setHeight0...MessageID.setHeight20:
            if let value = valueArg.intValue {
                info.heights[key - MessageID.setHeight0] = Float(value)
            }
        default:
            break
        }
    }

    private func applyEvilsPawMessage(
        key: Int,
        args: [LuaValue],
        to info: inout MapEffectScript.EvilsPawInfo
    ) {
        switch key {
        case MessageID.setInit:
            info.resetsParticles = true
        case MessageID.setOffsetPos:
            guard args.count >= 6,
                  let x = args[3].numberValue,
                  let y = args[4].numberValue,
                  let z = args[5].numberValue else {
                return
            }
            info.offset = SIMD3<Float>(Float(x), Float(y), Float(z))
        case MessageID.setSize:
            if args.count >= 4, let value = args[3].numberValue {
                info.size = Int(Float(value))
            }
        case MessageID.setSpeed:
            if args.count >= 4, let value = args[3].numberValue {
                info.frameDelay = Int(Float(value))
            }
        default:
            break
        }
    }

    private func applyOtherEffectMessage(
        key: Int,
        valueArg: LuaValue,
        to info: inout MapEffectScript.OtherEffectInfo
    ) {
        switch key {
        case MessageID.setInit:
            info.resetsParticles = true
        case MessageID.setArea:
            if let value = valueArg.numberValue {
                info.areaSize = Float(value)
            }
        case MessageID.setSize2:
            if let value = valueArg.numberValue {
                info.scaleParameter = Float(value)
            }
        case MessageID.setAngle:
            if let value = valueArg.numberValue {
                info.baseAngle = value
            }
        case MessageID.setRiseAngle:
            if let value = valueArg.intValue {
                info.rotationParameter = Float(value)
            }
        case MessageID.setAlpha:
            if let value = valueArg.numberValue {
                info.baseAlpha = value
            }
        case MessageID.setFDA:
            if let value = valueArg.numberValue {
                info.fadeAlpha = value
            }
        case MessageID.setHeight0...MessageID.setHeight20:
            if let value = valueArg.intValue {
                info.heights[key - MessageID.setHeight0] = Float(value)
            }
        default:
            break
        }
    }

    private func applyEZ2STRMessage(
        key: Int,
        args: [LuaValue],
        to info: inout MapEffectScript.EZ2STRInfo
    ) {
        switch key {
        case MessageID.setSTRFilename:
            if args.count >= 4, let name = args[3].stringValue {
                info.strPath = name
            }
        case MessageID.setRenderFlag:
            if args.count >= 4, let flags = args[3].intValue {
                info.renderFlags = UInt32(truncatingIfNeeded: flags)
            }
        case MessageID.setScaleRatio:
            if args.count >= 4, let scale = args[3].numberValue {
                info.scale = Float(scale)
            }
        case MessageID.setAlphaRatio:
            if args.count >= 4, let value = args[3].numberValue {
                info.alpha = min(max(Float(value), 0), 1)
            }
        default:
            break
        }
    }

    private func applyWindEffectMessage(
        key: Int,
        args: [LuaValue],
        to info: inout MapEffectScript.WindEffectInfo
    ) {
        switch key {
        case MessageID.setInit:
            info.resetsParticles = true
        case MessageID.setPos:
            guard args.count >= 6,
                  let x = args[3].numberValue,
                  let y = args[4].numberValue,
                  let z = args[5].numberValue else {
                return
            }
            info.position = SIMD3<Float>(Float(x), Float(y), Float(z))
        case MessageID.setNumber:
            if args.count >= 4, let count = args[3].intValue {
                info.ringCount = UInt16(clamping: count)
            }
        case MessageID.setColor:
            guard args.count >= 7,
                  let a = args[3].intValue,
                  let r = args[4].intValue,
                  let g = args[5].intValue,
                  let b = args[6].intValue else {
                return
            }
            info.color = SIMD4<UInt8>(
                UInt8(clamping: r),
                UInt8(clamping: g),
                UInt8(clamping: b),
                UInt8(clamping: a)
            )
        case MessageID.setSize:
            if args.count >= 4, let value = args[3].numberValue {
                info.particleScale = Float(value)
            }
        case MessageID.setRiseAngle:
            if args.count >= 4, let value = args[3].numberValue {
                info.width = Float(value)
            }
        case MessageID.setHeight0:
            if args.count >= 4, let value = args[3].numberValue {
                info.height = Float(value)
            }
        case MessageID.setSpeed:
            if args.count >= 4, let value = args[3].numberValue {
                info.angleSpeed = Float(value)
            }
        case MessageID.setFDA:
            if args.count >= 4, let value = args[3].intValue {
                info.arcLength = UInt16(clamping: value)
            }
        case MessageID.setRotateAngle:
            guard args.count >= 5,
                  let x = args[3].numberValue,
                  let z = args[4].numberValue else {
                return
            }
            info.rotation = SIMD3<Float>(Float(x), 0, Float(z))
        case MessageID.setSrcMode:
            if args.count >= 4, let value = args[3].intValue {
                info.sourceBlend = Int32(value)
            }
        case MessageID.setDestMode:
            if args.count >= 4, let value = args[3].intValue {
                info.destinationBlend = Int32(value)
            }
        case MessageID.setTexture:
            if args.count >= 4, let texture = args[3].stringValue {
                info.texturePath = texture
            }
        default:
            break
        }
    }

    private func emitterKey(_ mapName: String, suffix: String) -> String {
        var key = "_\(mapName)_\(suffix)"
        if let atIndex = key.firstIndex(of: "@") {
            key.remove(at: atIndex)
        }
        return key
    }

    private func effectFunctionName(_ mapName: String) -> String {
        var name = "_\(mapName)_Effect"
        if let atIndex = name.firstIndex(of: "@") {
            name.remove(at: atIndex)
        }
        return name
    }

    private func call(_ name: String, with arguments: [LuaValue], in context: LuaContext) -> LuaValue {
        do {
            return try context.call(name, with: arguments)
        } catch {
            logger.warning("\(error)")
            return .nil
        }
    }
}
