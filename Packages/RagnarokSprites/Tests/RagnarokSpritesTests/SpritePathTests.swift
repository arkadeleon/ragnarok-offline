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
        XCTAssertEqual(path.components, ["data", "sprite", K2L("인간족"), K2L("몸통"), K2L("남"), K2L("초보자_남")])
    }
}
