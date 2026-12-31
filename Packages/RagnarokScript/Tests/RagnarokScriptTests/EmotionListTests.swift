//
//  EmotionListTests.swift
//  RagnarokScriptTests
//
//  Created by Leon Li on 2026/12/31.
//

import RagnarokResources
import XCTest
@testable import RagnarokScript

final class EmotionListTests: XCTestCase {
    func testEntries() async throws {
        let emotionList = await ResourceManager.testing.emotionList()

        let surpriseID = try XCTUnwrap(emotionList.emotionID(named: "ET_SURPRISE"))
        XCTAssertEqual(surpriseID, 0)
        let surprise = try XCTUnwrap(emotionList.entry(forEmotionID: surpriseID))
        XCTAssertEqual(surprise.actionIndex, 0)
        XCTAssertEqual(surprise.messageStringID, 544)
        XCTAssertFalse(surprise.isChatProhibit)

        let think = try XCTUnwrap(emotionList.entry(forEmotionID: 9))
        XCTAssertEqual(think.actionIndex, 10)

        let bigThrob = try XCTUnwrap(emotionList.entry(forEmotionID: 14))
        XCTAssertEqual(bigThrob.actionIndex, 4)

        let chatProhibitID = try XCTUnwrap(emotionList.chatProhibitEmotionID)
        let chatProhibit = try XCTUnwrap(emotionList.entry(forEmotionID: chatProhibitID))
        XCTAssertTrue(chatProhibit.isChatProhibit)
        XCTAssertEqual(chatProhibit.actionIndex, 1000)

        let diceID = try XCTUnwrap(emotionList.diceEmotionID)
        XCTAssertEqual(emotionList.emotionID(forCommand: "/dice"), diceID)
        XCTAssertEqual(emotionList.emotionID(forCommand: "DICE"), diceID)

        let yutID = try XCTUnwrap(emotionList.yutEmotionID)
        let yut = try XCTUnwrap(emotionList.entry(forEmotionID: yutID))
        XCTAssertEqual(yut.actionIndex, 86)
    }
}
