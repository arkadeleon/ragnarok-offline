//
//  WarpListView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/9/7.
//

import RagnarokNetwork
import SwiftUI

/// Lists destination maps for warp and teleport skills (`PACKET_ZC_WARPLIST`).
///
/// Triggered by:
/// - Acolyte skill Teleport (`AL_TELEPORT`)
/// - Acolyte skill Warp Portal (`AL_WARP`)
/// - Odin's Recall (`ALL_ODINS_RECALL`)
struct WarpListView: View {
    var warpList: WarpList

    @Environment(PlaySession.self) private var playSession
    @Environment(GameContext.self) private var gameContext

    @State private var selectedIndex = 0

    var body: some View {
        GameWindow {
            VStack(spacing: 5) {
                Text(gameContext.messageStringTable.localizedMessageString(forID: 213))
                    .font(.game())
                    .foregroundStyle(Color.gameLabel)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(5)
                    .background(Color(#colorLiteral(red: 0.9372549020, green: 0.9568627451, blue: 0.9411764706, alpha: 1)))

                WarpListBox(mapNames: warpList.mapNames, selectedIndex: $selectedIndex)
            }
            .padding(5)
        } bottomBar: {
            GameBottomBar {
                // btn_ok.bmp
                Button {
                    let mapName = warpList.mapNames[selectedIndex]
                    playSession.selectWarpPoint(mapName: mapName)
                } label: {
                    Text("OK", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)

                // btn_cancel.bmp
                Button {
                    playSession.cancelWarpPoint()
                } label: {
                    Text("cancel", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)
            }
        }
        .gameWindowCloseAction {
            playSession.cancelWarpPoint()
        }
        .frame(width: 280)
        .onChange(of: warpList.mapNames) {
            selectedIndex = 0
        }
    }
}

private struct WarpListBox: View {
    var mapNames: [String]
    @Binding var selectedIndex: Int

    @Environment(GameContext.self) private var gameContext

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<mapNames.count, id: \.self) { index in
                    Text(displayName(forMapName: mapNames[index]))
                        .font(.game())
                        .foregroundStyle(Color.gameLabel)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 3)
                        .background(selectedIndex == index ? Color(#colorLiteral(red: 0.8039215686, green: 0.8784313725, blue: 1, alpha: 1)) : .clear)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedIndex = index
                        }
                }
            }
        }
        .frame(height: 80)
        .background(Color(#colorLiteral(red: 0.9764705882, green: 0.9764705882, blue: 0.9764705882, alpha: 1)))
    }

    private func displayName(forMapName mapName: String) -> String {
        let mapNameStem = mapName.split(separator: ".", maxSplits: 1).first.map(String.init) ?? mapName
        return gameContext.mapInfoTable.localizedMapName(forMapName: mapNameStem) ?? mapNameStem
    }
}

#Preview {
    let warpList = WarpList(
        skillID: 26,
        mapNames: [
            "Random.gat",
            "prontera.gat",
        ]
    )

    WarpListView(warpList: warpList)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
