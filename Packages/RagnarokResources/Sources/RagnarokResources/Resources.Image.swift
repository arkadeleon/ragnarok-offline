//
//  ImageResource.swift
//  RagnarokResources
//
//  Created by Leon Li on 2026/2/11.
//

import CoreGraphics
import Foundation
import RagnarokCore

enum ImageResourceError: Error {
    case cannotCreateImage
}

extension Resources {
    final public class Image: Resource {
        public let cgImage: CGImage

        init(cgImage: CGImage) {
            self.cgImage = cgImage
        }
    }
}

extension ResourceManager {
    public func image(at path: ResourcePath, thumbnailPixelSize: CGSize? = nil) async throws -> Resources.Image {
        let thumbnailPixelSizeString = thumbnailPixelSize.map({ "\($0.width)x\($0.height)" }) ?? "original"
        let resourceIdentifier = "\(path)?thumbnailPixelSize=\(thumbnailPixelSizeString)"
        return try await imageResourceCache.resource(forIdentifier: resourceIdentifier) { [self] in
            let data = try await self.contentsOfResource(at: path)

            let fileExtension = path.components.last.map({ ($0 as NSString).pathExtension }) ?? ""
            guard var cgImage = CGImageCreateWithRagnarokImageData(data, fileExtension: fileExtension) else {
                throw ImageResourceError.cannotCreateImage
            }

            if let thumbnailPixelSize,
               CGFloat(cgImage.width) > thumbnailPixelSize.width || CGFloat(cgImage.height) > thumbnailPixelSize.height {
                cgImage = cgImage.resizing(thumbnailPixelSize) ?? cgImage
            }

            return Resources.Image(cgImage: cgImage)
        }
    }
}

extension ResourceManager {
    public func itemIconImage(forItemID itemID: Int) async throws -> Resources.Image {
        let itemCommonInfoTable = await itemCommonInfoTable()
        guard let itemResourceName = itemCommonInfoTable.identifiedItemResourceName(forItemID: itemID) else {
            throw ResourceError.scriptContextIncomplete("identifiedItemResourceName")
        }
        let path = ResourcePath.generateItemIconImagePath(itemResourceName: itemResourceName)
        let image = try await image(at: path)
        return image
    }

    public func itemPreviewImage(forItemID itemID: Int) async throws -> Resources.Image {
        let itemCommonInfoTable = await itemCommonInfoTable()
        guard let itemResourceName = itemCommonInfoTable.identifiedItemResourceName(forItemID: itemID) else {
            throw ResourceError.scriptContextIncomplete("identifiedItemResourceName")
        }
        let path = ResourcePath.generateItemPreviewImagePath(itemResourceName: itemResourceName)
        let image = try await image(at: path)
        return image
    }

    public func mapImage(forMapName mapName: String, thumbnailPixelSize: CGSize? = nil) async throws -> Resources.Image {
        let path = ResourcePath.generateMapImagePath(mapName: mapName)
        let image = try await image(at: path, thumbnailPixelSize: thumbnailPixelSize)
        return image
    }

    public func statusIconImage(forStatusID statusID: Int) async throws -> Resources.Image {
        let statusIconTable = await statusIconTable()
        guard let statusIconName = statusIconTable.statusIconName(forStatusID: statusID) else {
            throw ResourceError.scriptContextIncomplete("statusIconName")
        }
        let path = ResourcePath.generateStatusIconImagePath(statusIconName: statusIconName)
        let image = try await image(at: path)
        return image
    }

    public func illustrationImage(forName name: String) async throws -> Resources.Image {
        var normalizedName = name.lowercased()
        if !normalizedName.contains(".bmp") && !normalizedName.contains(".png") {
            normalizedName.append(".bmp")
        }

        let illustrationPath = ResourcePath.generateIllustrationImagePath(illustrationName: normalizedName)
        do {
            return try await image(at: illustrationPath)
        } catch {
            let cardPath = ResourcePath.generateCardImagePath(cardName: normalizedName)
            return try await image(at: cardPath)
        }
    }
}
