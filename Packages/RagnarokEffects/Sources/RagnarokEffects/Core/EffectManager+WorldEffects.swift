//
//  EffectManager+WorldEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokRenderAssets
import RagnarokScript
import simd

extension EffectManager {
    /// Spawns particle and EZ2STR world effects directly (applying V1/V2 map effect scripts) and registers
    /// `RagEffect` world effects as periodic distance-culled `WorldEffectMaker` instances.
    public func spawnWorldEffects(
        _ worldEffects: [WorldEffect],
        mapEffectScript: MapEffectScript?,
        mapWidth: Int,
        mapHeight: Int
    ) {
        worldEffectMakers.removeAll()

        var indexedEffects: [EffectID : [any EffectInstance]] = [:]

        for worldEffect in worldEffects {
            let effectID = EffectID(rawValue: worldEffect.effectID)

            if spawnsDirectWorldEffect(effectID) {
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: worldEffect.position,
                    parameters: [
                        worldEffect.parameters.x,
                        worldEffect.parameters.y,
                        worldEffect.parameters.z,
                        worldEffect.parameters.w,
                    ]
                )
                if let instanceID = spawn(request),
                   let effect = activeEffects.last(where: { $0.id == instanceID }) {
                    indexedEffects[effectID, default: []].append(effect)
                }
            } else if usesWorldEffectMaker(effectID) {
                worldEffectMakers.append(WorldEffectMaker(worldEffect: worldEffect))
            }
        }

