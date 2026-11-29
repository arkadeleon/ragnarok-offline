//
//  RobeNameTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokCore
import RagnarokResources
import XCTest
@testable import RagnarokScript

final class RobeNameTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testRobeName() async throws {
        let robeNameTable = await resourceManager.robeNameTable()
        let wings = robeNameTable.robeName(forRobeID: 1, checkEnglish: false)
        XCTAssertEqual(wings, K2L("천사날개"))
        XCTAssertNil(robeNameTable.robeName(forRobeID: 0, checkEnglish: false))
    }
}
