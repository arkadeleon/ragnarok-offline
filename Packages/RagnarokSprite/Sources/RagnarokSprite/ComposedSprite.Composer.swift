//
//  ComposedSprite.Composer.swift
//  RagnarokSprite
//
//  Created by Leon Li on 2025/5/12.
//

import RagnarokResources
import RagnarokScript

extension ComposedSprite {
    final class Composer {
        let configuration: ComposedSprite.Configuration
        let resourceManager: ResourceManager
        let scriptContext: ScriptContext

        init(configuration: ComposedSprite.Configuration, resourceManager: ResourceManager, scriptContext: ScriptContext) {
            self.configuration = configuration
            self.resourceManager = resourceManager
            self.scriptContext = scriptContext
        }

        func composePlayerSprite() async throws -> [ComposedSprite.Part] {
            let configuration = configuration
            let resourceManager = resourceManager
            let scriptContext = scriptContext

            var parts = try await withThrowingTaskGroup(
                of: ComposedSprite.Part?.self,
                returning: [ComposedSprite.Part].self
            ) { taskGroup in
                var parts: [ComposedSprite.Part] = []

                // Body
                let bodyPart = try await ComposedSprite.Part.generatePlayerBodyPart(
                    configuration: configuration,
                    resourceManager: resourceManager,
                    scriptContext: scriptContext
                )
                if let bodyPart {
                    parts.append(bodyPart)
                }

                // Head
                taskGroup.addTask {
                    var headPart = try await ComposedSprite.Part.generatePlayerHeadPart(
                        configuration: configuration,
                        resourceManager: resourceManager,
                        scriptContext: scriptContext
                    )
                    headPart?.parent = bodyPart?.sprite
                    return headPart
                }

                // Weapon
                taskGroup.addTask {
                    do {
                        let weaponPart = try await ComposedSprite.Part.generateWeaponPart(
                            configuration: configuration,
                            resourceManager: resourceManager,
                            scriptContext: scriptContext
                        )
                        return weaponPart
                    } catch {
                        logger.warning("Weapon sprite error: \(error)")
                        return nil
                    }
                }

                // Weapon Slash
                taskGroup.addTask {
                    do {
                        let weaponSlashPart = try await ComposedSprite.Part.generateWeaponSlashPart(
                            configuration: configuration,
                            resourceManager: resourceManager,
                            scriptContext: scriptContext
                        )
                        return weaponSlashPart
                    } catch {
                        logger.warning("Weapon slash sprite error: \(error)")
                        return nil
                    }
                }

                // Shield
                taskGroup.addTask {
                    do {
                        let shieldPart = try await ComposedSprite.Part.generateShieldPart(
                            configuration: configuration,
                            resourceManager: resourceManager,
                            scriptContext: scriptContext
                        )
                        return shieldPart
                    } catch {
                        logger.warning("Shield sprite error: \(error)")
                        return nil
                    }
                }

                // Headgears
                for headgearIndex in 0..<configuration.headgears.count {
                    taskGroup.addTask {
                        do {
                            var headgearPart = try await ComposedSprite.Part.generateHeadgearPart(
                                configuration: configuration,
                                headgearIndex: headgearIndex,
                                resourceManager: resourceManager,
                                scriptContext: scriptContext
                            )
                            headgearPart?.parent = bodyPart?.sprite
                            return headgearPart
                        } catch {
                            logger.warning("Headgear sprite error: \(error)")
                            return nil
                        }
                    }
                }

                // Garment
                taskGroup.addTask {
                    do {
                        let garmentPart = try await ComposedSprite.Part.generateGarmentPart(
                            configuration: configuration,
                            resourceManager: resourceManager,
                            scriptContext: scriptContext
                        )
                        return garmentPart
                    } catch {
                        logger.warning("Garment sprite error: \(error)")
                        return nil
                    }
                }

                // Shadow
                taskGroup.addTask {
                    try await ComposedSprite.Part.generateShadowPart(
                        configuration: configuration,
                        resourceManager: resourceManager,
                        scriptContext: scriptContext
                    )
                }

                for try await part in taskGroup.compactMap(\.self) {
                    parts.append(part)
                }

                return parts
            }

            if configuration.job.isBabyPlayer {
                for i in parts.indices {
                    parts[i].scaleFactor *= 0.75
                }
            }

            return parts
        }

