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
        // Drops category splits into 5 sections.
        let dropSections = ConfigurationCategory.drops.sections(for: .renewal)
        #expect(dropSections.map(\.id) == [
            "drops.rates",
            "drops.boss_mvp_rates",
            "drops.special_rates",
            "drops.limits",
            "drops.mechanics",
        ])
        #expect(dropSections.map(\.fields.count) == [6, 6, 3, 4, 9])

        // Experience category splits into 4 sections.
        let expSections = ConfigurationCategory.experience.sections(for: .renewal)
        #expect(expSections.map(\.id) == [
            "experience.rates",
            "experience.leveling",
            "experience.death_penalty",
            "experience.notifications",
        ])
        #expect(expSections.map(\.fields.count) == [4, 6, 4, 2])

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

    @Test func phase09FieldsValidationDependenciesAndSerialization() throws {
        let builder = ConfigurationBuilder()

        // multi_level_up_base / multi_level_up_job depend on multi_level_up == true.
        let multiBase = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "multi_level_up_base"))
        )
        #expect(!builder.areDependenciesSatisfied(for: multiBase, customValues: [:]))
        #expect(builder.areDependenciesSatisfied(for: multiBase, customValues: [
            ConfigurationField.multiLevelUpID: .bool(true),
        ]))
        #expect(multiBase.validate(.int(275)) == nil)
        #expect(multiBase.validate(.int(276)) == .outOfRange(0...275))

        // max_exp_gain_rate uses 10 = 1% percentage unit.
        let maxExpGain = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "max_exp_gain_rate"))
        )
        #expect(maxExpGain.formattedValue(.int(500)) == "50%")

        // death_penalty_maxlv supports 0...3 and depends on death_penalty_type != 0.
        let maxLvPenalty = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "death_penalty_maxlv"))
        )
        #expect(maxLvPenalty.validate(.int(3)) == nil)
        #expect(maxLvPenalty.validate(.int(4)) == .invalidEnumValue(4))
        #expect(builder.areDependenciesSatisfied(for: maxLvPenalty, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: maxLvPenalty, customValues: [
            ConfigurationField.deathPenaltyTypeID: .int(0),
        ]))

        // rndopt_drop_pillar serializes using on/off format.
        let pillarID = ConfigurationField.ID(target: .battleConf, key: "rndopt_drop_pillar")
        let pillarField = try #require(ConfigurationField.field(for: pillarID))
        #expect(pillarField.serialize(.bool(false)) == "off")
        #expect(pillarField.serialize(.bool(true)) == "on")
        let pillarConfig = builder.build(mode: .renewal, customValues: [pillarID: .bool(false)])
        #expect(pillarConfig.battleConf?.contains("rndopt_drop_pillar: off") == true)

        // flooritem_lifetime enforces minimum of 1000 ms.
        let lifetimeField = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "flooritem_lifetime"))
        )
        #expect(lifetimeField.validate(.int(999)) == .outOfRange(1000...Int(Int32.max)))
        #expect(lifetimeField.validate(.int(1000)) == nil)
    }

    @Test func dropRateIntRangeFieldValidationAndSerialization() throws {
        let cardRangeID = ConfigurationField.ID(target: .battleConf, key: "item_drop_card")
        let cardRangeField = try #require(ConfigurationField.field(for: cardRangeID))

        // Validation enforces separate minRange (0...10000) and maxRange (1...10000).
        #expect(cardRangeField.validate(.intRange(0...1)) == nil)
        #expect(cardRangeField.validate(.intRange(0...0)) == .outOfRange(1...10_000))
        #expect(cardRangeField.validate(.intRange(-1...100)) == .outOfRange(0...10_000))
        #expect(cardRangeField.validate(.int(100)) == .typeMismatch)
        #expect(cardRangeField.formattedValue(.intRange(1...10_000)) == "0.01% – 100%")

        var preferences = ServerConfigurationPreferences()
        let profile = preferences.addCustomProfile(name: "Drops Range Test")
        preferences.selectProfile(profile.id, for: .renewal)

        // Modifying only min emits only item_drop_card_min.
        preferences.setValue(.intRange(100...10_000), for: cardRangeID, in: profile.id, mode: .renewal)
        let minOnlyBattleConf = try #require(preferences.configuration(for: .renewal).battleConf)
        #expect(minOnlyBattleConf.contains("item_drop_card_min: 100"))
        #expect(!minOnlyBattleConf.contains("item_drop_card_max"))

        // Modifying both min and max emits both keys, and JSON round-trip preserves intRange.
        preferences.setValue(.intRange(100...5000), for: cardRangeID, in: profile.id, mode: .renewal)
        let bothBattleConf = try #require(preferences.configuration(for: .renewal).battleConf)
        #expect(bothBattleConf.contains("item_drop_card_min: 100"))
        #expect(bothBattleConf.contains("item_drop_card_max: 5000"))

        let encoded = try JSONEncoder().encode(preferences)
        let decoded = try JSONDecoder().decode(ServerConfigurationPreferences.self, from: encoded)
        #expect(decoded == preferences)
        #expect(decoded.value(for: cardRangeField, in: profile.id) == .intRange(100...5000))

        // Resetting restores default range and omits both keys.
        preferences.resetField(cardRangeID, in: profile.id)
        #expect(!preferences.isModified(cardRangeField, in: profile.id))
        let resetBattleConf = try #require(preferences.configuration(for: .renewal).battleConf)
        #expect(!resetBattleConf.contains("item_drop_card_min"))
        #expect(!resetBattleConf.contains("item_drop_card_max"))
    }

    @Test func phase10PlayerFieldsModeScopingAndValidation() throws {
        // Renewal hides Pre-Renewal-only max_def and includes the 4th Job section.
        let renewalSections = ConfigurationCategory.player.sections(for: .renewal)
        #expect(renewalSections.map(\.id) == [
            "player.vitals_recovery",
            "player.speed_weight",
            "player.stats_defense",
            "player.skills_behavior",
            "player.fourth_job",
        ])
        #expect(renewalSections.map(\.fields.count) == [11, 8, 6, 7, 5])

        // Pre-Renewal hides the 4th Job section automatically and includes max_def.
        let prerenewalSections = ConfigurationCategory.player.sections(for: .prerenewal)
        #expect(prerenewalSections.map(\.id) == [
            "player.vitals_recovery",
            "player.speed_weight",
            "player.stats_defense",
            "player.skills_behavior",
        ])
        #expect(prerenewalSections.map(\.fields.count) == [11, 8, 7, 7])

        // Source-verified range bounds.
        let healHP = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "natural_healhp_interval"))
        )
        #expect(healHP.validate(.int(499)) == .outOfRange(500...Int(Int32.max)))
        #expect(healHP.validate(.int(500)) == nil)

        let maxAspd = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "max_aspd"))
        )
        #expect(maxAspd.validate(.int(99)) == .outOfRange(100...199))
        #expect(maxAspd.validate(.int(199)) == nil)
        #expect(maxAspd.validate(.int(200)) == .outOfRange(100...199))

        let walkSpeed = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "max_walk_speed"))
        )
        #expect(walkSpeed.validate(.int(15_000)) == nil)
        #expect(walkSpeed.validate(.int(15_001)) == .outOfRange(100...15_000))
        #expect(walkSpeed.formattedValue(.int(300)) == "300%")

        let maxParam = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "max_parameter"))
        )
        #expect(maxParam.validate(.int(9)) == .outOfRange(10...Int(Int16.max)))
        #expect(maxParam.validate(.int(Int(Int16.max))) == nil)

        // Builder filters mode-specific keys when synthesizing battle_athena.conf.
        let maxDefID = ConfigurationField.ID(target: .battleConf, key: "max_def")
        let maxApID = ConfigurationField.ID(target: .battleConf, key: "max_ap")
        let builder = ConfigurationBuilder()
        let mixedValues: [ConfigurationField.ID : ConfigurationValue] = [
            maxDefID: .int(150),
            maxApID: .int(2000),
        ]

        let renewalConf = try #require(builder.build(mode: .renewal, customValues: mixedValues).battleConf)
        #expect(!renewalConf.contains("max_def"))
        #expect(renewalConf.contains("max_ap: 2000"))

        let prerenewalConf = try #require(builder.build(mode: .prerenewal, customValues: mixedValues).battleConf)
        #expect(prerenewalConf.contains("max_def: 150"))
        #expect(!prerenewalConf.contains("max_ap"))
    }

    @Test func phase11BattleFieldsRangesDependenciesAndBaselineProtection() throws {
        let battleSections = ConfigurationCategory.battle.sections(for: .renewal)
        #expect(battleSections.map(\.id) == [
            "battle.ammo",
            "battle.hit_critical",
            "battle.mobbing_penalty",
            "battle.equipment_break",
            "battle.combat_rules",
        ])
        #expect(battleSections.map(\.fields.count) == [3, 3, 6, 4, 5])

        // Client compatibility baseline keys must never be exposed in BattleCategory.
        let battleKeys = Set(ConfigurationCategory.battle.fields(for: .renewal).map(\.key))
        #expect(!battleKeys.contains("area_size"))
        #expect(!battleKeys.contains("max_walk_path"))

        // Hit rate intRange emits only modified min_hitrate / max_hitrate keys.
        let hitrateID = ConfigurationField.ID(target: .battleConf, key: "hitrate")
        let hitrateField = try #require(ConfigurationField.field(for: hitrateID))
        #expect(hitrateField.formattedValue(.intRange(5...100)) == "5% – 100%")
        #expect(hitrateField.validate(.intRange(0...100)) == nil)
        #expect(hitrateField.validate(.intRange(5...101)) == .outOfRange(0...100))

        let builder = ConfigurationBuilder()
        let hitrateConf = try #require(builder.build(mode: .renewal, customValues: [
            hitrateID: .intRange(20...100),
        ]).battleConf)
        #expect(hitrateConf.contains("min_hitrate: 20"))
        #expect(!hitrateConf.contains("max_hitrate"))

        // Mobbing penalty dependencies and source-verified minimums.
        let agiCount = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "agi_penalty_count"))
        )
        let vitNum = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "vit_penalty_num"))
        )
        #expect(agiCount.validate(.int(1)) == .outOfRange(2...Int(Int32.max)))
        #expect(agiCount.validate(.int(2)) == nil)
        #expect(vitNum.validate(.int(0)) == .outOfRange(1...Int(Int32.max)))
        #expect(vitNum.validate(.int(1)) == nil)

        #expect(builder.areDependenciesSatisfied(for: agiCount, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: agiCount, customValues: [
            ConfigurationField.agiPenaltyTypeID: .int(0),
        ]))
        #expect(builder.areDependenciesSatisfied(for: vitNum, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: vitNum, customValues: [
            ConfigurationField.vitPenaltyTypeID: .int(0),
        ]))
    }

    @Test func phase12MonsterFieldsBitmasksDependenciesAndNoDropOverlap() throws {
        let monsterSections = ConfigurationCategory.monster.sections(for: .renewal)
        #expect(monsterSections.map(\.id) == [
            "monster.hp_spawning",
            "monster.skills_aggro",
            "monster.display_mvp",
            "monster.behavior_ai",
        ])
        #expect(monsterSections.map(\.fields.count) == [7, 5, 4, 6])

        // MonsterCategory must not overlap with DropsCategory keys.
        let monsterKeys = Set(ConfigurationCategory.monster.fields(for: .renewal).map(\.key))
        let dropKeys = Set(ConfigurationCategory.drops.fields(for: .renewal).map(\.key))
        #expect(monsterKeys.isDisjoint(with: dropKeys))

        // Source-verified minimum bounds.
        let monsterHPRate = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "monster_hp_rate"))
        )
        let mvpHPRate = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "mvp_hp_rate"))
        )
        let respawnTime = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "mob_respawn_time"))
        )
        #expect(monsterHPRate.validate(.int(0)) == .outOfRange(1...Int(Int32.max)))
        #expect(monsterHPRate.validate(.int(1)) == nil)
        #expect(mvpHPRate.validate(.int(0)) == .outOfRange(1...Int(Int32.max)))
        #expect(mvpHPRate.validate(.int(1)) == nil)
        #expect(respawnTime.validate(.int(999)) == .outOfRange(1000...Int(Int32.max)))
        #expect(respawnTime.validate(.int(1000)) == nil)

        // Dependencies for mvp_tomb_delay and mobs_level_up_exp_rate.
        let builder = ConfigurationBuilder()
        let tombDelay = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "mvp_tomb_delay"))
        )
        #expect(builder.areDependenciesSatisfied(for: tombDelay, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: tombDelay, customValues: [
            ConfigurationField.mvpTombEnabledID: .bool(false),
        ]))

        let levelUpExpRate = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "mobs_level_up_exp_rate"))
        )
        #expect(!builder.areDependenciesSatisfied(for: levelUpExpRate, customValues: [:]))
        #expect(builder.areDependenciesSatisfied(for: levelUpExpRate, customValues: [
            ConfigurationField.mobsLevelUpID: .bool(true),
        ]))
        #expect(levelUpExpRate.validate(.int(0)) == .outOfRange(1...Int(Int32.max)))
        #expect(levelUpExpRate.validate(.int(1)) == nil)

        // Decimal vs. hex bitmask serialization.
        let showMobInfoID = ConfigurationField.ID(target: .battleConf, key: "show_mob_info")
        let monsterAIID = ConfigurationField.ID(target: .battleConf, key: "monster_ai")
        let bitmaskConf = try #require(builder.build(mode: .renewal, customValues: [
            showMobInfoID: .int(1 | 4),
            monsterAIID: .int(0x0040 | 0x0100),
        ]).battleConf)
        #expect(bitmaskConf.contains("show_mob_info: 5"))
        #expect(bitmaskConf.contains("monster_ai: 0x140"))
    }

    @Test func phase13ItemsFieldsBitmaskEnumAndDependencies() throws {
        let itemsSections = ConfigurationCategory.items.sections(for: .renewal)
        #expect(itemsSections.map(\.id) == [
            "items.crafting",
            "items.usage_summon",
            "items.cards_effects",
            "items.equipment_rental",
        ])
        #expect(itemsSections.map(\.fields.count) == [3, 4, 2, 5])

        // Hex bitmask default (0x03) and custom serialization for produce_item_name_input.
        let produceNameID = ConfigurationField.ID(target: .battleConf, key: "produce_item_name_input")
        let produceNameField = try #require(ConfigurationField.field(for: produceNameID))
        #expect(produceNameField.effectiveDefault == .int(0x03))
        #expect(produceNameField.serialize(.int(0x80 | 0x04)) == "0x84")

        let builder = ConfigurationBuilder()
        let itemsConf = try #require(builder.build(mode: .renewal, customValues: [
            produceNameID: .int(0x01 | 0x02 | 0x08 | 0x80),
        ]).battleConf)
        #expect(itemsConf.contains("produce_item_name_input: 0x8B"))

        // default_bind_on_equip allows 0...4 and rejects out-of-range enum values.
        let bindOnEquip = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "default_bind_on_equip"))
        )
        #expect(bindOnEquip.validate(.int(0)) == nil)
        #expect(bindOnEquip.validate(.int(4)) == nil)
        #expect(bindOnEquip.validate(.int(5)) == .invalidEnumValue(5))

        // gtb_sc_immunity formats as percentage and item_use_interval as seconds.
        let gtbImmunity = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "gtb_sc_immunity"))
        )
        #expect(gtbImmunity.formattedValue(.int(50)) == "50%")

        let itemInterval = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "item_use_interval"))
        )
        #expect(itemInterval.formattedValue(.int(100)) == "0.1 s")

        // rental_item_novalue depends on rental_transaction == true.
        let rentalNoValue = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "rental_item_novalue"))
        )
        #expect(builder.areDependenciesSatisfied(for: rentalNoValue, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: rentalNoValue, customValues: [
            ConfigurationField.rentalTransactionID: .bool(false),
        ]))
    }

    @Test func phase14PetAndHomunculusFieldsModeScopeValidationAndBitmask() throws {
        // Pet category splits into 3 sections (17 fields).
        let petSections = ConfigurationCategory.pet.sections(for: .renewal)
        #expect(petSections.map(\.id) == [
            "pet.catching_care",
            "pet.equipment",
            "pet.combat_support",
        ])
        #expect(petSections.map(\.fields.count) == [7, 2, 8])

        // Homunculus category splits into 3 sections and filters homunculus_exp_gain in Pre-Renewal.
        let homRenewalSections = ConfigurationCategory.homunculus.sections(for: .renewal)
        #expect(homRenewalSections.map(\.id) == [
            "homunculus.care_evolution",
            "homunculus.growth_levels",
            "homunculus.behavior",
        ])
        #expect(homRenewalSections.map(\.fields.count) == [5, 4, 3])

        let homPrerenewalSections = ConfigurationCategory.homunculus.sections(for: .prerenewal)
        #expect(homPrerenewalSections.map(\.fields.count) == [5, 3, 3])

        // Source-verified bounds in PetCategory.
        let hungryDelay = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "pet_hungry_delay_rate"))
        )
        #expect(hungryDelay.validate(.int(9)) == .outOfRange(10...Int(Int32.max)))
        #expect(hungryDelay.validate(.int(10)) == nil)

        let minFriendly = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "pet_support_min_friendly"))
        )
        #expect(minFriendly.validate(.int(950)) == nil)
        #expect(minFriendly.validate(.int(951)) == .outOfRange(0...950))

        let walkSpeed = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "pet_walk_speed"))
        )
        #expect(walkSpeed.validate(.int(0)) == .invalidEnumValue(0))
        #expect(walkSpeed.validate(.int(1)) == nil)
        #expect(walkSpeed.validate(.int(3)) == nil)
        #expect(walkSpeed.validate(.int(4)) == .invalidEnumValue(4))

        // pet_attack_exp_rate depends on pet_attack_exp_to_master == true.
        let builder = ConfigurationBuilder()
        let petExpRate = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .battleConf, key: "pet_attack_exp_rate"))
        )
        #expect(!builder.areDependenciesSatisfied(for: petExpRate, customValues: [:]))
        #expect(builder.areDependenciesSatisfied(for: petExpRate, customValues: [
            ConfigurationField.petAttackExpToMasterID: .bool(true),
        ]))

        // homunculus_exp_gain is emitted only in Renewal; hom_setting serializes as hex bitmask.
        let homExpGainID = ConfigurationField.ID(target: .battleConf, key: "homunculus_exp_gain")
        let homSettingID = ConfigurationField.ID(target: .battleConf, key: "hom_setting")
        let homValues: [ConfigurationField.ID : ConfigurationValue] = [
            homExpGainID: .int(25),
            homSettingID: .int(0x01 | 0x08 | 0x20),
        ]

        let renewalConf = try #require(builder.build(mode: .renewal, customValues: homValues).battleConf)
        #expect(renewalConf.contains("homunculus_exp_gain: 25"))
        #expect(renewalConf.contains("hom_setting: 0x29"))

        let prerenewalConf = try #require(builder.build(mode: .prerenewal, customValues: homValues).battleConf)
        #expect(!prerenewalConf.contains("homunculus_exp_gain"))
        #expect(prerenewalConf.contains("hom_setting: 0x29"))
    }

    @Test func phase15PartyAndCharacterFieldsCharConfSynthesisAndProtection() throws {
        // All 11 V1 categories are registered.
        #expect(ConfigurationCategory.all.map(\.id) == [
            "experience",
            "drops",
            "player",
            "battle",
            "monster",
            "items",
            "pet",
            "homunculus",
            "party",
            "character",
            "commands",
        ])

        // Party category has 1 untitled section with 5 fields.
        let partySections = ConfigurationCategory.party.sections(for: .renewal)
        #expect(partySections.map(\.id) == ["party.general"])
        #expect(partySections.first?.title == nil)
        #expect(partySections.map(\.fields.count) == [5])

        // Character category splits into 3 sections with 8 fields.
        let charSections = ConfigurationCategory.character.sections(for: .renewal)
        #expect(charSections.map(\.id) == [
            "character.creation",
            "character.deletion",
            "character.slot_movement",
        ])
        #expect(charSections.map(\.fields.count) == [3, 3, 2])

        // Protected char_athena.conf baseline keys must never be exposed in CharacterCategory.
        let charKeys = Set(ConfigurationCategory.character.fields(for: .renewal).map(\.key))
        #expect(!charKeys.contains("login_ip"))
        #expect(!charKeys.contains("stdout_with_ansisequence"))
        #expect(!charKeys.contains("char_name_option"))
        #expect(!charKeys.contains("pincode_enabled"))

        // char_del_delay uses appDefault 0 (while confDefault is 86400) and appends override only when modified.
        let delDelayID = ConfigurationField.ID(target: .charConf, key: "char_del_delay")
        let delDelayField = try #require(ConfigurationField.field(for: delDelayID))
        #expect(delDelayField.confDefault == .int(86_400))
        #expect(delDelayField.effectiveDefault == .int(0))

        let builder = ConfigurationBuilder()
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

        // char_moves_unlimited depends on char_move_enabled == true.
        let movesUnlimited = try #require(
            ConfigurationField.field(for: ConfigurationField.ID(target: .charConf, key: "char_moves_unlimited"))
        )
        #expect(builder.areDependenciesSatisfied(for: movesUnlimited, customValues: [:]))
        #expect(!builder.areDependenciesSatisfied(for: movesUnlimited, customValues: [
            ConfigurationField.charMoveEnabledID: .bool(false),
        ]))
    }
}
