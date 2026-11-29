//
//  AccessoryNameTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokCore
import RagnarokResources
import XCTest
@testable import RagnarokScript

final class AccessoryNameTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testAccessoryName() async throws {
        let accessoryNameTable = await resourceManager.accessoryNameTable()
        let goggles = accessoryNameTable.accessoryName(forAccessoryID: 1)
        XCTAssertEqual(goggles, K2L("_고글"))
        XCTAssertNil(accessoryNameTable.accessoryName(forAccessoryID: 0))
    }
}
