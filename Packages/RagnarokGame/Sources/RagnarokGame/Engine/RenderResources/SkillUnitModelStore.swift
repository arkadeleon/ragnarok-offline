//
//  SkillUnitModelStore.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/1.
//

import CoreGraphics
import Foundation
import Metal
import RagnarokCore
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import RagnarokWorld
import simd

@MainActor
final class SkillUnitModelStore {
    private enum PrototypeState {
        case loading(Task<Void, Never>)
        case loaded(RSMModelRenderAsset)
        case failed
    }

    private struct InstanceSignature: Equatable {
        let objectID: GameObjectID
        let worldPosition: SIMD3<Float>
    }

    private static let worldTransform = matrix_rotate(matrix_identity_float4x4, radians(-180), [1, 0, 0])
    private static let defaultScale = SIMD3<Float>(repeating: 0.2)

    private let device: any MTLDevice
    private let resourceManager: ResourceManager
    private let light: WorldLight
    private let textureCache: MetalTextureCache

    private var prototypes: [String : PrototypeState] = [:]
    private var cachedSignatures: [String : [InstanceSignature]] = [:]
    private var cachedResources: [String : RSMModelRenderResource] = [:]
    private var activeModelNames: [String] = []

    init(
        device: any MTLDevice,
        resourceManager: ResourceManager,
        light: WorldLight,
        textureCache: MetalTextureCache? = nil
    ) {
        self.device = device
        self.resourceManager = resourceManager
        self.light = light
        self.textureCache = textureCache ?? MetalTextureCache(device: device)
    }

    func sync(skillUnits: [GameObjectID : MapSceneSkillUnit]) -> [RSMModelRenderResource] {
        guard !skillUnits.isEmpty else {
            if !cachedResources.isEmpty {
                cachedSignatures.removeAll()
                cachedResources.removeAll()
                activeModelNames.removeAll()
            }
            return []
        }

        var signaturesByModelName: [String : [InstanceSignature]] = [:]
        for unit in skillUnits.values {
            guard unit.isVisible, let modelName = unit.modelName else {
                continue
            }
            signaturesByModelName[modelName, default: []].append(
                InstanceSignature(objectID: unit.objectID, worldPosition: unit.worldPosition)
            )
        }

        let sortedModelNames = signaturesByModelName.keys.sorted()

        // Remove cached render resources for models no longer present in the scene.
        for modelName in activeModelNames where signaturesByModelName[modelName] == nil {
            cachedSignatures.removeValue(forKey: modelName)
            cachedResources.removeValue(forKey: modelName)
        }
        activeModelNames = sortedModelNames

        var resources: [RSMModelRenderResource] = []
        resources.reserveCapacity(sortedModelNames.count)

        for modelName in sortedModelNames {
            var signatures = signaturesByModelName[modelName] ?? []
            signatures.sort { $0.objectID < $1.objectID }

            switch prototypes[modelName] {
            case .loaded(let prototype):
                if cachedSignatures[modelName] == signatures, let cached = cachedResources[modelName] {
                    resources.append(cached)
                } else {
                    let instances = signatures.map { signature in
                        RSMModelInstance(
                            position: [
                                signature.worldPosition.x,
                                -signature.worldPosition.y,
                                -signature.worldPosition.z,
                            ],
                            rotation: .zero,
                            scale: Self.defaultScale,
                            worldTransform: Self.worldTransform
                        )
                    }
                    let resource = RSMModelRenderResource(
                        device: device,
                        prototype: prototype,
                        instances: instances,
                        light: light,
                        textureCache: textureCache
                    )
                    cachedSignatures[modelName] = signatures
                    cachedResources[modelName] = resource
                    resources.append(resource)
                }
            case .loading, .failed:
                continue
            case nil:
                startLoadingPrototype(named: modelName)
            }
        }

        return resources
    }

    func tick() {
        for resource in cachedResources.values {
            resource.tick()
        }
    }

    func removeAll() {
        for state in prototypes.values {
            if case .loading(let task) = state {
                task.cancel()
            }
        }
        prototypes.removeAll()
        cachedSignatures.removeAll()
        cachedResources.removeAll()
        activeModelNames.removeAll()
    }

    private func startLoadingPrototype(named modelName: String) {
        let resourceManager = self.resourceManager
        let task = Task { [weak self] in
            do {
                let modelResource = try await resourceManager.model(forName: modelName)
                guard !Task.isCancelled else {
                    return
                }
                let textureImages = await resourceManager.textureImages(
                    forNames: modelResource.textureNames,
                    removesMagentaPixels: true
                )
                guard !Task.isCancelled else {
                    return
                }
                let asset = RSMModelRenderAsset(
                    name: modelName,
                    rsm: modelResource.rsm,
                    instance: .identity,
                    textureImages: textureImages
                )
                self?.prototypes[modelName] = .loaded(asset)
                self?.cachedSignatures.removeValue(forKey: modelName)
                self?.cachedResources.removeValue(forKey: modelName)
            } catch {
                guard !Task.isCancelled else {
                    return
                }
                logger.warning("Failed to load skill unit model '\(modelName)': \(error)")
                self?.prototypes[modelName] = .failed
            }
        }
        prototypes[modelName] = .loading(task)
    }
}
