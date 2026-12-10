//
//  ConfigurationRestartNotice.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/9.
//

import SwiftUI

struct ConfigurationRestartNotice: View {
    var body: some View {
        Label(String(localized: "view.notice.restart_required", bundle: .module), systemImage: "info.circle")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.bar)
            .overlay(alignment: .top) {
                Divider()
            }
    }
}
