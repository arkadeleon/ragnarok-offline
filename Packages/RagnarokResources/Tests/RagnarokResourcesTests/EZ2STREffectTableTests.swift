//
//  EZ2STREffectTableTests.swift
//  RagnarokResourcesTests
//
//  Created by Leon Li on 2026/11/27.
//

import XCTest
@testable import RagnarokResources

final class EZ2STREffectTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testEntries() async throws {
        let ez2strEffectTable = await resourceManager.ez2strEffectTable()
        XCTAssertFalse(ez2strEffectTable.entries.isEmpty)

        let firstEntry = try XCTUnwrap(ez2strEffectTable.entries.first)
        XCTAssertEqual(firstEntry.id, 0)
        XCTAssertFalse(firstEntry.filePath.isEmpty)
        XCTAssertEqual(ez2strEffectTable.entry(forID: firstEntry.id), firstEntry)
        XCTAssertEqual(ez2strEffectTable.entry(named: firstEntry.displayName), firstEntry)
    }
}
