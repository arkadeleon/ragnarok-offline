//
//  ClientResourceTipView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/7.
//

import SwiftUI
import TipKit

struct ClientResourceTip: Tip {
    enum ActionID {
        static let setUpLocalClient = "set-up-local-client"
        static let setUpRemoteClient = "set-up-remote-client"
    }

    @Parameter(.transient)
    static var isClientResourceAvailable: Bool = false

    var title: Text {
        Text("Client Resources Required")
    }

    var message: Text? {
        Text("Client resources are not set up. Icons and sprites won't appear.")
    }

    var image: Image? {
        Image(systemName: "folder.badge.questionmark")
    }

    var actions: [Action] {
        Action(id: ActionID.setUpLocalClient, title: String(localized: "Set Up Local Client"))
        Action(id: ActionID.setUpRemoteClient, title: String(localized: "Set Up Remote Client"))
    }

    var rules: [Rule] {
        #Rule(Self.$isClientResourceAvailable) {
            !$0
        }
    }
}

struct ClientResourceTipView: View {
    @Environment(SettingsModel.self) private var settings

    private let tip = ClientResourceTip()

    @State private var isLocalClientSettingsPresented = false
    @State private var isRemoteClientSettingsPresented = false

    var body: some View {
        TipView(tip) { action in
            switch action.id {
            case ClientResourceTip.ActionID.setUpLocalClient:
                isLocalClientSettingsPresented = true
            case ClientResourceTip.ActionID.setUpRemoteClient:
                isRemoteClientSettingsPresented = true
            default:
                break
            }
        }
        .sheet(isPresented: $isLocalClientSettingsPresented) {
            NavigationStack {
                LocalClientSettingsView(showsCloseButton: true)
            }
            #if os(macOS)
            .frame(width: 480, height: 520)
            #endif
        }
        .sheet(isPresented: $isRemoteClientSettingsPresented) {
            NavigationStack {
                RemoteClientSettingsView(showsCloseButton: true)
            }
            #if os(macOS)
            .frame(width: 480, height: 520)
            #endif
            .environment(settings)
        }
    }
}

#Preview {
    List {
        ClientResourceTipView()
    }
    .environment(SettingsModel())
}
