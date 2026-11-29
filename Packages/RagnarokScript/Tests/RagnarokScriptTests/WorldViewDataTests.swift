//
//  WorldViewDataTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/8/30.
//

import RagnarokResources
import XCTest
@testable import RagnarokScript

final class WorldViewDataTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    var worldViewData: WorldViewData {
        get async {
            await resourceManager.worldViewData()
        }
    }

    func testWorlds() async throws {
        let worlds = await worldViewData.worlds
        XCTAssertEqual(worlds.count, 10)

        let midgard = try XCTUnwrap(worlds.first)
        XCTAssertEqual(midgard.name, "Midgard")
        XCTAssertEqual(midgard.imageName, "worldmap.jpg")
        XCTAssertEqual(midgard.groups.flatMap(\.maps).count, 276)
        XCTAssertEqual(midgard.groups.filter(\.isDungeon).count, 35)

        let isgard = try XCTUnwrap(worlds.first(where: { $0.name == "Isgard" }))
        XCTAssertEqual(isgard.name, "Isgard")
        XCTAssertEqual(isgard.imageName, "WorldMap_Isgard.jpg")
    }

    func testMap() async throws {
        let worlds = await worldViewData.worlds
        let midgard = try XCTUnwrap(worlds.first)
        let payonGroup = try XCTUnwrap(midgard.groups.first(where: { $0.index == 22 }))
        let payonCave = try XCTUnwrap(payonGroup.maps.first(where: { $0.mapName == "pay_dun00.rsw" }))

        XCTAssertEqual(payonCave.rect, WorldViewData.Rect(left: 1065, top: 692, right: 1143, bottom: 726))
        XCTAssertEqual(payonCave.name, "페이욘 동굴 1층")
        XCTAssertEqual(payonCave.monsterLevel, "25")

        // Towns have no monster level.
        let prontera = try XCTUnwrap(midgard.groups.lazy.flatMap(\.maps).first(where: { $0.mapName == "prontera.rsw" }))
        XCTAssertEqual(prontera.monsterLevel, "")
    }

    func testDungeonEntrance() async throws {
        let worlds = await worldViewData.worlds
        let midgard = try XCTUnwrap(worlds.first)
        let payonGroup = try XCTUnwrap(midgard.groups.first(where: { $0.index == 22 }))
        let payonDungeon = try XCTUnwrap(payonGroup.entrance)

        XCTAssertEqual(payonDungeon.rect, WorldViewData.Rect(left: 999, top: 702, right: 1019, bottom: 722))
        XCTAssertEqual(payonDungeon.name, "페이욘 던전")
        XCTAssertEqual(payonDungeon.monsterLevel, "60~70")
    }

    func testGroupIndices() async throws {
        for world in await worldViewData.worlds {
            for group in world.groups {
                XCTAssertFalse(group.maps.isEmpty, world.name)
                // Only group indices below 100 have a dungeon entrance.
                XCTAssertEqual(group.isDungeon, group.index < 100, world.name)
            }
        }
    }
}
