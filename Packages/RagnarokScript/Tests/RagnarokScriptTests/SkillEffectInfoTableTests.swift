//
//  SkillEffectInfoTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/30.
//

import RagnarokResources
import XCTest
@testable import RagnarokScript

final class SkillEffectInfoTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testEntries() async throws {
        let skillEffectInfoTable = await resourceManager.skillEffectInfoTable()
        XCTAssertFalse(skillEffectInfoTable.entries.isEmpty)

        let skillIDs = skillEffectInfoTable.entries.map(\.skillID)
        XCTAssertEqual(skillIDs, skillIDs.sorted())
        XCTAssertEqual(Set(skillIDs).count, skillIDs.count)

        let firstEntry = try XCTUnwrap(skillEffectInfoTable.entries.first)
        XCTAssertEqual(skillEffectInfoTable.entry(forSkillID: firstEntry.skillID), firstEntry)
        XCTAssertNil(skillEffectInfoTable.entry(forSkillID: -1))

        XCTAssertTrue(skillEffectInfoTable.entries.contains { $0.beginEffectID != nil })
        XCTAssertTrue(skillEffectInfoTable.entries.contains { !$0.effectIDs.isEmpty })
        XCTAssertTrue(skillEffectInfoTable.entries.contains { !$0.targetEffectIDs.isEmpty })
        XCTAssertTrue(skillEffectInfoTable.entries.contains { !$0.groundEffectIDs.isEmpty })
    }
}
