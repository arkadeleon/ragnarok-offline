//
//  HatEffectTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/27.
//

import RagnarokResources
import XCTest
@testable import RagnarokScript

final class HatEffectTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testEntries() async throws {
        let hatEffectTable = await resourceManager.hatEffectTable()
        XCTAssertFalse(hatEffectTable.entries.isEmpty)

        let hatEffectIDs = hatEffectTable.entries.map(\.hatEffectID)
        XCTAssertEqual(hatEffectIDs, hatEffectIDs.sorted())
        XCTAssertEqual(Set(hatEffectIDs).count, hatEffectIDs.count)

        let firstEntry = try XCTUnwrap(hatEffectTable.entries.first)
        XCTAssertFalse(firstEntry.resourceName.isEmpty)
        XCTAssertEqual(hatEffectTable.entry(forHatEffectID: firstEntry.hatEffectID), firstEntry)
    }
}
