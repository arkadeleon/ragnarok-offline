//
//  MetalTextureCache.swift
//  RagnarokRendering
//
//  Created by Leon Li on 2026/12/3.
//

import CoreGraphics
import Metal

/// Weak-value cache that deduplicates `MTLTexture` instances by normalized name and mipmap setting.
public final class MetalTextureCache {
    private struct CacheKey: Hashable {
        let name: String
        let mipmapped: Bool
    }

    private final class WeakTexture {
        weak var texture: (any MTLTexture)?

        init(_ texture: any MTLTexture) {
            self.texture = texture
        }
    }

    public let device: any MTLDevice

    private var entries: [CacheKey : WeakTexture] = [:]

    public init(device: any MTLDevice) {
        self.device = device
    }

    public func texture(
        forName name: String,
        image: CGImage?,
        mipmapped: Bool = false
    ) -> (any MTLTexture)? {
        let key = CacheKey(
            name: name.replacingOccurrences(of: "\\", with: "/").lowercased(),
            mipmapped: mipmapped
        )
        if let existing = entries[key]?.texture {
            return existing
        }

        guard let created = MetalTextureFactory.makeTexture(
            from: image,
            mipmapped: mipmapped,
            device: device,
            label: name
        ) else {
            return nil
        }

        entries[key] = WeakTexture(created)
        return created
    }

    public func prune() {
        entries = entries.filter { $0.value.texture != nil }
    }

    public func removeAll() {
        entries.removeAll()
    }
}
