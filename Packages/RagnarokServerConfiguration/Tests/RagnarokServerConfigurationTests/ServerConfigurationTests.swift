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
    @Test func catalogIntegrityAndPresets() throws {
        #expect(ConfigurationCategory.all.count == 11)
        #expect(ConfigurationField.all.count == 525)

        var seenFieldIDs: Set<ConfigurationField.ID> = []
        var seenEmittedIDs: Set<ConfigurationField.ID> = []
        for field in ConfigurationField.all {
            #expect(seenFieldIDs.insert(field.id).inserted)
            #expect(!ConfigurationField.protectedIDs.contains(field.id))

            switch field.kind {
            case .intRange(let minKey, let maxKey, _, _, _):
                let minID = ConfigurationField.ID(target: field.target, key: minKey)
                let maxID = ConfigurationField.ID(target: field.target, key: maxKey)
                #expect(seenEmittedIDs.insert(minID).inserted)
                #expect(seenEmittedIDs.insert(maxID).inserted)
                #expect(!ConfigurationField.protectedIDs.contains(minID))
                #expect(!ConfigurationField.protectedIDs.contains(maxID))
            default:
                #expect(seenEmittedIDs.insert(field.id).inserted)
            }

            #expect(field.validate(field.confDefault) == nil)
            #expect(field.validate(field.effectiveDefault) == nil)

            for dependency in field.dependencies {
                #expect(dependency.fieldID != field.id)
                #expect(ConfigurationField.field(for: dependency.fieldID) != nil)
            }
        }
        #expect(seenEmittedIDs.count == 529)

        let builder = ConfigurationBuilder()
        for preset in ServerConfigurationProfile.presets {
            for (fieldID, value) in preset.values {
                let field = try #require(ConfigurationField.field(for: fieldID))
                #expect(!ConfigurationField.protectedIDs.contains(fieldID))
                #expect(field.validate(value) == nil)
            }

            for mode in ServerConfigurationMode.allCases {
                var preferences = ServerConfigurationPreferences()
                let custom = preferences.addCustomProfile(name: "Audit \(preset.id)", duplicating: preset.id)
                preferences.selectProfile(custom.id, for: mode)

                for fieldID in preset.values.keys {
                    preferences.resetField(fieldID, in: custom.id)
                }
                #expect(preferences.values(for: custom.id).isEmpty)
                #expect(preferences.configuration(for: mode) == ConfigurationBuilder.appBaseline)
                #expect(builder.build(mode: mode, customValues: preferences.values(for: custom.id)) == ConfigurationBuilder.appBaseline)
            }
        }
    }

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

        let germanLocale = Locale(identifier: "de_DE")
        #expect(multiplier.editableText(from: 250, locale: germanLocale) == "2,5")
        #expect(multiplier.formattedValue(from: 250, locale: germanLocale) == "2,5×")
        #expect(multiplier.parseRawValue(from: "2,5", locale: germanLocale) == 250)
    }

    @Test func fieldValidationSerializationAndDependencies() throws {
        // Int range bounds and type checking.
        let cardField = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "item_rate_card"))
        )
        #expect(cardField.validate(.int(1_000_000)) == nil)
        #expect(cardField.validate(.int(1_000_001)) == .outOfRange(0...1_000_000))
        #expect(cardField.validate(.bool(true)) == .typeMismatch)

        // Enumeration validation.
        let maxLvPenalty = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "death_penalty_maxlv"))
        )
        #expect(maxLvPenalty.validate(.int(3)) == nil)
        #expect(maxLvPenalty.validate(.int(4)) == .invalidEnumValue(4))

        // Bool on/off format and decimal vs. hex bitmask serialization.
        let pillarID = ConfigurationField.ID(target: .battleConf, key: "rndopt_drop_pillar")
        let showMobInfoID = ConfigurationField.ID(target: .battleConf, key: "show_mob_info")
        let monsterAIID = ConfigurationField.ID(target: .battleConf, key: "monster_ai")
        let produceNameField = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "produce_item_name_input"))
        )
        #expect(produceNameField.effectiveDefault == .int(0x03))
        #expect(produceNameField.serialize(.int(0x80 | 0x04)) == "0x84")

        let builder = ConfigurationBuilder()
        let serializedConf = try #require(builder.build(mode: .renewal, customValues: [
            pillarID: .bool(false),
            showMobInfoID: .int(1 | 4),
            monsterAIID: .int(0x0040 | 0x0100),
        ]).battleConf)
        #expect(serializedConf.contains("rndopt_drop_pillar: off"))
        #expect(serializedConf.contains("show_mob_info: 5"))
        #expect(serializedConf.contains("monster_ai: 0x140"))

        // Dependencies (.notEquals and .equals).
        let basePenaltyField = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "death_penalty_base"))
        )
        #expect(builder.areDependenciesSatisfied(for: basePenaltyField, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: basePenaltyField, customValues: [
            ConfigurationField.deathPenaltyTypeID: .int(0),
        ]))

        let multiBaseField = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "multi_level_up_base"))
        )
        #expect(!builder.areDependenciesSatisfied(for: multiBaseField, customValues: [:]))
        #expect(builder.areDependenciesSatisfied(for: multiBaseField, customValues: [
            ConfigurationField.multiLevelUpID: .bool(true),
        ]))
    }

    @Test func intRangeFieldValidationSerializationAndReset() throws {
        let cardRangeID = ConfigurationField.ID(target: .battleConf, key: "item_drop_card")
        let cardRangeField = try #require(ConfigurationField.field(for: cardRangeID))

        #expect(cardRangeField.validate(.intRange(0...1)) == nil)
        #expect(cardRangeField.validate(.intRange(0...0)) == .outOfRange(1...10_000))
        #expect(cardRangeField.validate(.intRange(-1...100)) == .outOfRange(0...10_000))
        #expect(cardRangeField.validate(.int(100)) == .typeMismatch)
        #expect(cardRangeField.formattedValue(.intRange(1...10_000)) == "0.01% – 100%")

        var preferences = ServerConfigurationPreferences()
        let profile = preferences.addCustomProfile(name: "Drops Range Test")
        preferences.selectProfile(profile.id, for: .renewal)

        // Modifying only min emits only the min key.
        preferences.setValue(.intRange(100...10_000), for: cardRangeID, in: profile.id, mode: .renewal)
        let minOnlyConf = try #require(preferences.configuration(for: .renewal).battleConf)
        #expect(minOnlyConf.contains("item_drop_card_min: 100"))
        #expect(!minOnlyConf.contains("item_drop_card_max"))

        // Modifying both emits both keys and round-trips through JSON.
        preferences.setValue(.intRange(100...5000), for: cardRangeID, in: profile.id, mode: .renewal)
        let bothConf = try #require(preferences.configuration(for: .renewal).battleConf)
        #expect(bothConf.contains("item_drop_card_min: 100"))
        #expect(bothConf.contains("item_drop_card_max: 5000"))

        let encoded = try JSONEncoder().encode(preferences)
        let decoded = try JSONDecoder().decode(ServerConfigurationPreferences.self, from: encoded)
        #expect(decoded == preferences)
        #expect(decoded.value(for: cardRangeField, in: profile.id) == .intRange(100...5000))

        // Resetting omits both keys.
        preferences.resetField(cardRangeID, in: profile.id)
        #expect(!preferences.isModified(cardRangeField, in: profile.id))
        let resetConf = try #require(preferences.configuration(for: .renewal).battleConf)
        #expect(!resetConf.contains("item_drop_card_min"))
        #expect(!resetConf.contains("item_drop_card_max"))
    }

    @Test func modeFilteringHidesInapplicableSectionsAndKeys() throws {
        // Renewal includes 4th Job section and hides Pre-Renewal-only max_def.
        let renewalSectionIDs = ConfigurationCategory.player.sections(for: .renewal).map(\.id)
        let prerenewalSectionIDs = ConfigurationCategory.player.sections(for: .prerenewal).map(\.id)
        #expect(renewalSectionIDs.contains("player.fourth_job"))
        #expect(!prerenewalSectionIDs.contains("player.fourth_job"))

        let maxDefID = ConfigurationField.ID(target: .battleConf, key: "max_def")
        let maxApID = ConfigurationField.ID(target: .battleConf, key: "max_ap")
        let homExpGainID = ConfigurationField.ID(target: .battleConf, key: "homunculus_exp_gain")

        #expect(!ConfigurationCategory.player.fields(for: .renewal).contains(where: { $0.id == maxDefID }))
        #expect(ConfigurationCategory.player.fields(for: .prerenewal).contains(where: { $0.id == maxDefID }))
        #expect(ConfigurationCategory.homunculus.fields(for: .renewal).contains(where: { $0.id == homExpGainID }))
        #expect(!ConfigurationCategory.homunculus.fields(for: .prerenewal).contains(where: { $0.id == homExpGainID }))

        let builder = ConfigurationBuilder()
        let mixedValues: [ConfigurationField.ID : ConfigurationValue] = [
            maxDefID: .int(150),
            maxApID: .int(2000),
            homExpGainID: .int(25),
        ]

        let renewalConf = try #require(builder.build(mode: .renewal, customValues: mixedValues).battleConf)
        #expect(!renewalConf.contains("max_def"))
        #expect(renewalConf.contains("max_ap: 2000"))
        #expect(renewalConf.contains("homunculus_exp_gain: 25"))

        let prerenewalConf = try #require(builder.build(mode: .prerenewal, customValues: mixedValues).battleConf)
        #expect(prerenewalConf.contains("max_def: 150"))
        #expect(!prerenewalConf.contains("max_ap"))
        #expect(!prerenewalConf.contains("homunculus_exp_gain"))
    }

    @Test func builderMergesConfFilesProtectsBaselineAndHonorsAppDefaults() throws {
        let builder = ConfigurationBuilder()
        let baseExpID = ConfigurationField.ID(target: .battleConf, key: "base_exp_rate")
        let jobExpID = ConfigurationField.ID(target: .battleConf, key: "job_exp_rate")
        let cardRateID = ConfigurationField.ID(target: .battleConf, key: "item_rate_card")
        let areaSizeID = ConfigurationField.ID(target: .battleConf, key: "area_size")

        let customBattleValues: [ConfigurationField.ID : ConfigurationValue] = [
            baseExpID: .int(500),        // valid custom value
            jobExpID: .int(100),         // equals default -> omitted
            cardRateID: .int(2_000_000), // exceeds 1_000_000 -> rejected
            areaSizeID: .int(10),        // protected system key -> rejected
        ]

        let battleConfig = builder.build(mode: .renewal, customValues: customBattleValues)
        let expectedBattleConf = """
            area_size: 26
            max_walk_path: 32
            base_exp_rate: 500
            """
        #expect(battleConfig.battleConf == expectedBattleConf)
        #expect(builder.isModified(baseExpID, customValues: customBattleValues))
        #expect(!builder.isModified(jobExpID, customValues: customBattleValues))
        #expect(!builder.isModified(cardRateID, customValues: customBattleValues))

        // char_del_delay uses appDefault 0 (while confDefault is 86400) and protects login_ip.
        let delDelayID = ConfigurationField.ID(target: .charConf, key: "char_del_delay")
        let delDelayField = try #require(ConfigurationField.field(for: delDelayID))
        #expect(delDelayField.confDefault == .int(86_400))
        #expect(delDelayField.effectiveDefault == .int(0))
        #expect(!builder.isModified(delDelayID, customValues: [:]))
        #expect(builder.build(mode: .renewal, customValues: [:]).charConf == ConfigurationBuilder.appBaseline.charConf)

        let startZenyID = ConfigurationField.ID(target: .charConf, key: "start_zeny")
        let loginIPID = ConfigurationField.ID(target: .charConf, key: "login_ip")
        let customCharConf = try #require(builder.build(mode: .renewal, customValues: [
            startZenyID: .int(50_000),
            delDelayID: .int(3600),
            loginIPID: .string("0.0.0.0"), // protected -> ignored
        ]).charConf)
        #expect(customCharConf.contains("login_ip: 127.0.0.1"))
        #expect(!customCharConf.contains("0.0.0.0"))
        #expect(customCharConf.contains("start_zeny: 50000"))
        #expect(customCharConf.contains("char_del_delay: 3600"))
    }

    @Test func groupsYAMLSynthesis() {
        let builder = ConfigurationBuilder()
        let mapmoveID = ConfigurationField.ID(target: .groupsCommands, key: "mapmove")
        let goID = ConfigurationField.ID(target: .groupsCommands, key: "go")
        let autolootID = ConfigurationField.ID(target: .groupsCommands, key: "autoloot")
        let resurrectID = ConfigurationField.ID(target: .groupsCommands, key: "resurrect")
        let anyWarpID = ConfigurationField.ID(target: .groupsPermissions, key: "any_warp")
        let canTradeID = ConfigurationField.ID(target: .groupsPermissions, key: "can_trade")

        // Default baseline enables only mapmove (@warp); confDefault: true entries stay omitted.
        let defaultConfig = builder.build(mode: .renewal, customValues: [:])
        #expect(defaultConfig.groups == ConfigurationBuilder.appBaseline.groups)
        #expect(!builder.isModified(mapmoveID, customValues: [:]))
        #expect(!builder.isModified(resurrectID, customValues: [:]))
        #expect(!builder.isModified(canTradeID, customValues: [:]))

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

        // Disabling confDefault: true commands/permissions emits explicit false overrides.
        let disabledDefaults = builder.build(mode: .renewal, customValues: [
            resurrectID: .bool(false),
            canTradeID: .bool(false),
        ])
        let expectedDisabledDefaults = """
            Header:
              Type: PLAYER_GROUP_DB
              Version: 1

            Body:
              - Id: 0
                Commands:
                  mapmove: true
                  resurrect: false
                Permissions:
                  can_trade: false
            """
        #expect(disabledDefaults.groups == expectedDisabledDefaults)
        #expect(builder.isModified(resurrectID, customValues: [resurrectID: .bool(false)]))
        #expect(builder.isModified(canTradeID, customValues: [canTradeID: .bool(false)]))

        // Disabling mapmove with no other commands or permissions omits groups.yml import.
        let disabledWarp = builder.build(mode: .renewal, customValues: [
            mapmoveID: .bool(false),
        ])
        #expect(disabledWarp.groups == nil)
        #expect(builder.isModified(mapmoveID, customValues: [mapmoveID: .bool(false)]))
    }

    @Test func preferencesIsolateModeSelectionAndRoundTripJSON() throws {
        var preferences = ServerConfigurationPreferences()
        let builder = ConfigurationBuilder()
        let expectedDevelopmentConfig = builder.build(mode: .renewal, customValues: ServerConfigurationProfile.development.values)
        #expect(preferences.selectedProfileID(for: .renewal) == ServerConfigurationProfile.developmentID)
        #expect(preferences.configuration(for: .renewal) == expectedDevelopmentConfig)
        #expect(expectedDevelopmentConfig.groups?.contains("item: true") == true)
        #expect(expectedDevelopmentConfig.groups?.contains("any_warp: true") == true)

        preferences.selectProfile(ServerConfigurationProfile.lowRateID, for: .renewal)
        #expect(preferences.selectedProfileID(for: .renewal) == ServerConfigurationProfile.lowRateID)
        #expect(preferences.selectedProfileID(for: .prerenewal) == ServerConfigurationProfile.developmentID)

        let data = try JSONEncoder().encode(preferences)
        let decoded = try JSONDecoder().decode(ServerConfigurationPreferences.self, from: data)
        #expect(decoded == preferences)
        #expect(decoded.configuration(for: .renewal).battleConf?.contains("base_exp_rate: 500") == true)
        #expect(decoded.configuration(for: .prerenewal) == expectedDevelopmentConfig)

        preferences.reset(for: .renewal)
        #expect(preferences.selectedProfileID(for: .renewal) == ServerConfigurationProfile.developmentID)
        #expect(preferences.configuration(for: .renewal) == expectedDevelopmentConfig)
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
        #expect(preferences.isSelected(ServerConfigurationProfile.developmentID, for: .prerenewal))

        preferences.renameProfile(custom.id, to: "Card Hunt")
        #expect(preferences.profile(for: custom.id)?.name == "Card Hunt")

        preferences.resetField(baseExpID, in: custom.id)
        #expect(preferences.modifiedFieldCount(in: .experience, in: custom.id, mode: .renewal) == 4)
        #expect(preferences.modifiedFieldCount(in: .drops, in: custom.id, mode: .renewal) == 6)

        // Deleting an active custom profile reverts that mode to the default preset.
        preferences.deleteProfile(custom.id)
        #expect(preferences.profile(for: custom.id) == nil)
        #expect(preferences.selectedProfileID(for: .renewal) == ServerConfigurationProfile.developmentID)

        // Default names auto-increment when adding multiple profiles.
        let first = preferences.addCustomProfile()
        let second = preferences.addCustomProfile()
        #expect(first.name != second.name)
        #expect(second.name.hasSuffix(" 2"))
    }
}
