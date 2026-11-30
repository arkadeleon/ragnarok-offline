//
//  ForceRenderEffectTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/30.
//

import RagnarokResources
import XCTest
@testable import RagnarokScript

final class ForceRenderEffectTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testEffectIDs() async throws {
        let forceRenderEffectTable = await resourceManager.forceRenderEffectTable()
        XCTAssertFalse(forceRenderEffectTable.effectIDs.isEmpty)

        let sampleEffectID = try XCTUnwrap(forceRenderEffectTable.effectIDs.first)
        XCTAssertTrue(forceRenderEffectTable.isForceRenderEffect(sampleEffectID))
        XCTAssertFalse(forceRenderEffectTable.isForceRenderEffect(-1))
    }
}
