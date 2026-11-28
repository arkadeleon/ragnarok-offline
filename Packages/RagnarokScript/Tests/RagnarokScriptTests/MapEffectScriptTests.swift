//
//  MapEffectScriptTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/27.
//

import RagnarokResources
import simd
import XCTest
@testable import RagnarokScript

final class MapEffectScriptTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testScriptNameNormalization() {
        XCTAssertEqual(MapEffectScript.scriptName(forMapName: "prontera.rsw"), "prontera")
        XCTAssertEqual(MapEffectScript.scriptName(forMapName: "prontera"), "prontera")
        XCTAssertEqual(MapEffectScript.scriptName(forMapName: "0011@tower.rsw"), "1@tower")
        XCTAssertEqual(MapEffectScript.scriptName(forMapName: "1@tower.rsw"), "1@tower")
    }

    func testProntera() async throws {
        let mapEffectScript = await resourceManager.mapEffectScript(forMapName: "prontera.rsw")
        XCTAssertEqual(mapEffectScript.version, 2)
        XCTAssertEqual(mapEffectScript.emitters.count, 3)

        let emitter = try XCTUnwrap(mapEffectScript.emitters.first)
        XCTAssertEqual(emitter.index, 0)
        XCTAssertEqual(emitter.texturePath, "effect\\smoke1.bmp")
        XCTAssertEqual(emitter.color, [5, 15, 20, 50])
        XCTAssertEqual(emitter.count, 20)
        XCTAssertEqual(emitter.sourceBlend, 9)
        XCTAssertEqual(emitter.destinationBlend, 2)
    }

    func testHarboro1() async throws {
        let mapEffectScript = await resourceManager.mapEffectScript(forMapName: "harboro1.rsw")
        XCTAssertEqual(mapEffectScript.version, 2)
        XCTAssertEqual(mapEffectScript.emitters.count, 41)

        let emitter = try XCTUnwrap(mapEffectScript.emitters.first)
        XCTAssertEqual(emitter.index, 0)
        XCTAssertEqual(emitter.color, [60, 45, 30, 50])
        XCTAssertEqual(emitter.texturePath, "smoke2.bmp")
        XCTAssertEqual(emitter.particleSpeed, 9)
        XCTAssertEqual(emitter.count, 30)
        XCTAssertEqual(emitter.sourceBlend, 10)
        XCTAssertEqual(emitter.destinationBlend, 2)
        XCTAssertEqual(emitter.depthTest, true)
    }
}
