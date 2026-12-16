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
        guard case .client = file.location,
              case .grfArchiveNode(let grfArchive, let node) = file.node,
              let grfURL = grfArchive.url else {
            return
        }

        if node.isDirectory {
            let directoryURL = destinationURL(for: node, relativeTo: grfURL)
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            try extractDirectoryNode(node, from: grfArchive)
        } else {
            try extractEntryNode(node, from: grfArchive)
        }
    }

    private func extractDirectoryNode(_ node: GRFNode, from grfArchive: GRFArchive) throws {
        guard let grfURL = grfArchive.url else {
            return
        }

        let children = grfArchive.childrenOfDirectoryNode(at: node.path)

        for child in children {
            try Task.checkCancellation()

            if child.isDirectory {
                let directoryURL = destinationURL(for: child, relativeTo: grfURL)
                try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
                try extractDirectoryNode(child, from: grfArchive)
            } else {
                try extractEntryNode(child, from: grfArchive)
            }
        }
    }

    private func extractEntryNode(_ node: GRFNode, from grfArchive: GRFArchive) throws {
        guard let grfURL = grfArchive.url else {
            return
        }

        let contents = try grfArchive.contentsOfEntryNode(at: node.path)

        let url = destinationURL(for: node, relativeTo: grfURL)
        let directory = url.deletingLastPathComponent()

        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try contents.write(to: url)
    }

    private func destinationURL(for node: GRFNode, relativeTo grfURL: URL) -> URL {
        let path = node.path.components.joined(separator: "/")
        return grfURL.deletingLastPathComponent().appending(path: path)
    }
}