        func composeNonPlayerSprite() async throws -> [ComposedSprite.Part] {
            let configuration = configuration
            let resourceManager = resourceManager
            let scriptContext = scriptContext

            let parts = try await withThrowingTaskGroup(
                of: ComposedSprite.Part?.self,
                returning: [ComposedSprite.Part].self
            ) { taskGroup in
                var parts: [ComposedSprite.Part] = []

                // Body
                taskGroup.addTask {
                    let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

                    guard let bodySpritePath = pathGenerator.generateNonPlayerSpritePath(job: configuration.job) else {
                        return nil
                    }

                    let bodySprite = try await resourceManager.sprite(at: bodySpritePath)
                    let bodyPart = ComposedSprite.Part(sprite: bodySprite, semantic: .main)
                    return bodyPart
                }

                // Shadow
                taskGroup.addTask {
                    try await ComposedSprite.Part.generateShadowPart(
                        configuration: configuration,
                        resourceManager: resourceManager,
                        scriptContext: scriptContext
                    )
                }

                for try await part in taskGroup.compactMap(\.self) {
                    parts.append(part)
                }

                return parts
            }

            return parts
        }
    }
}

extension ComposedSprite.Part {
    static func generatePlayerBodyPart(
        configuration: ComposedSprite.Configuration,
        resourceManager: ResourceManager,
        scriptContext: ScriptContext
    ) async throws -> ComposedSprite.Part? {
        let job = configuration.job
        let gender = configuration.gender
        let clothesColor = configuration.clothesColor
        let outfit = configuration.outfit
        let madoType = configuration.madoType

        let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

        var bodySprite: SpriteResource?

        if outfit > 0 {
            var palettePath: ResourcePath?
            if clothesColor > -1 {
                palettePath = pathGenerator.generateAlternatePlayerBodyPalettePath(job: job, clothesColor: clothesColor, gender: gender, costumeID: outfit, madoType: madoType)
            }

            if let spritePath = pathGenerator.generateAlternatePlayerBodySpritePath(job: job, gender: gender, costumeID: outfit, madoType: madoType) {
                bodySprite = try await resourceManager.sprite(with: (spritePath, palettePath))
            }

        } else {
            var palettePath: ResourcePath?
            if clothesColor > -1 {
                palettePath = pathGenerator.generatePlayerBodyPalettePath(job: job, clothesColor: clothesColor, gender: gender, madoType: madoType)
            }

            if let spritePath = pathGenerator.generatePlayerBodySpritePath(job: job, gender: gender, madoType: madoType) {
                bodySprite = try await resourceManager.sprite(with: (spritePath, palettePath))
            }
        }

        guard let bodySprite else {
            return nil
        }

        let bodyPart = ComposedSprite.Part(sprite: bodySprite, semantic: .playerBody)
        return bodyPart
    }

    static func generatePlayerHeadPart(
        configuration: ComposedSprite.Configuration,
        resourceManager: ResourceManager,
        scriptContext: ScriptContext
    ) async throws -> ComposedSprite.Part? {
        let job = configuration.job
        let gender = configuration.gender
        let hairStyle = configuration.hairStyle
        let hairColor = configuration.hairColor

        let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

        guard let spritePath = pathGenerator.generatePlayerHeadSpritePath(job: job, hairStyle: hairStyle, gender: gender) else {
            return nil
        }

        var palettePath: ResourcePath?
        if hairColor > -1 {
            palettePath = pathGenerator.generatePlayerHeadPalettePath(job: job, hairStyle: hairStyle, hairColor: hairColor, gender: gender)
        }

        let headSprite = try await resourceManager.sprite(with: (spritePath, palettePath))
        let headPart = ComposedSprite.Part(sprite: headSprite, semantic: .playerHead)
        return headPart
    }

    static func generateWeaponPart(
        configuration: ComposedSprite.Configuration,
        resourceManager: ResourceManager,
        scriptContext: ScriptContext
    ) async throws -> ComposedSprite.Part? {
        let job = configuration.job
        let gender = configuration.gender
        let weapon = configuration.weapon
        let madoType = configuration.madoType

        guard weapon > 0 && !job.isMadogear else {
            return nil
        }

        let weaponNameTable = await resourceManager.weaponNameTable()
        let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

        guard let spritePath = pathGenerator.generateWeaponSpritePath(
            job: job,
            weapon: weapon,
            isSlash: false,
            gender: gender,
            madoType: madoType,
            weaponNameTable: weaponNameTable
        ) else {
            return nil
        }

        let weaponSprite = try await resourceManager.sprite(at: spritePath)

        let weaponPart = ComposedSprite.Part(sprite: weaponSprite, semantic: .weapon, orderBySemantic: 0)
        return weaponPart
    }

