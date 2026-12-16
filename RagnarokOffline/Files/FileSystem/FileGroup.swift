//
//  FileGroup.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2025/10/29.
//

struct FileGroup: Hashable, Sendable {
    enum GroupType {
        case references
    }

    var file: File
    var type: FileGroup.GroupType

    var name: String {
        switch type {
        case .references:
            "\(file.name) - References"
        }
    }

    func files() -> [File] {
        switch type {
        case .references:
            file.referenceFiles()
        }
    }
}
