//
//  ScriptContextTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2025/3/3.
//

import RagnarokCore
import RagnarokResources
import XCTest
@testable import RagnarokScript

final class ScriptContextTests: XCTestCase {
    let resourceManager = ResourceManager.testing

    var scriptContext: ScriptContext {
        get async {
            await resourceManager.scriptContext()
        }
    }

    func testJobName() async throws {
        let etc01 = await scriptContext.jobName(forJobID: 46)
        XCTAssertEqual(etc01, "1_ETC_01")
    }
}
