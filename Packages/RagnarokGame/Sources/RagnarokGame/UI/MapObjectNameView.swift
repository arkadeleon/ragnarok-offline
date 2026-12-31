//
//  MapObjectNameView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/31.
//

import RagnarokNetwork
import SwiftUI

struct MapObjectNameView: View {
    var text: String
    var objectType: MapObjectType

    var body: some View {
        ZStack {
            Text(text)
                .foregroundStyle(.black)
                .offset(x: -1, y: 0)
            Text(text)
                .foregroundStyle(.black)
                .offset(x: 1, y: 0)
            Text(text)
                .foregroundStyle(.black)
                .offset(x: 0, y: -1)
            Text(text)
                .foregroundStyle(.black)
                .offset(x: 0, y: 1)
            Text(text)
                .foregroundStyle(textColor)
        }
        .font(.game())
        .fixedSize()
    }

    private var textColor: Color {
        switch objectType {
        case .monster, .abr, .bionic, .disguised:
            Color(#colorLiteral(red: 1, green: 0.7764705882, blue: 0.7764705882, alpha: 1))
        case .npc, .npc2:
            Color(#colorLiteral(red: 0.5803921569, green: 0.7411764706, blue: 0.968627451, alpha: 1))
        default:
            .white
        }
    }
}
