//
//  RobeLayerTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokResources
import XCTest
@testable import RagnarokScript

final class RobeLayerTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testDrawOnTop() async throws {
        let robeLayerTable = await resourceManager.robeLayerTable()

        let south = robeLayerTable.drawOnTop(forRobeID: 1, genderID: 1, jobID: 0, actionIndex: 0, frameIndex: 0)
        XCTAssertFalse(south)

        let north = robeLayerTable.drawOnTop(forRobeID: 1, genderID: 1, jobID: 0, actionIndex: 4, frameIndex: 0)
        XCTAssertTrue(north)

        let inheritedSouth = robeLayerTable.drawOnTop(forRobeID: 1, genderID: 1, jobID: 4001, actionIndex: 0, frameIndex: 0)
        XCTAssertFalse(inheritedSouth)

        let inheritedNorth = robeLayerTable.drawOnTop(forRobeID: 1, genderID: 1, jobID: 4001, actionIndex: 4, frameIndex: 0)
        XCTAssertTrue(inheritedNorth)
    }
}
