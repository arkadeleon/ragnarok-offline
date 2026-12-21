//
//  FileThumbnailGenerator.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2023/4/23.
//

import DataCompression
import Foundation
import ImageIO
import RagnarokFileFormats

enum FileThumbnailError: Error {
    case unsupportedFileFormat
    case cannotCreateImageSource
    case cannotCreateThumbnail
    case cannotCreateImage
}

final class FileThumbnailGenerator: Sendable {
    @concurrent
    func generateThumbnail(for request: FileThumbnailRequest) async throws -> FileThumbnail {
        switch request.file.utType {
        case let utType where utType.conforms(to: .image):
            let data = try request.file.contents()

            guard let imageSource = CGImageSourceCreateWithData(data as CFData, nil) else {
                throw FileThumbnailError.cannotCreateImageSource
            }

            let options: [CFString : Any] = [
                kCGImageSourceCreateThumbnailFromImageIfAbsent: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCacheImmediately: true,
                kCGImageSourceThumbnailMaxPixelSize: 40 * request.scale
            ]
            guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(imageSource, 0, options as CFDictionary) else {
                throw FileThumbnailError.cannotCreateThumbnail
            }

            return FileThumbnail(cgImage: thumbnail)
        case .ebm:
            let data = try request.file.contents()

            let decompressedData = try Data(Zlib.inflate(Array(data)).data)

            guard let imageSource = CGImageSourceCreateWithData(decompressedData as CFData, nil) else {
                throw FileThumbnailError.cannotCreateImageSource
            }

            guard let thumbnail = CGImageSourceCreateImageAtIndex(imageSource, 0, nil) else {
                throw FileThumbnailError.cannotCreateImage
            }

            return FileThumbnail(cgImage: thumbnail)
        case .gat:
            let data = try request.file.contents()
            let gat = try GAT(data: data)

            guard let image = gat.image() else {
                throw FileThumbnailError.cannotCreateImage
            }

            return FileThumbnail(cgImage: image)
        case .pal:
            let data = try request.file.contents()
            let pal = try PAL(data: data)

            let size = CGSize(width: 32 * request.scale, height: 32 * request.scale)
            guard let image = pal.image(at: size) else {
                throw FileThumbnailError.cannotCreateImage
            }

            return FileThumbnail(cgImage: image)
        case .spr:
            let data = try request.file.contents()
            let spr = try SPR(data: data)

            guard let sprite = spr.indexedSprites.first ?? spr.rgbaSprites.first,
                  let image = spr.image(for: sprite) else {
                throw FileThumbnailError.cannotCreateImage
            }

            return FileThumbnail(cgImage: image)
        default:
            throw FileThumbnailError.unsupportedFileFormat
        }
    }
}
