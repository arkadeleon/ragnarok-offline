//
//  MapObjectChatView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/31.
//

import SwiftUI

struct MapObjectChatView: View {
    var message: String
    var color: MessageCenter.MessageColor?

    var body: some View {
        Text(message)
            .font(.game())
            .lineSpacing(4)
            .multilineTextAlignment(.leading)
            .foregroundStyle(color.map(Color.init) ?? .white)
            .shadow(color: .black, radius: 0, x: 1, y: 1)
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .background(Color.black.opacity(0.4), in: RoundedRectangle(cornerRadius: 2))
            .overlay {
                RoundedRectangle(cornerRadius: 2)
                    .strokeBorder(Color(#colorLiteral(red: 0.3607843137, green: 0.3607843137, blue: 0.3607843137, alpha: 1)), lineWidth: 1)
            }
    }
}

#Preview {
    VStack(spacing: 12) {
        MapObjectChatView(message: "Poring : Hello!")
        MapObjectChatView(message: "Kafra Employee : Welcome to the Kafra Corporation. The Kafra Services are always on your side.")
        MapObjectChatView(message: "Guard : Halt! Who goes there?", color: MessageCenter.MessageColor(bgr: 0x00FF00))
    }
    .frame(maxWidth: 220)
    .padding(24)
    .background(Color.gray)
}