        if let mapEffectScript, !mapEffectScript.isEmpty {
            applyMapEffectScript(
                mapEffectScript,
                to: indexedEffects,
                mapWidth: mapWidth,
                mapHeight: mapHeight
            )
        }
    }

    func processWorldEffectMakers(world: any EffectWorldContext) {
        for index in worldEffectMakers.indices {
            if let request = worldEffectMakers[index].tick(world: world) {
                spawn(request)
            }
        }
    }

    private func spawnsDirectWorldEffect(_ effectID: EffectID) -> Bool {
        particleEffectBuilders[effectID] != nil
            || ParticleEffectRegistry.supports(effectID)
            || ez2strEffectTable?.entry(for: effectID) != nil
            || EZ2STRScreenEffectDefinition.definition(for: effectID) != nil
    }

    private func usesWorldEffectMaker(_ effectID: EffectID) -> Bool {
        ragEffectBuilders[effectID] != nil || RagEffect.supports(effectID)
    }

    private func applyMapEffectScript(
        _ script: MapEffectScript,
        to indexedEffects: [EffectID : [any EffectInstance]],
        mapWidth: Int,
        mapHeight: Int
    ) {
        if let emitters = indexedEffects[.ef_emitter] {
            for info in script.emitters {
                guard emitters.indices.contains(info.index),
                      let emitter = emitters[info.index] as? EmitterEffect else {
                    continue
                }
                applyEmitterInfo(info, to: emitter, mapWidth: mapWidth, mapHeight: mapHeight)
            }
        }

        if let animatedEmitters = indexedEffects[.ef_animated_emitter] {
            for info in script.animatedEmitters {
                guard animatedEmitters.indices.contains(info.index),
                      let emitter = animatedEmitters[info.index] as? EmitterEffect else {
                    continue
                }
                applyEmitterInfo(info, to: emitter, mapWidth: mapWidth, mapHeight: mapHeight)
            }
        }

        if let magicFloors = indexedEffects[.ef_magic_floor] {
            for info in script.magicFloors {
                guard magicFloors.indices.contains(info.index),
                      let effect = magicFloors[info.index] as? MagicFloorEffect else {
                    continue
                }
                if let areaSize = info.areaSize {
                    effect.areaSize = areaSize
                }
                if let scaleParameter = info.scaleParameter {
                    effect.scaleParameter = scaleParameter
                }
                if let baseAngle = info.baseAngle {
                    effect.baseAngle = baseAngle
                }
                if let rotationParameter = info.rotationParameter {
                    effect.rotationParameter = rotationParameter
                }
                if let baseAlpha = info.baseAlpha {
                    effect.baseAlpha = baseAlpha
                }
                if let fadeAlpha = info.fadeAlpha {
                    effect.fadeAlpha = fadeAlpha
                }
                for (slotIndex, height) in info.heights where effect.heights.indices.contains(slotIndex) {
                    effect.heights[slotIndex] = height
                }
                if info.resetsParticles {
                    effect.resetParticles()
                }
            }
        }

        if let evilsPaws = indexedEffects[.ef_evils_paw] {
            for info in script.evilsPaws {
                guard evilsPaws.indices.contains(info.index),
                      let effect = evilsPaws[info.index] as? EvilsPawEffect else {
                    continue
                }
                if let offset = info.offset {
                    effect.offset = offset
                }
                if let size = info.size {
                    effect.size = size
                }
                if let frameDelay = info.frameDelay {
                    effect.frameDelay = frameDelay
                }
                if info.resetsParticles {
                    effect.resetParticles()
                }
            }
        }

        if let ez2strs = indexedEffects[.ef_new_rangedattack] {
            for info in script.ez2strs {
                guard ez2strs.indices.contains(info.index),
                      let effect = ez2strs[info.index] as? EZ2STRScreenEffect else {
                    continue
                }
                if let strPath = info.strPath, !strPath.isEmpty {
                    effect.setResourcePath(strPath)
                }
                if let renderFlags = info.renderFlags {
                    effect.setRenderFlags(renderFlags)
                }
                if let scale = info.scale {
                    effect.setScale(scale)
                }
                if let alpha = info.alpha {
                    effect.setAlpha(alpha)
                }
            }
        }

        if let windEffects = indexedEffects[.ef_wind_effect] {
            for info in script.windEffects {
                guard windEffects.indices.contains(info.index),
                      let effect = windEffects[info.index] as? WindEffect else {
                    continue
                }
                if let rawPosition = info.position {
                    effect.position = convertScriptPosition(rawPosition, mapWidth: mapWidth, mapHeight: mapHeight)
                }
                if let ringCount = info.ringCount {
                    effect.ringCount = ringCount
                }
                if let color = info.color {
                    effect.red = color.x
                    effect.green = color.y
                    effect.blue = color.z
                    effect.maxAlpha = color.w
                }
                if let particleScale = info.particleScale {
                    effect.particleScale = particleScale
                }
                if let width = info.width {
                    effect.width = width
                }
                if let height = info.height {
                    effect.height = height
                }
                if let angleSpeed = info.angleSpeed {
                    effect.angleSpeed = angleSpeed
                }
                if let arcLength = info.arcLength {
                    effect.arcLength = arcLength
                }
                if let rotation = info.rotation {
                    effect.rotation = rotation
                }
                if let sourceBlend = info.sourceBlend {
                    effect.sourceBlend = sourceBlend
                }
                if let destinationBlend = info.destinationBlend {
                    effect.destinationBlend = destinationBlend
                }
                if let texturePath = info.texturePath, !texturePath.isEmpty {
                    effect.texturePath = texturePath
                }
                if info.resetsParticles {
                    effect.resetParticles()
                }
            }
        }

        for info in script.otherEffects {
            let effectID = EffectID(rawValue: info.effectID)
            guard let instances = indexedEffects[effectID],
                  instances.indices.contains(info.index),
                  let effect = instances[info.index] as? ParticleEffect else {
                continue
            }
            if let areaSize = info.areaSize {
                effect.areaSize = areaSize
            }
            if let scaleParameter = info.scaleParameter {
                effect.scaleParameter = scaleParameter
            }
            if let baseAngle = info.baseAngle {
                effect.baseAngle = baseAngle
            }
            if let rotationParameter = info.rotationParameter {
                effect.rotationParameter = rotationParameter
            }
            if let baseAlpha = info.baseAlpha {
                effect.baseAlpha = baseAlpha
            }
            if let fadeAlpha = info.fadeAlpha {
                effect.fadeAlpha = fadeAlpha
            }
            for (slotIndex, height) in info.heights where effect.heights.indices.contains(slotIndex) {
                effect.heights[slotIndex] = height
            }
            if info.resetsParticles {
                effect.resetParticles()
            }
        }
    }

    private func applyEmitterInfo(
        _ info: MapEffectScript.EmitterInfo,
        to emitter: EmitterEffect,
        mapWidth: Int,
        mapHeight: Int
    ) {
        if let velocityMin = info.velocityMin {
            emitter.velocityMin = velocityMin
        }
        if let velocityMax = info.velocityMax {
            emitter.velocityMax = velocityMax
        }
        if let acceleration = info.acceleration {
            emitter.acceleration = acceleration
        }
        if let rawPosition = info.position {
            emitter.position = convertScriptPosition(rawPosition, mapWidth: mapWidth, mapHeight: mapHeight)
        }
        if let spread = info.spread {
            emitter.spread = spread
        }
        if let color = info.color {
            emitter.red = color.x
            emitter.green = color.y
            emitter.blue = color.z
            emitter.alpha = color.w
        }
        if let rateMin = info.rateMin {
            emitter.rateMin = rateMin
        }
        if let rateMax = info.rateMax {
            emitter.rateMax = rateMax
        }
        if let scaleMin = info.scaleMin {
            emitter.scaleMin = scaleMin
        }
        if let scaleMax = info.scaleMax {
            emitter.scaleMax = scaleMax
        }
        if let lifeMin = info.lifeMin {
            emitter.lifeMin = lifeMin
        }
        if let lifeMax = info.lifeMax {
            emitter.lifeMax = lifeMax
        }
        if let texturePath = info.texturePath, !texturePath.isEmpty {
            emitter.texturePath = texturePath
        }
        if let particleSpeed = info.particleSpeed {
            emitter.particleSpeed = particleSpeed
        }
        if let sourceBlend = info.sourceBlend {
            emitter.sourceBlend = sourceBlend
        }
        if let destinationBlend = info.destinationBlend {
            emitter.destinationBlend = destinationBlend
        }
        if let count = info.count {
            emitter.setCount(count)
        }
        if let depthTest = info.depthTest {
            emitter.depthTest = depthTest
        }
        if let usesWorldOrientation = info.usesWorldOrientation {
            emitter.usesWorldOrientation = usesWorldOrientation
        }
        if let rotation = info.rotation {
            emitter.rotation = rotation
        }
        if let fixedAlpha = info.fixedAlpha {
            emitter.fixedAlpha = fixedAlpha
        }
        if let width = info.width {
            emitter.width = width
        }
        if let height = info.height {
            emitter.height = height
        }
        if info.resetsParticles {
            emitter.resetParticles()
        }
    }

    private func convertScriptPosition(
        _ rawPosition: SIMD3<Float>,
        mapWidth: Int,
        mapHeight: Int
    ) -> SIMD3<Float> {
        if mapWidth > 0 && mapHeight > 0 {
            let worldPosition = SIMD3<Float>(
                rawPosition.x * EffectSpace.effectToWorldScale + Float(mapWidth),
                -rawPosition.y * EffectSpace.effectToWorldScale,
                -(rawPosition.z * EffectSpace.effectToWorldScale + Float(mapHeight))
            )
            return EffectSpace.toEffectPosition(worldPosition)
        }
        return rawPosition
    }
}
