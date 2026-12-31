//
//  CastBarView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/31.
//

import SwiftUI

struct CastBarView: View {
    private let barWidth: CGFloat = 60
    private let barHeight: CGFloat = 6

    var progress: CGFloat

    var body: some View {
        let clampedProgress = min(max(progress, 0), 1)
        ZStack(alignment: .leading) {
            Rectangle()
                .fill(Color(#colorLiteral(red: 0.06274509804, green: 0.09411764706, blue: 0.6117647059, alpha: 1)))
                .frame(width: barWidth, height: barHeight)

            Rectangle()
                .fill(Color(#colorLiteral(red: 0.2588235294, green: 0.2588235294, blue: 0.2588235294, alpha: 1)))
                .frame(width: barWidth - 2, height: barHeight - 2)
                .offset(x: 1)

            Rectangle()
                .fill(Color(red: 0, green: 1, blue: 0))
                .frame(width: (barWidth - 2) * clampedProgress, height: barHeight - 2)
                .offset(x: 1)
        }
    }
}

#Preview {
    TimelineView(.animation) { context in
        let duration = 2.0
        let progress = context.date.timeIntervalSinceReferenceDate
            .truncatingRemainder(dividingBy: duration) / duration
        CastBarView(progress: progress)
    }
    .padding()
}
