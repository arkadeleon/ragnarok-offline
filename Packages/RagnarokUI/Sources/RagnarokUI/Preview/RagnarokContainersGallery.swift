//
//  RagnarokContainersGallery.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/27.
//

import SwiftUI

struct RagnarokContainersGallery: View {
    @Environment(\.controlSize) private var controlSize

    @State private var isLocked = false
    @State private var isCollapsed = false
    @State private var lastAction = "Ready"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                titleBarSection
                RagnarokDivider()
                bottomBarSection
            }
            .padding(16)
        }
        .background(.ragnarokSurface)
    }

    private var titleBarSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("TitleBar")
                    .font(metrics.font.sectionHeader)
                    .foregroundStyle(.ragnarokTextAccent)

                Spacer(minLength: 0)

                Text(lastAction)
                    .font(metrics.font.caption)
                    .foregroundStyle(.ragnarokTextSecondary)
            }

            RagnarokTitleBar("Basic Information") {
                RagnarokTitleBarButton(.minimize) {
                    lastAction = "Minimized"
                }
                RagnarokTitleBarButton(.close) {
                    lastAction = "Closed"
                }
            }

            RagnarokTitleBar("Inventory", onStatusTap: {
                lastAction = "Window Menu"
            }) {
                RagnarokTitleBarButton(isLocked ? .lock : .unlock) {
                    isLocked.toggle()
                    lastAction = isLocked ? "Locked" : "Unlocked"
                }
                RagnarokTitleBarButton(isCollapsed ? .expand : .collapse) {
                    isCollapsed.toggle()
                    lastAction = isCollapsed ? "Collapsed" : "Expanded"
                }
                RagnarokTitleBarButton(.close) {
                    lastAction = "Closed"
                }
            }

            RagnarokTitleBar("Message", showsStatusOrb: true)

            RagnarokTitleBar("Plain Header", showsStatusOrb: false)

            RagnarokTitleBar()
        }
    }

    private var bottomBarSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("BottomBar")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            RagnarokBottomBar {
                Button("OK") {
                    lastAction = "OK"
                }
                .buttonStyle(.ragnarok)

                Button("Cancel") {
                    lastAction = "Cancel"
                }
                .buttonStyle(.ragnarok)
            }

            RagnarokBottomBar(showsResizeGrip: true) {
                Text("Weight: 210 / 2,000")
            } trailing: {
                Button("Sort") {
                    lastAction = "Sorted"
                }
                .buttonStyle(.ragnarok)
            }

            RagnarokBottomBar("Zeny: 1,250,000", showsResizeGrip: true)

            RagnarokBottomBar {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Selected: Red Potion x10")
                    Text("Total: 500 Zeny")
                }
            } trailing: {
                Button("Buy") {
                    lastAction = "Bought"
                }
                .buttonStyle(.ragnarok)
            }

            RagnarokBottomBar(showsResizeGrip: true)
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }
}

#Preview("Containers — Regular") {
    RagnarokContainersGallery()
        .controlSize(.regular)
        .frame(width: 420, height: 500)
}

#Preview("Containers — Large") {
    RagnarokContainersGallery()
        .controlSize(.large)
        .frame(width: 420, height: 580)
}
