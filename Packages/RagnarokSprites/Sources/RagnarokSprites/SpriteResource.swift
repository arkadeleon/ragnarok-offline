//
//  SpriteResource.swift
//  RagnarokSprites
//
//  Created by Leon Li on 2025/2/14.
//

import CoreGraphics
import Foundation
import os
import RagnarokFileFormats
import RagnarokResources

final public class SpriteResource: Sendable {
    public let act: ACT
    public let spr: SPR
    public let pal: PAL?

    private let indexedSpriteImages: OSAllocatedUnfairLock<[CGImage?]>
    private let rgbaSpriteImages: OSAllocatedUnfairLock<[CGImage?]>

    public init(act: ACT, spr: SPR, pal: PAL? = nil) {
        self.act = act
        self.spr = spr
        self.pal = pal

        indexedSpriteImages = OSAllocatedUnfairLock(
            initialState: Array(repeating: nil, count: spr.indexedSprites.count)
        )
        rgbaSpriteImages = OSAllocatedUnfairLock(
            initialState: Array(repeating: nil, count: spr.rgbaSprites.count)
        )
    }

    public func image(for layer: ACT.Layer) -> CGImage? {
        guard let spriteType = SPR.SpriteType(rawValue: Int(layer.spriteType)) else {
            return nil
        }

        let spriteIndex = Int(layer.spriteIndex)
        let image = image(for: spriteType, spriteIndex: spriteIndex)
        return image
    }

    private func image(for spriteType: SPR.SpriteType, spriteIndex: Int) -> CGImage? {
        switch spriteType {
        case .indexed:
            guard spr.indexedSprites.indices.contains(spriteIndex) else {
                return nil
            }

            if let image = indexedSpriteImages.withLock({ $0[spriteIndex] }) {
                return image
            }

            let image = spr.image(for: .indexed, spriteIndex: spriteIndex, palette: pal)

            return indexedSpriteImages.withLock { storage in
                if let cachedImage = storage[spriteIndex] {
                    return cachedImage
                }

                storage[spriteIndex] = image
                return image
            }
        case .rgba:
            guard spr.rgbaSprites.indices.contains(spriteIndex) else {
                return nil
            }

            if let image = rgbaSpriteImages.withLock({ $0[spriteIndex] }) {
                return image
            }

            let image = spr.image(for: .rgba, spriteIndex: spriteIndex, palette: pal)

            return rgbaSpriteImages.withLock { storage in
                if let cachedImage = storage[spriteIndex] {
                    return cachedImage
                }

                storage[spriteIndex] = image
                return image
            }
        }
    }
}

extension ResourceManager {
    public typealias SpriteAndPalettePath = (spritePath: ResourcePath, palettePath: ResourcePath?)

    public func sprite(at path: ResourcePath) async throws -> SpriteResource {
        let actPath = path.appendingPathExtension("act")
        async let actData = contentsOfResource(at: actPath)

        let sprPath = path.appendingPathExtension("spr")
        async let sprData = contentsOfResource(at: sprPath)

        let act = try await ACT(data: actData)
        let spr = try await SPR(data: sprData)

        let sprite = SpriteResource(act: act, spr: spr)
        return sprite
    }

    public func sprite(with path: SpriteAndPalettePath) async throws -> SpriteResource {
        let actPath = path.spritePath.appendingPathExtension("act")
        async let actData = contentsOfResource(at: actPath)

        let sprPath = path.spritePath.appendingPathExtension("spr")
        async let sprData = contentsOfResource(at: sprPath)

        let act = try await ACT(data: actData)
        let spr = try await SPR(data: sprData)

        var pal: PAL?
        if let palettePath = path.palettePath {
            do {
                let palPath = palettePath.appendingPathExtension("pal")
                let palData = try await contentsOfResource(at: palPath)
                pal = try PAL(data: palData)
            } catch {
                logger.warning("Palette error: \(error)")
            }
        }

        let sprite = SpriteResource(act: act, spr: spr, pal: pal)
        return sprite
    }

    public func itemSprite(forItemID itemID: Int) async throws -> SpriteResource {
        let itemCommonInfoTable = await itemCommonInfoTable()
        guard let itemResourceName = itemCommonInfoTable.identifiedItemResourceName(forItemID: itemID) else {
            throw ResourceError.scriptContextIncomplete("identifiedItemResourceName")
        }
        let path = ResourcePath.generateItemSpritePath(itemResourceName: itemResourceName)
        let sprite = try await sprite(at: path)
        return sprite
    }
}
