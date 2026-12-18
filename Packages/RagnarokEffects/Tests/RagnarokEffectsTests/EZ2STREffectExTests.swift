//
//  EZ2STREffectExTests.swift
//  RagnarokEffectsTests
//
//  Created by Leon Li on 2026/11/22.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import RagnarokResources
import simd
import Testing
@testable import RagnarokEffects

@MainActor
@Suite("EZ2STREffectTable & EZ2STREffectEx")
struct EZ2STREffectExTests {
    @Test("EZ2STREffectTable loads from ResourceManager and EffectManager spawns ID >= 10000")
    func tableLoadAndManagerIntegration() async throws {
        let table = await ResourceManager.testing.ez2strEffectTable()
        let firstEntry = try #require(table.entries.first)

        #expect(firstEntry.effectID == EffectID(rawValue: EZ2STREffectTable.baseEffectID + firstEntry.id))
        #expect(table.entry(for: firstEntry.effectID) == firstEntry)
        #expect(table.effectID(named: firstEntry.displayName) == firstEntry.effectID)

        let manager = EffectManager(ez2strEffectTable: table)
        #expect(manager.supports(firstEntry.effectID))
        #expect(manager.supportedEffectIDs.contains(firstEntry.effectID))

        let spawnedID = manager.spawn(EffectSpawnRequest(effectID: firstEntry.effectID, worldPosition: .zero))
        #expect(spawnedID != nil)
        #expect(manager.activeEffects.first is EZ2STREffectEx)
    }

    @Test("EZ2STREffectEx honors requested duration and fade-out time limit")
    func effectDurationAndTimeLimit() async throws {
        let table = await ResourceManager.testing.ez2strEffectTable()
        let entry = try #require(table.entries.first { $0.isInfinite } ?? table.entries.first)

        let world = RecordingWorldContext()
        let context = EffectTickContext(
            world: world,
            assets: nil,
            currentTick: 1,
            usesMinimalEffects: false,
            onSpawnChild: { _ in }
        )

        let timedEffect = EZ2STREffectEx(
            request: EffectSpawnRequest(
                effectID: entry.effectID,
                worldPosition: .zero,
                duration: 5.0 / FrameTimer.defaultTickRate
            ),
            entry: entry
        )
        #expect(timedEffect.lifetimeTicks == 5)

        for _ in 0..<5 {
            timedEffect.tick(context: context)
            #expect(timedEffect.isAlive)
        }

        timedEffect.tick(context: context)
        #expect(!timedEffect.isAlive)
        #expect(timedEffect.isFinished)
        #expect(timedEffect.elapsedTicks == 5)

        let fadingEffect = EZ2STREffectEx(
            request: EffectSpawnRequest(effectID: entry.effectID, worldPosition: .zero),
            entry: entry
        )
        fadingEffect.isFadingOut = true
        for _ in 0..<20 {
            fadingEffect.tick(context: context)
        }
        #expect(!fadingEffect.isAlive)
    }
}
