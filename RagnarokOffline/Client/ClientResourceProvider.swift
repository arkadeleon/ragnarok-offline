//
//  ClientResourceProvider.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/6/24.
//

import Foundation
import RagnarokGRF
import RagnarokResources

let localClientURL = URL.documentsDirectory
let remoteClientCacheURL = URL.cachesDirectory.appending(path: "com.github.arkadeleon.ragnarok-offline.remote-client")

enum ClientResourceStatus: Equatable, Sendable {
    case local
    case remote
    case missing

    var isAvailable: Bool {
        self != .missing
    }
}

actor ClientResourceProvider: ResourceProvider {
    let localProvider: LocalClientResourceProvider
    private(set) var remoteProvider: RemoteClientResourceProvider

    nonisolated var hasLocalResources: Bool {
        let grfURL = localClientURL.appending(path: "data.grf")
        return FileManager.default.fileExists(atPath: grfURL.path(percentEncoded: false))
    }

    init(remoteClientURL: URL?, isRemoteClientEnabled: Bool) {
        localProvider = LocalClientResourceProvider(url: localClientURL)
        remoteProvider = RemoteClientResourceProvider(
            url: remoteClientURL,
            cacheURL: remoteClientCacheURL,
            isEnabled: isRemoteClientEnabled
        )
    }

    func configure(remoteClientURL: URL?, isRemoteClientEnabled: Bool) {
        remoteProvider = RemoteClientResourceProvider(
            url: remoteClientURL,
            cacheURL: remoteClientCacheURL,
            isEnabled: isRemoteClientEnabled
        )
    }

    func contentsOfResource(at path: ResourcePath) async throws -> Data {
        do {
            return try await localProvider.contentsOfResource(at: path)
        } catch ResourceError.resourceNotFound {
            return try await remoteProvider.contentsOfResource(at: path)
        }
    }
}

actor LocalClientResourceProvider: ResourceProvider {
    nonisolated let url: URL

    private var grfArchives: [GRFArchive]?

    init(url: URL) {
        self.url = url
    }

    private func loadedGRFArchives() -> [GRFArchive] {
        if let grfArchives {
            return grfArchives
        }

        let grfURLs = [
            url.appending(path: "data.grf"),
        ]
        grfArchives = grfURLs.compactMap { url in
            try? GRFArchive(url: url)
        }

        return grfArchives ?? []
    }

    func contentsOfResource(at path: ResourcePath) async throws -> Data {
        let fileURL = url.absoluteURL.appending(path: path)
        if FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false)) {
            return try Data(contentsOf: fileURL)
        }

        let grfPath = GRFPath(components: path.components)
        for grfArchive in loadedGRFArchives() {
            if let entryNode = grfArchive.entryNode(at: grfPath) {
                return try grfArchive.contentsOfEntryNode(at: entryNode.path)
            }
        }

        throw ResourceError.resourceNotFound(path)
    }

    func locatorOfResource(at path: ResourcePath) async throws -> FileLocator {
        let fileURL = url.absoluteURL.appending(path: path)
        if FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false)) {
            return .url(fileURL)
        }

        let grfPath = GRFPath(components: path.components)
        for grfArchive in loadedGRFArchives() {
            if let entryNode = grfArchive.entryNode(at: grfPath) {
                return .grfArchiveNode(grfArchive, entryNode)
            }
        }

        throw ResourceError.resourceNotFound(path)
    }
}

actor RemoteClientResourceProvider: ResourceProvider {
    let url: URL?
    let cacheURL: URL?
    let isEnabled: Bool

    private let session: URLSession
    private let downloadSemaphore: AsyncSemaphore

    init(url: URL?, cacheURL: URL? = nil, isEnabled: Bool) {
        self.url = url
        self.cacheURL = cacheURL
        self.isEnabled = isEnabled

        let maxConcurrentDownloads = 12
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpMaximumConnectionsPerHost = maxConcurrentDownloads
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 120
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        self.session = URLSession(configuration: configuration)
        self.downloadSemaphore = AsyncSemaphore(value: maxConcurrentDownloads)
    }

    deinit {
        session.finishTasksAndInvalidate()
    }

    func contentsOfResource(at path: ResourcePath) async throws -> Data {
        guard let url, isEnabled else {
            throw ResourceError.resourceNotFound(path)
        }

        if let data = cachedContentsOfResource(at: path) {
            return data
        }

        return try await downloadSemaphore.withPermit {
            try Task.checkCancellation()

            if let data = cachedContentsOfResource(at: path) {
                return data
            }

            logger.info("Start downloading resource: \(path)")

            let remoteResourceURL = url.appending(path: path)
            let request = URLRequest(url: remoteResourceURL, cachePolicy: .reloadIgnoringLocalCacheData)
            let (data, response) = try await session.data(for: request)

            guard let response = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }

            if response.statusCode == 404 {
                throw ResourceError.resourceNotFound(path)
            }

            guard response.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }

            if let cacheURL {
                let cachedFileURL = cacheURL.appending(path: path)
                try? FileManager.default.createDirectory(at: cachedFileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                try? data.write(to: cachedFileURL)
            }

            return data
        }
    }

    private func cachedContentsOfResource(at path: ResourcePath) -> Data? {
        guard let cacheURL else {
            return nil
        }

        let cachedFileURL = cacheURL.absoluteURL.appending(path: path)
        guard FileManager.default.fileExists(atPath: cachedFileURL.path(percentEncoded: false)) else {
            return nil
        }

        return try? Data(contentsOf: cachedFileURL)
    }
}
