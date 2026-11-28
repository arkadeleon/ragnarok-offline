//
//  TetraBallEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Up to five looping elemental Tetra Vortex STR orbs (`ef_tetra_vortex_ball_1`...`4`).
@MainActor
public final class TetraBallEffect: ParticleEffect {
    private var balls: [STRParticle?] = Array(repeating: nil, count: 5)

    public var activeCount: Int {
        balls.compactMap { $0 }.count
    }

    public override func open(context: EffectTickContext) {
        retained = true
        balls = Array(repeating: nil, count: 5)
        addBall(effectID: effectID, at: 0)
    }

    public override func close() {
        balls = Array(repeating: nil, count: 5)
    }

    public func addBall(effectID: EffectID, at index: Int) {
        guard balls.indices.contains(index) else {
            return
        }
        let ball = STRParticle(position: position)
        ball.isLooping = true
        ball.renderMode = .screen

        switch effectID {
        case .ef_tetra_vortex_ball_1:
            ball.load("tetravortex\\tetra_ball_01_fire\\tetra_01_fire.str")
        case .ef_tetra_vortex_ball_2:
            ball.load("tetravortex\\tetra_ball_04_water\\tetra_04_water.str")
        case .ef_tetra_vortex_ball_3:
            ball.load("tetravortex\\tetra_ball_02_wind\\tetra_02_wind.str")
        case .ef_tetra_vortex_ball_4:
            ball.load("tetravortex\\tetra_ball_03_earth\\tetra_03_earth.str")
        default:
            return
        }

        balls[index] = ball
    }

    public func removeBall(at index: Int) {
        guard balls.indices.contains(index) else {
            return
        }
        balls[index] = nil
    }

    public func moveFirst(to index: Int) {
        guard index != 0, balls.indices.contains(index) else {
            return
        }
        balls[index] = balls[0]
        balls[0] = nil
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for ball in balls {
            guard let ball else {
                continue
            }
            ball.position = position
            ball.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        balls.compactMap { ball in
            ball?.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}
