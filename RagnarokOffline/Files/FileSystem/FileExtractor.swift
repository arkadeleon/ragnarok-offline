//
//  FileExtractor.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/5/11.
//

import Foundation
import RagnarokCore
import RagnarokGRF

actor FileExtractor {
    func extract(_ file: File) async throws {
        guard file.location == .localClient else {
            return
        }

        switch file.node {
        case .grfDirectory(let grfArchive, let directory):
            guard let grfURL = grfArchive.url else {
                return
            }
            let directoryURL = destinationURL(for: directory.path, relativeTo: grfURL)
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            try extractDirectory(directory, from: grfArchive)
        case .grfEntry(let grfArchive, let entry):
            try extractEntry(entry, from: grfArchive)
        default:
            return
        }
    }

    private func extractDirectory(_ directory: GRFDirectory, from grfArchive: GRFArchive) throws {
        guard let grfURL = grfArchive.url else {
            return
        }

        for subdirectory in directory.subdirectories {
            try Task.checkCancellation()

            let directoryURL = destinationURL(for: subdirectory.path, relativeTo: grfURL)
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            try extractDirectory(subdirectory, from: grfArchive)
        }

        for entry in directory.entries {
            try Task.checkCancellation()

            try extractEntry(entry, from: grfArchive)
        }
    }

    private func extractEntry(_ entry: GRFEntry, from grfArchive: GRFArchive) throws {
        guard let grfURL = grfArchive.url else {
            return
        }

        let contents = try grfArchive.contents(of: entry)

        let url = destinationURL(for: entry.path, relativeTo: grfURL)
        let directory = url.deletingLastPathComponent()

        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try contents.write(to: url)
    }

    private func destinationURL(for path: GRFPath, relativeTo grfURL: URL) -> URL {
        let relativePath = path.components.joined(separator: "/")
        return grfURL.deletingLastPathComponent().appending(path: relativePath)
    }
}
