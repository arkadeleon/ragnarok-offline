//
//  ShadowFactorTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokResources
import XCTest
@testable import RagnarokScript

final class ShadowFactorTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testShadowFactor() async throws {
        let shadowFactorTable = await resourceManager.shadowFactorTable()

        let warp = shadowFactorTable.shadowFactor(forJobID: 45)
        XCTAssertEqual(warp, 0)

        let chonchon = shadowFactorTable.shadowFactor(forJobID: 1011)
        XCTAssertEqual(chonchon, 0.5)
    }
}
