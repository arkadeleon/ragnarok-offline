//
//  FileGridCell.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/2/27.
//

import SwiftUI

struct FileGridCell: View {
    var file: File

    var body: some View {
        ImageGridCell(title: file.name) {
            Text(subtitle)
        } image: {
            FileThumbnailView(file: file)
        }
    }

    private var subtitle: AttributedString {
        if file.isDirectory {
            let fileCount = file.fileCount()
            return AttributedString(localized: "^[\(fileCount) item](inflect: true)")
        } else {
            let fileSize = file.size()
            return AttributedString(fileSize.formatted(.byteCount(style: .file)))
        }
    }
}

#Preview {
    AsyncContentView {
        try await [
            File.previewFolder(),
            File.previewGRF(),
            File.previewGAT(),
            File.previewWideGAT(),
            File.previewTallGAT(),
            File.previewGND(),
            File.previewRSW(),
            File.previewSPR(),
        ]
    } content: { files in
        ScrollView(.horizontal) {
            HStack {
                ForEach(files) { file in
                    FileGridCell(file: file)
                }
            }
            .frame(maxHeight: .infinity)
        }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