    static func generateWeaponSlashPart(
        configuration: ComposedSprite.Configuration,
        resourceManager: ResourceManager,
        scriptContext: ScriptContext
    ) async throws -> ComposedSprite.Part? {
        let job = configuration.job
        let gender = configuration.gender
        let weapon = configuration.weapon
        let madoType = configuration.madoType

        guard weapon > 0 else {
            return nil
        }

        let weaponNameTable = await resourceManager.weaponNameTable()
        let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

        guard let spritePath = pathGenerator.generateWeaponSpritePath(
            job: job,
            weapon: weapon,
            isSlash: true,
            gender: gender,
            madoType: madoType,
            weaponNameTable: weaponNameTable
        ) else {
            return nil
        }

        let weaponSlashSprite = try await resourceManager.sprite(at: spritePath)

        let weaponSlashPart = ComposedSprite.Part(sprite: weaponSlashSprite, semantic: .weapon, orderBySemantic: 1)
        return weaponSlashPart
    }

    static func generateShieldPart(
        configuration: ComposedSprite.Configuration,
        resourceManager: ResourceManager,
        scriptContext: ScriptContext
    ) async throws -> ComposedSprite.Part? {
        let job = configuration.job
        let gender = configuration.gender
        let shield = configuration.shield

        guard shield > 0 else {
            return nil
        }

        let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

        guard let spritePath = pathGenerator.generateShieldSpritePath(job: job, shield: shield, gender: gender) else {
            return nil
        }

        let shieldSprite = try await resourceManager.sprite(at: spritePath)

        let shieldPart = ComposedSprite.Part(sprite: shieldSprite, semantic: .shield)
        return shieldPart
    }

    static func generateHeadgearPart(
        configuration: ComposedSprite.Configuration,
        headgearIndex: Int,
        resourceManager: ResourceManager,
        scriptContext: ScriptContext
    ) async throws -> ComposedSprite.Part? {
        let gender = configuration.gender
        let headgear = configuration.headgears[headgearIndex]

        guard headgear > 0 else {
            return nil
        }

        let accessoryNameTable = await resourceManager.accessoryNameTable()
        let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

        guard let spritePath = pathGenerator.generateHeadgearSpritePath(
            headgear: headgear,
            gender: gender,
            accessoryNameTable: accessoryNameTable
        ) else {
            return nil
        }

        let headgearSprite = try await resourceManager.sprite(at: spritePath)

        // TODO: Handle headgear offset for Doram

        let headgearPart = ComposedSprite.Part(sprite: headgearSprite, semantic: .headgear, orderBySemantic: headgearIndex)
        return headgearPart
    }

    static func generateGarmentPart(
        configuration: ComposedSprite.Configuration,
        resourceManager: ResourceManager,
        scriptContext: ScriptContext
    ) async throws -> ComposedSprite.Part? {
        let job = configuration.job
        let gender = configuration.gender
        let garment = configuration.garment

        guard garment > 0 && !job.isMadogear else {
            return nil
        }

        let robeNameTable = await resourceManager.robeNameTable()
        let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

        guard let spritePath = pathGenerator.generateGarmentSpritePath(
            job: job,
            garment: garment,
            gender: gender,
            robeNameTable: robeNameTable
        ) else {
            return nil
        }

        let garmentSprite = try await resourceManager.sprite(at: spritePath)

        let garmentPart = ComposedSprite.Part(sprite: garmentSprite, semantic: .garment)
        return garmentPart
    }

    static func generateShadowPart(
        configuration: ComposedSprite.Configuration,
        resourceManager: ResourceManager,
        scriptContext: ScriptContext
    ) async throws -> ComposedSprite.Part {
        let shadowFactorTable = await resourceManager.shadowFactorTable()
        let pathGenerator = SpritePathGenerator(scriptContext: scriptContext)

        let spritePath = pathGenerator.generateShadowSpritePath()
        let shadowSprite = try await resourceManager.sprite(at: spritePath)

        var shadowPart = ComposedSprite.Part(sprite: shadowSprite, semantic: .shadow)
        if let shadowFactor = shadowFactorTable.shadowFactor(forJobID: configuration.job.rawValue) {
            shadowPart.scaleFactor = shadowFactor
        }
        return shadowPart
    }
}
