//
//  EffectPrimitiveState.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/24.
//

import simd

/// Historical trail snapshot stored per segment on an `EffectPrimitive`.
struct EffectPrimitiveRecord: Sendable {
    var position: SIMD3<Float> = .zero
    var corners: [SIMD3<Float>] = Array(repeating: .zero, count: 4)
    var radius: Float = 0
    var scale: Float = 0
    var angle: Float = 0
    var transform: simd_float4x4 = matrix_identity_float4x4
    var red: Int = 255
    var green: Int = 255
    var blue: Int = 255
    var alpha: Float = 0
    var color: UInt32 = 0

    init() {
    }
}

/// Per-slot parametric state (up to 4 slots per `EffectPrimitive`).
struct EffectPrimitiveSlot: Sendable {
    var life: Int8 = 0
    var alphaB: Int16 = 0
    var alphaT: Int16 = 0
    var fullDisplayAngle: Int16 = 0
    var maxHeight: Float = 0
    var process: Int = 0
    var rotStart: Int16 = 0
    var height: [Float] = Array(repeating: 0, count: 21)
    var flag1: [Int8] = Array(repeating: 0, count: 21)
    var riseAngle: Int16 = 0
    var distance: Float = 0
    var vecBNow: SIMD3<Float> = .zero
    var vecTNow: SIMD3<Float> = .zero
    var vecBPre: SIMD3<Float> = .zero
    var vecTPre: SIMD3<Float> = .zero

    var targetObjectID: EffectTargetID?

    init() {
    }
}

/// Complete mutable state of an `EffectPrimitive`, preserving native effect-space defaults.
struct EffectPrimitiveState: Sendable {
    enum RenderFlag {
        static let alpha: UInt32 = 0x1
        static let additive: UInt32 = 0x2
        static let customBlend: UInt32 = 0x4
        static let topmost: UInt32 = 0x8
        static let alphaRefHigh: UInt32 = 0x10
        static let secondary: UInt32 = 0x20
        static let depthSorted: UInt32 = 0x100
        static let noDepth: UInt32 = 0x200
        static let preOpaque: UInt32 = 0x800
        static let postOpaque: UInt32 = 0x1000
    }

    static let slotCount = 4
    static let recordCapacity = 50
    static let defaultChangeSentinel: Float = 0.0001

    var changePointReached: Bool = false
    var isChangeProcessed: UInt32 = 0
    var texturePaths: [String] = []
    var playWaveName: UInt32 = 0
    var masterReached: Bool = false
    var alphaSpeedCycle: UInt32 = 0
    var alphaCycle: UInt32 = 0
    var chRadiSpeed: UInt32 = 0
    var isDisappear: Bool = false

    var transform: simd_float4x4 = matrix_identity_float4x4
    var rotTransform: simd_float4x4 = matrix_identity_float4x4

    var argb: UInt32 = 0xFFFF_FFFF
    var renderFlag: UInt32 = 1
    var useRenderFlag: [UInt8] = [0, 0, 0, 0]
    var type: UInt32 = 0
    var count: Int = 0
    var chCnt: UInt32 = 0
    var colorCycleIndex: Int = 0
    var pattern: UInt32 = 0
    var stateCnt: Int = 0
    var duration: Int = 100
    var animSpeed: Int = 4
    var fadeInCnt: Int = -1
    var fadeOutCnt: Int = -1
    var numSegment: Int = 1
    var validAngle: Int = 180
    var rgbCycleCnt: UInt32 = 0
    var changePoint: Int = -1
    var totalTexture: Int = 1
    var playWaveType: UInt32 = 0
    var notifyCounts: [UInt8] = Array(repeating: 0, count: 40)
    var rgbCycleDelay: UInt32 = 0
    var commonPattern: UInt32 = 0

    var red: Int = 255
    var green: Int = 255
    var blue: Int = 255
    var redSpeed: Int = 0
    var greenSpeed: Int = 0
    var blueSpeed: Int = 0
    var repeatAnim: Bool = true

    var chPoint: [Float] = []
    var chVal1: [Float] = []
    var chVal2: [Float] = []
    var chVal3: [Float] = []

    var arcAngle: Float = 36.0
    var minRadius: UInt32 = 0
    var rotAxis: SIMD3<Float> = .zero

    var changeSpeed: Float = EffectPrimitiveState.defaultChangeSentinel
    var changeAccel: Float = EffectPrimitiveState.defaultChangeSentinel
    var changeSpeed3d: SIMD3<Float> = .zero
    var changeAccel3d: SIMD3<Float> = .zero
    var speed: Float = 0
    var accel: Float = 0
    var changeWidthAccel: Float = EffectPrimitiveState.defaultChangeSentinel
    var changeWidthSpeed: Float = EffectPrimitiveState.defaultChangeSentinel
    var changeHeightSpeed: Float = EffectPrimitiveState.defaultChangeSentinel
    var changeHeightAccel: Float = EffectPrimitiveState.defaultChangeSentinel

    var maxAlpha: Float = 254.0
    var minAlpha: Float = 0
    var u1: Float = 0
    var u2: Float = 1.0
    var v1: Float = 0
    var v2: Float = 1.0

    var gravSpeed: Float = 0
    var gravAccel: Float = 0
    var innerSize: Float = 0
    var outerSize: Float = 0
    var innerSpeed: Float = 0
    var outerSpeed: Float = 0
    var innerAccel: Float = 0
    var outerAccel: Float = 0

    var longitude: Float = 0
    var latitude: Float = 0
    var roll: Float = 0
    var size: Float = 1.0
    var sizeSpeed: Float = 0
    var sizeAccel: Float = 0
    var alpha: Float = 254.0
    var alphaSpeed: Float = 0
    var alphaDelta: Float = 1.0
    var longSpeed: Float = 0
    var latiSpeed: Float = 0
    var rollSpeed: Float = 0
    var longAccel: Float = 0
    var latiAccel: Float = 0
    var rollAccel: Float = 0
    var radius: Float = 0
    var radiusSpeed: Float = 0
    var radiusAccel: Float = 0
    var widthSize: Float = 0
    var widthSpeed: Float = 0
    var widthAccel: Float = 0
    var heightSize: Float = 0
    var heightSpeed: Float = 0
    var heightAccel: Float = 0
    var maxHeightSize: Float = 100.0

    var speed3d: SIMD3<Float> = .zero
    var orgPos: SIMD3<Float> = .zero
    var deltaPos: SIMD3<Float> = .zero
    var deltaPos2: SIMD3<Float> = .zero
    var deltaPos3: SIMD3<Float> = .zero
    var deltaPosAccel: SIMD3<Float> = .zero
    var segPos: [SIMD3<Float>] = Array(repeating: .zero, count: 4)

    var slots: [EffectPrimitiveSlot] = Array(repeating: EffectPrimitiveSlot(), count: EffectPrimitiveState.slotCount)
    var records: [EffectPrimitiveRecord] = Array(repeating: EffectPrimitiveRecord(), count: EffectPrimitiveState.recordCapacity)
    var spriteLift: Int64 = 0

    var spritePath: String?
    var actionPath: String?
    var cooldownSkillID: Int?

    init() {
    }
}
