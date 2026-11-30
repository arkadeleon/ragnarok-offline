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
        XCTAssertEqual(hatEffectTable.effectType(forHatEffectID: firstEntry.hatEffectID), firstEntry.effectType)

        XCTAssertFalse(hatEffectTable.effectTypesByHatEffectID.isEmpty)
        XCTAssertFalse(hatEffectTable.builtInEffectIDsByHatEffectID.isEmpty)
        let (builtInHatEffectID, builtInEffectID) = try XCTUnwrap(hatEffectTable.builtInEffectIDsByHatEffectID.first)
        XCTAssertEqual(hatEffectTable.builtInEffectID(forHatEffectID: builtInHatEffectID), builtInEffectID)

        XCTAssertFalse(hatEffectTable.effectHatItemIDs.isEmpty)
        let sampleItemID = try XCTUnwrap(hatEffectTable.effectHatItemIDs.first)
        XCTAssertTrue(hatEffectTable.isEffectHatItem(sampleItemID))
        XCTAssertFalse(hatEffectTable.isEffectHatItem(-1))

        XCTAssertFalse(
            hatEffectTable.footprintPNGInfosByHatEffectID.isEmpty &&
                hatEffectTable.footprintSTRInfosByHatEffectID.isEmpty
        )
        if let (pngHatEffectID, pngInfo) = hatEffectTable.footprintPNGInfosByHatEffectID.first {
            XCTAssertEqual(hatEffectTable.effectType(forHatEffectID: pngHatEffectID), .footprintPNG)
            XCTAssertEqual(hatEffectTable.footprintPNGInfo(forHatEffectID: pngHatEffectID), pngInfo)
        }
        if let (strHatEffectID, strInfo) = hatEffectTable.footprintSTRInfosByHatEffectID.first {
            XCTAssertEqual(hatEffectTable.effectType(forHatEffectID: strHatEffectID), .footprintSTR)
            XCTAssertEqual(hatEffectTable.footprintSTRInfo(forHatEffectID: strHatEffectID), strInfo)
        }
    }
}
