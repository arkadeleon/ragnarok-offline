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
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "item_rate_card"))
        )
        #expect(cardField.validate(.int(1_000_000)) == nil)
        #expect(cardField.validate(.int(1_000_001)) == .outOfRange(0...1_000_000))
        #expect(cardField.validate(.bool(true)) == .typeMismatch)

        let basePenaltyField = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "death_penalty_base"))
        )
        let builder = ConfigurationBuilder()
        #expect(builder.areDependenciesSatisfied(for: basePenaltyField, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: basePenaltyField, customValues: [
            ConfigurationField.deathPenaltyTypeID: .int(0),
        ]))
    }

    @Test func builderMergesCustomValuesAndProtectsBaseline() {
        let builder = ConfigurationBuilder()
        let baseExpID = ConfigurationField.ID(target: .battleConf, key: "base_exp_rate")
        let jobExpID = ConfigurationField.ID(target: .battleConf, key: "job_exp_rate")
        let cardRateID = ConfigurationField.ID(target: .battleConf, key: "item_rate_card")
        let areaSizeID = ConfigurationField.ID(target: .battleConf, key: "area_size")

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

    @Test func preferencesIsolateModeSelectionAndRoundTripJSON() throws {
        var preferences = ServerConfigurationPreferences()
        #expect(preferences.selectedProfileID(for: .renewal) == ServerConfigurationProfile.officialID)
        #expect(!preferences.hasCustomizations(for: .renewal))

        preferences.selectProfile(ServerConfigurationProfile.lowRateID, for: .renewal)
        #expect(preferences.hasCustomizations(for: .renewal))
        #expect(!preferences.hasCustomizations(for: .prerenewal))

        let data = try JSONEncoder().encode(preferences)
        let decoded = try JSONDecoder().decode(ServerConfigurationPreferences.self, from: data)
        #expect(decoded == preferences)
        #expect(decoded.configuration(for: .renewal).battleConf?.contains("base_exp_rate: 500") == true)
        #expect(decoded.configuration(for: .prerenewal) == ConfigurationBuilder.appBaseline)

        preferences.reset(for: .renewal)
        #expect(preferences.selectedProfileID(for: .renewal) == ServerConfigurationProfile.officialID)
        #expect(!preferences.hasCustomizations(for: .renewal))
    }

    @Test func customProfileLifecycleAndPresetProtection() {
        var preferences = ServerConfigurationPreferences()
        let baseExpID = ConfigurationField.ID(target: .battleConf, key: "base_exp_rate")

        // Preset profiles cannot be modified or deleted.
        preferences.setValue(.int(900), for: baseExpID, in: ServerConfigurationProfile.officialID, mode: .renewal)
        #expect(preferences.values(for: ServerConfigurationProfile.officialID).isEmpty)

        // Duplicate preset profile into a custom profile.
        let custom = preferences.addCustomProfile(name: "Weekend Farm", duplicating: ServerConfigurationProfile.lowRateID)
        #expect(preferences.modifiedFieldCount(in: .experience, in: custom.id, mode: .renewal) == 5)
        #expect(preferences.modifiedFieldCount(in: .drops, in: custom.id, mode: .renewal) == 6)

        preferences.selectProfile(custom.id, for: .renewal)
        #expect(preferences.isSelected(custom.id, for: .renewal))
        #expect(preferences.isSelected(ServerConfigurationProfile.officialID, for: .prerenewal))

        preferences.renameProfile(custom.id, to: "Card Hunt")
        #expect(preferences.profile(for: custom.id)?.name == "Card Hunt")

        preferences.resetField(baseExpID, in: custom.id)
        #expect(preferences.modifiedFieldCount(in: .experience, in: custom.id, mode: .renewal) == 4)
        #expect(preferences.modifiedFieldCount(in: .drops, in: custom.id, mode: .renewal) == 6)

        // Deleting an active custom profile reverts that mode to Official.
        preferences.deleteProfile(custom.id)
        #expect(preferences.profile(for: custom.id) == nil)
        #expect(preferences.selectedProfileID(for: .renewal) == ServerConfigurationProfile.officialID)

        // Default names auto-increment when adding multiple profiles.
        let first = preferences.addCustomProfile()
        let second = preferences.addCustomProfile()
        #expect(first.name != second.name)
        #expect(second.name.hasSuffix(" 2"))
    }

    @Test func groupsYAMLSynthesis() {
        let builder = ConfigurationBuilder()
        let mapmoveID = ConfigurationField.ID(target: .groupsCommands, key: "mapmove")
        let goID = ConfigurationField.ID(target: .groupsCommands, key: "go")
        let autolootID = ConfigurationField.ID(target: .groupsCommands, key: "autoloot")
        let anyWarpID = ConfigurationField.ID(target: .groupsPermissions, key: "any_warp")

        // Default baseline enables only mapmove (@warp).
        let defaultConfig = builder.build(mode: .renewal, customValues: [:])
        #expect(defaultConfig.groups == ConfigurationBuilder.appBaseline.groups)
        #expect(!builder.isModified(mapmoveID, customValues: [:]))

        // Adding commands and permissions outputs sorted Commands and Permissions blocks.
        let customized = builder.build(mode: .renewal, customValues: [
            goID: .bool(true),
            autolootID: .bool(true),
            anyWarpID: .bool(true),
        ])
        let expectedGroups = """
            Header:
              Type: PLAYER_GROUP_DB
              Version: 1

            Body:
              - Id: 0
                Commands:
                  autoloot: true
                  go: true
                  mapmove: true
                Permissions:
                  any_warp: true
            """
        #expect(customized.groups == expectedGroups)

        // Disabling mapmove with no other commands or permissions omits groups.yml import.
        let disabledWarp = builder.build(mode: .renewal, customValues: [
            mapmoveID: .bool(false),
        ])
        #expect(disabledWarp.groups == nil)
        #expect(builder.isModified(mapmoveID, customValues: [mapmoveID: .bool(false)]))
    }

    @Test func categoryFieldSectionsAndModeFiltering() {
        // Unsectioned category remains a single untitled section.
        let dropSections = ConfigurationCategory.drops.sections(for: .renewal)
        #expect(dropSections.count == 1)
        #expect(dropSections[0].title == nil)
        #expect(dropSections[0].fields.count == 6)

        // Experience category splits into EXP Rates and Death Penalty.
        let expSections = ConfigurationCategory.experience.sections(for: .renewal)
        #expect(expSections.map(\.id) == ["experience.rates", "experience.death_penalty"])
        #expect(expSections.map(\.fields.count) == [4, 3])

        // Commands category splits into QoL, GM, and Permissions.
        let commandSections = ConfigurationCategory.commands.sections(for: .renewal)
        #expect(commandSections.map(\.id) == ["commands.qol", "commands.gm", "commands.permissions"])
        #expect(commandSections.map(\.fields.count) == [11, 15, 3])

        // Sections whose fields do not apply to the active mode are omitted automatically.
        let syntheticSections = [
            ConfigurationCategory.Section(
                id: "shared",
                title: "Shared",
                fields: [
                    ConfigurationField(
                        target: .battleConf,
                        key: "shared_key",
                        sourceFile: "battle/player.conf",
                        modeScope: .all,
                        kind: .bool(format: .yesNo),
                        confDefault: .bool(false),
                        title: "Shared",
                        description: ""
                    ),
                ]
            ),
            ConfigurationCategory.Section(
                id: "renewal",
                title: "Renewal",
                fields: [
                    ConfigurationField(
                        target: .battleConf,
                        key: "renewal_key",
                        sourceFile: "battle/player.conf",
                        modeScope: .renewalOnly,
                        kind: .bool(format: .yesNo),
                        confDefault: .bool(false),
                        title: "Renewal",
                        description: ""
                    ),
                ]
            ),
        ]
        let prerenewalFiltered = syntheticSections.compactMap { $0.filtered(for: .prerenewal) }
        #expect(prerenewalFiltered.map(\.id) == ["shared"])

        let renewalFiltered = syntheticSections.compactMap { $0.filtered(for: .renewal) }
        #expect(renewalFiltered.map(\.id) == ["shared", "renewal"])
    }
}
