//
//  File.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/5/24.
//

import Foundation
import Observation
import RagnarokCore
import RagnarokGRF
import RagnarokResources
import UniformTypeIdentifiers

enum FileError: Error {
    case fileIsDirectory
    case imageGenerationFailed
    case stringConversionFailed
    case jsonConversionFailed
}

enum FileNode {
    case directory(URL)
    case regularFile(URL)
    case grfArchive(URL)
    case grfDirectory(GRFArchive, GRFDirectory)
    case grfEntry(GRFArchive, GRFEntry)
}

enum FileLocation {
    case localClient
    case remoteClientCache
    case server
    case external
}

enum FileLocator {
    case url(URL)
    case grfEntry(GRFArchive, GRFEntry)
}

@Observable
final class File: Sendable {
    let node: FileNode
    let location: FileLocation

    let url: URL
    let name: String
    let `extension`: String

    var isDirectory: Bool {
        switch node {
        case .directory, .grfDirectory:
            true
        case .regularFile, .grfArchive, .grfEntry:
            false
        }
    }

    var isTextFile: Bool {
        utType.conforms(to: .text)
    }

    var isImageFile: Bool {
        utType.conforms(to: .image)
    }

    var isAudioFile: Bool {
        utType.conforms(to: .audio)
    }

    var hasFiles: Bool {
        switch node {
        case .directory, .grfArchive, .grfDirectory:
            true
        case .regularFile, .grfEntry:
            false
        }
    }

    var utType: UTType {
        switch node {
        case .directory:
            .folder
        case .regularFile, .grfArchive:
            UTType(filenameExtension: self.extension) ?? .data
        case .grfDirectory:
            .directory
        case .grfEntry(_, let entry):
            UTType(filenameExtension: entry.path.extension) ?? .data
        }
    }

    init(node: FileNode, location: FileLocation) {
        self.node = node
        self.location = location

        self.url = switch node {
        case .directory(let url):
            url
        case .regularFile(let url):
            url
        case .grfArchive(let url):
            url
        case .grfDirectory(let grfArchive, let directory):
            (grfArchive.url ?? URL(filePath: "")).appending(queryItems: [
                URLQueryItem(name: "path", value: directory.path.string)
            ])
        case .grfEntry(let grfArchive, let entry):
            (grfArchive.url ?? URL(filePath: "")).appending(queryItems: [
                URLQueryItem(name: "path", value: entry.path.string)
            ])
        }

        self.name = switch node {
        case .directory(let url):
            url.lastPathComponent
        case .regularFile(let url):
            url.lastPathComponent
        case .grfArchive(let url):
            url.lastPathComponent
        case .grfDirectory(_, let directory):
            directory.path.lastComponent
        case .grfEntry(_, let entry):
            entry.path.lastComponent
        }

        self.extension = switch node {
        case .directory(let url):
            url.pathExtension
        case .regularFile(let url):
            url.pathExtension
        case .grfArchive(let url):
            url.pathExtension
        case .grfDirectory(_, let directory):
            directory.path.extension
        case .grfEntry(_, let entry):
            entry.path.extension
        }
    }

    convenience init(_ locator: FileLocator) {
        let node: FileNode = switch locator {
        case .url(let url):
            .regularFile(url)
        case .grfEntry(let grfArchive, let entry):
            .grfEntry(grfArchive, entry)
        }

        self.init(node: node, location: .localClient)
    }

    func size() -> Int {
        switch node {
        case .directory, .grfDirectory:
            return 0
        case .regularFile(let url):
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
            return size
        case .grfArchive(let url):
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
            return size
        case .grfEntry(_, let entry):
            return Int(entry.originalSize)
        }
    }

    func contents() throws -> Data {
        switch node {
        case .directory, .grfArchive, .grfDirectory:
            throw FileError.fileIsDirectory
        case .regularFile(let url):
            try Data(contentsOf: url)
        case .grfEntry(let grfArchive, let entry):
            try grfArchive.contents(of: entry)
        }
    }

    func files() -> [File] {
        switch node {
        case .directory(let url):
            let urls = (try? FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil, options: [])) ?? []
            let files = urls.map({ $0.resolvingSymlinksInPath() }).map { url -> File in
                switch url.pathExtension.lowercased() {
                case "grf":
                    return File(node: .grfArchive(url), location: location)
                default:
                    let values = try? url.resourceValues(forKeys: [.isDirectoryKey])
                    if values?.isDirectory == true {
                        return File(node: .directory(url), location: location)
                    } else {
                        return File(node: .regularFile(url), location: location)
                    }
                }
            }
            return files.sorted()
        case .regularFile, .grfEntry:
            return []
        case .grfArchive(let url):
            guard let grfArchive = try? GRFArchive(url: url) else {
                return []
            }
            let root = GRFDirectory(entries: grfArchive.entries)
            guard let dataDirectory = root.subdirectory(named: "data") else {
                return []
            }
            let file = File(node: .grfDirectory(grfArchive, dataDirectory), location: location)
            return file.files()
        case .grfDirectory(let grfArchive, let directory):
            var files: [File] = []
            files.reserveCapacity(directory.subdirectories.count + directory.entries.count)
            for subdirectory in directory.subdirectories {
                files.append(File(node: .grfDirectory(grfArchive, subdirectory), location: location))
            }
            for entry in directory.entries {
                files.append(File(node: .grfEntry(grfArchive, entry), location: location))
            }
            return files.sorted()
        }
    }

    func fileCount() -> Int {
        switch node {
        case .directory(let url):
            let urls = (try? FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil, options: [])) ?? []
            return urls.count
        case .regularFile, .grfArchive, .grfEntry:
            return 0
        case .grfDirectory(_, let directory):
            return directory.subdirectories.count + directory.entries.count
        }
    }
}

extension File {
    var canPreview: Bool {
        switch utType {
        case let utType where utType.conforms(to: .text):
            true
        case .lua, .lub:
            true
        case let utType where utType.conforms(to: .image):
            true
        case .ebm, .pal:
            true
        case let utType where utType.conforms(to: .audio):
            true
        case .act, .gat, .gnd, .rsm, .rsm2, .rsw, .spr, .str:
            true
        default:
            false
        }
    }
}

extension File: Equatable {
    static func == (lhs: File, rhs: File) -> Bool {
        lhs.url == rhs.url
    }
}

extension File: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(url)
    }
}

extension File: Identifiable {
    var id: URL {
        url
    }
}
