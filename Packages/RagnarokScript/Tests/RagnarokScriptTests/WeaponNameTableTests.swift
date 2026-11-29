//
//  WeaponNameTableTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/11/29.
//

import RagnarokCore
import RagnarokResources
import XCTest
@testable import RagnarokScript

final class WeaponNameTableTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testWeaponName() async throws {
        let weaponNameTable = await resourceManager.weaponNameTable()

        let shortsword = weaponNameTable.weaponName(forWeaponID: 1)
        XCTAssertEqual(shortsword, K2L("_단검"))

        let mainGauche = weaponNameTable.realWeaponID(forWeaponID: 31)
        XCTAssertEqual(mainGauche, 1)

        XCTAssertEqual(weaponNameTable.realWeaponID(forWeaponID: 1), 1)
    }
}
