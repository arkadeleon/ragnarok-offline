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
