//
//  FileSystem.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/5/24.
//

import SwiftUI

final class FileSystem: Sendable {
    private let fileExtractor = FileExtractor()

    func canExtractFile(_ file: File) -> Bool {
        guard file.location == .localClient else {
            return false
        }

        switch file.node {
        case .grfDirectory, .grfEntry:
            return true
        default:
            return false
        }
    }

    func extractFile(_ file: File) async throws {
        try await fileExtractor.extract(file)
    }

    func canDeleteFile(_ file: File) -> Bool {
        guard file.location == .localClient || file.location == .remoteClientCache else {
            return false
        }

        switch file.node {
        case .directory, .regularFile, .grfArchive:
            return true
        default:
            return false
        }
    }

    func deleteFile(_ file: File) throws {
        guard file.location == .localClient || file.location == .remoteClientCache else {
            return
        }

        switch file.node {
        case .directory, .regularFile, .grfArchive:
            try FileManager.default.removeItem(at: file.url)
        default:
            break
        }
    }

    func importFile(from sourceURL: URL, to directoryURL: URL) throws {
        let accessed = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        let destinationURL = directoryURL.appending(component: sourceURL.lastPathComponent)
        if FileManager.default.fileExists(atPath: destinationURL.path(percentEncoded: false)) {
            try FileManager.default.removeItem(at: destinationURL)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
    }
}

extension EnvironmentValues {
    @Entry var fileSystem = FileSystem()
}
