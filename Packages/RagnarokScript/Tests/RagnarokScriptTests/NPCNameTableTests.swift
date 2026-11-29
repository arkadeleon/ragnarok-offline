//
//  NPCNameTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokResources
import XCTest
@testable import RagnarokScript

final class NPCNameTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testNPCName() async throws {
        let npcNameTable = await resourceManager.npcNameTable()

        let etc01 = npcNameTable.npcName(forJobID: 46)
        XCTAssertEqual(etc01, "1_ETC_01")
    }
}
