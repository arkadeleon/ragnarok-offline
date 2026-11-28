//
//  FullScreenEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Full-viewport four-quadrant mirrored screen overlay (`ef_frostbite_screen`).
@MainActor
public final class FullScreenEffect: ParticleEffect {
    private var texturePath: String = ""
    private var isLoaded: Bool = false

    public override func open(context: EffectTickContext) {
        if effectID == .ef_frostbite_screen {
            texturePath = "effect\\state_effect\\frostbite\\frostbite_screen\\frostbite_screen.tga"
            retained = true
            isLoaded = true
        } else {
            texturePath = ""
            isLoaded = false
        }
    }

    public override func close() {
        isLoaded = false
    }

    public override func evaluateIsAlive() -> Bool {
        isLoaded && actorExists
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard isLoaded, let texture = assets?.texture(atPath: texturePath) else {
            return
        }

        let color = SIMD4<Float>(1.0, 1.0, 1.0, 1.0)
        let renderState = EffectPrimitiveRenderState(
            srcBlend: .sourceAlpha,
            dstBlend: .oneMinusSourceAlpha,
            depthTest: false,
            depthWrite: false
        )

        // Top-left (0,0)-(320,240), mirrored horizontally
        collector.appendScreen2DQuad(
            anchorEffectPosition: .zero,
            offset0: SIMD2<Float>(0, 0),
            offset1: SIMD2<Float>(320, 0),
            offset2: SIMD2<Float>(320, 240),
            offset3: SIMD2<Float>(0, 240),
            uv0: SIMD2<Float>(1, 0),
            uv1: SIMD2<Float>(0, 0),
            uv2: SIMD2<Float>(0, 1),
            uv3: SIMD2<Float>(1, 1),
            color0: color,
            color1: color,
            color2: color,
            color3: color,
            texture: texture,
            renderState: renderState,
            isAbsoluteScreen: true
        )

        // Top-right (320,0)-(640,240)
        collector.appendScreen2DQuad(
            anchorEffectPosition: .zero,
            offset0: SIMD2<Float>(320, 0),
            offset1: SIMD2<Float>(640, 0),
            offset2: SIMD2<Float>(640, 240),
            offset3: SIMD2<Float>(320, 240),
            uv0: SIMD2<Float>(0, 0),
            uv1: SIMD2<Float>(1, 0),
            uv2: SIMD2<Float>(1, 1),
            uv3: SIMD2<Float>(0, 1),
            color0: color,
            color1: color,
            color2: color,
            color3: color,
            texture: texture,
            renderState: renderState,
            isAbsoluteScreen: true
        )

        // Bottom-left (0,240)-(320,480), mirrored both axes
        collector.appendScreen2DQuad(
            anchorEffectPosition: .zero,
            offset0: SIMD2<Float>(0, 240),
            offset1: SIMD2<Float>(320, 240),
            offset2: SIMD2<Float>(320, 480),
            offset3: SIMD2<Float>(0, 480),
            uv0: SIMD2<Float>(1, 1),
            uv1: SIMD2<Float>(0, 1),
            uv2: SIMD2<Float>(0, 0),
            uv3: SIMD2<Float>(1, 0),
            color0: color,
            color1: color,
            color2: color,
            color3: color,
            texture: texture,
            renderState: renderState,
            isAbsoluteScreen: true
        )

        // Bottom-right (320,240)-(640,480), mirrored vertically
        collector.appendScreen2DQuad(
            anchorEffectPosition: .zero,
            offset0: SIMD2<Float>(320, 240),
            offset1: SIMD2<Float>(640, 240),
            offset2: SIMD2<Float>(640, 480),
            offset3: SIMD2<Float>(320, 480),
            uv0: SIMD2<Float>(0, 1),
            uv1: SIMD2<Float>(1, 1),
            uv2: SIMD2<Float>(1, 0),
            uv3: SIMD2<Float>(0, 0),
            color0: color,
            color1: color,
            color2: color,
            color3: color,
            texture: texture,
            renderState: renderState,
            isAbsoluteScreen: true
        )
    }
}

/// Switches a looping STR effect into its closing STR effect upon trigger (`ef_unk_2472`, `ef_unk_2473`).
@MainActor
public final class EffectResourceSwitcher: ParticleEffect {
    public private(set) var sourceName: String = ""
    public private(set) var targetName: String = ""
    public private(set) var isSwitching: Bool = false

    private var activeEmitter: STRParticle?
    private var pendingTargetSpawn: Bool = false

    public func setNames(source: String, target: String) {
        guard !source.isEmpty, !target.isEmpty else {
            return
        }
        sourceName = source
        targetName = target
        isSwitching = false
        pendingTargetSpawn = false

        let emitter = STRParticle(position: position)
        emitter.load(source)
        emitter.isLooping = true
        emitter.renderMode = .screen
        activeEmitter = emitter
        retained = true
    }

    public func startSwitch() {
        guard let activeEmitter else {
            return
        }
        isSwitching = true
        activeEmitter.isLooping = false
        activeEmitter.holdLastFrame = true
        pendingTargetSpawn = true
    }

    public func setDelay(_ milliseconds: Int) {
        activeEmitter?.delayMilliseconds = milliseconds
    }

    public override func close() {
        activeEmitter = nil
        isSwitching = false
        pendingTargetSpawn = false
    }

    public override func evaluateIsAlive() -> Bool {
        guard let activeEmitter else {
            return false
        }
        return retained || activeEmitter.life >= 0
    }

    public override func onProcess(context: EffectTickContext) {
        guard let emitter = activeEmitter else {
            return
        }
        emitter.position = position
        emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

        if isSwitching && pendingTargetSpawn && emitter.life < 0 {
            pendingTargetSpawn = false
            isSwitching = false
            retained = false
            sourceName = targetName
            targetName = ""

            if !sourceName.isEmpty {
                let nextEmitter = STRParticle(position: position)
                nextEmitter.load(sourceName)
                nextEmitter.isLooping = false
                nextEmitter.renderMode = .screen
                activeEmitter = nextEmitter
            } else {
                activeEmitter = nil
            }
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let activeEmitter,
              let payload = activeEmitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
