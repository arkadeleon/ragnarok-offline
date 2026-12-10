//
//  ServerConfigurationTests.swift
//  RagnarokServerConfigurationTests
//
//  Created by Leon Li on 2026/12/8.
//

import Foundation
import Testing
@testable import RagnarokServerConfiguration

@Suite("ServerConfiguration")
struct ServerConfigurationTests {
    @Test func numberUnitConversions() {
        let multiplier = ConfigurationField.Unit.multiplier(base: 100)
        #expect(multiplier.displayValue(from: 500) == 5.0)
        #expect(multiplier.rawValue(from: 2.5) == 250)
        #expect(multiplier.editableText(from: 250) == "2.5")
        #expect(multiplier.formattedValue(from: 500) == "5×")
        #expect(multiplier.parseRawValue(from: "2.5") == 250)
        #expect(multiplier.parseRawValue(from: "5x") == 500)
        #expect(multiplier.parseRawValue(from: "abc") == nil)
        #expect(multiplier.parseRawValue(from: "99999999999999999999") == nil)

        let percentage = ConfigurationField.Unit.percentage(base: 100)
        #expect(percentage.displayValue(from: 100) == 1.0)
        #expect(percentage.rawValue(from: 5.0) == 500)
        #expect(percentage.formattedValue(from: 100) == "1%")
        #expect(percentage.parseRawValue(from: "2.5%") == 250)

        let ms = ConfigurationField.Unit.milliseconds
        #expect(ms.displayValue(from: 60_000) == 60.0)
        #expect(ms.rawValue(from: 3.5) == 3_500)
        #expect(ms.formattedValue(from: 3_500) == "3.5 s")
        #expect(ms.parseRawValue(from: "3.5s") == 3_500)
    }

    @Test func validationAndDependencies() throws {
        let cardField = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_card"))
        )
        #expect(cardField.validate(.int(1_000_000)) == nil)
        #expect(cardField.validate(.int(1_000_001)) == .outOfRange(0...1_000_000))
        #expect(cardField.validate(.bool(true)) == .typeMismatch)

        let basePenaltyField = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(targetFile: .battleConf, key: "death_penalty_base"))
        )
        let builder = ConfigurationBuilder()
        #expect(builder.areDependenciesSatisfied(for: basePenaltyField, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: basePenaltyField, customValues: [
            ConfigurationField.deathPenaltyTypeID: .int(0),
        ]))
    }

    @Test func builderMergesCustomValuesAndProtectsBaseline() {
        let builder = ConfigurationBuilder()
        let baseExpID = ConfigurationField.ID(targetFile: .battleConf, key: "base_exp_rate")
        let jobExpID = ConfigurationField.ID(targetFile: .battleConf, key: "job_exp_rate")
        let cardRateID = ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_card")
        let areaSizeID = ConfigurationField.ID(targetFile: .battleConf, key: "area_size")

        let customValues: [ConfigurationField.ID : ConfigurationValue] = [
            baseExpID: .int(500),        // valid custom value
            jobExpID: .int(100),         // equals default -> omitted
            cardRateID: .int(2_000_000), // exceeds 1_000_000 -> rejected
            areaSizeID: .int(10),        // protected system key -> rejected
        ]

        let config = builder.build(mode: .renewal, customValues: customValues)
        let expectedBattleConf = """
            area_size: 26
            max_walk_path: 32
            base_exp_rate: 500
            """
        #expect(config.battleConf == expectedBattleConf)
        #expect(builder.isModified(baseExpID, customValues: customValues))
        #expect(!builder.isModified(jobExpID, customValues: customValues))
        #expect(!builder.isModified(cardRateID, customValues: customValues))
    }

    @Test func preferencesIsolateModesAndRoundTripJSON() throws {
        var preferences = ServerConfigurationPreferences()
        preferences.applyPreset(.lowRate, mode: .renewal)

        #expect(preferences.hasCustomizations(for: .renewal))
        #expect(!preferences.hasCustomizations(for: .prerenewal))

        let data = try JSONEncoder().encode(preferences)
        let decoded = try JSONDecoder().decode(ServerConfigurationPreferences.self, from: data)
        #expect(decoded == preferences)
        #expect(decoded.configuration(for: .renewal).battleConf?.contains("base_exp_rate: 500") == true)
        #expect(decoded.configuration(for: .prerenewal) == ConfigurationBuilder.appBaseline)

        preferences.reset(for: .renewal)
        #expect(!preferences.hasCustomizations(for: .renewal))
    }

    @Test func presetMatchingAndCategoryReset() {
        var preferences = ServerConfigurationPreferences()
        #expect(preferences.matchesPreset(.official, mode: .renewal))

        preferences.applyPreset(.lowRate, mode: .renewal)
        #expect(preferences.matchesPreset(.lowRate, mode: .renewal))
        #expect(preferences.modifiedFieldCount(in: .experience, mode: .renewal) == 5)
        #expect(preferences.modifiedFieldCount(in: .drops, mode: .renewal) == 6)

        preferences.resetCategory(.drops, mode: .renewal)
        #expect(preferences.modifiedFieldCount(in: .drops, mode: .renewal) == 0)
        #expect(preferences.modifiedFieldCount(in: .experience, mode: .renewal) == 5)
        #expect(!preferences.matchesPreset(.lowRate, mode: .renewal))
    }
}
