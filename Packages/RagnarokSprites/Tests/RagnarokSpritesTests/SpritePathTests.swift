//
//  SpritePathTests.swift
//  RagnarokSpritesTests
//
//  Created by Leon Li on 2025/2/13.
//

import RagnarokCore
import RagnarokResources
import RagnarokScript
import XCTest
@testable import RagnarokSprites

final class SpritePathTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    func testSpriteResourcePath() async throws {
        let pathGenerator = SpritePathGenerator()
        let path = pathGenerator.generatePlayerBodySpritePath(job: 0, gender: .male)!
        XCTAssertEqual(path.components, ["data", "sprite", "인간족", "몸통", "남", "초보자_남"])
    }
}
