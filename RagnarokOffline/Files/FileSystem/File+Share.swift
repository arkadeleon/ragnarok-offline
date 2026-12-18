//
//  File+Share.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2025/2/28.
//

import CoreTransferable

extension File: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        ProxyRepresentation { file in
            let url = file.shareURL() ?? file.url
            return url
        }
    }

    var canShare: Bool {
        switch node {
        case .regularFile, .grfArchive, .grfEntry:
            true
        case .directory, .grfDirectory:
            false
        }
    }

    func shareURL() -> URL? {
        switch node {
        case .directory, .grfDirectory:
            return nil
        case .regularFile, .grfArchive:
            return url
        case .grfEntry:
            guard let data = try? contents() else {
                return nil
            }
            do {
                let temporaryURL = URL.temporaryDirectory.appending(path: name)
                try data.write(to: temporaryURL)
                return temporaryURL
            } catch {
                logger.warning("\(error)")
                return nil
            }
        }
    }
}
