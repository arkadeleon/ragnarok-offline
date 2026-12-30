//
//  BroadcastBannerView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/30.
//

import SwiftUI

struct BroadcastBannerView: View {
    var broadcasts: [MessageCenter.Broadcast]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(broadcasts) { broadcast in
                Text(broadcast.content)
                    .font(.game(size: CGFloat(broadcast.fontSize)))
                    .foregroundStyle(Color(broadcast.color))
                    .multilineTextAlignment(.center)
                    .shadow(color: .black, radius: 1, y: 1)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.45))
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .circular))
                    .overlay {
                        RoundedRectangle(cornerRadius: 4, style: .circular)
                            .strokeBorder(Color.white.opacity(0.25))
                    }
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: broadcasts.map(\.id))
        .allowsHitTesting(false)
    }
}

#Preview {
    BroadcastBannerView(broadcasts: [
        MessageCenter.Broadcast(content: "Welcome to Ragnarok Online!", color: .yellow),
        MessageCenter.Broadcast(content: "Server maintenance will begin in 10 minutes.", color: .cyan),
        MessageCenter.Broadcast(content: "A boss monster has appeared in Prontera Field.", color: MessageCenter.MessageColor(rgb: 0x62B0FF), fontSize: 14),
    ])
    .padding()
    .background(Color.gray)
}
