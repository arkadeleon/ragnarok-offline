//
//  FileJSONViewer.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/2/28.
//

import JSONViewer
import SwiftUI

struct FileJSONViewer: View {
    var file: File

    var body: some View {
        AsyncContentView {
            try await loadJSON(from: file)
        } content: { json in
            JSONViewer(data: json)
        }
    }

    @concurrent
    private func loadJSON(from file: File) async throws -> Data {
        try file.json()
    }
}

#Preview {
    AsyncContentView {
        try await File.previewRSW()
    } content: { file in
        FileJSONViewer(file: file)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
