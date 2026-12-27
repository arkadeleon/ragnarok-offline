//
//  RagnarokBottomBar.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/27.
//

import SwiftUI

/// Classic Ragnarok Online pinstripe window bottom bar (`btnbar_left/mid/right.bmp`, `btnbar_*2.bmp`, `btnbar_*3.bmp`)
/// with a leading info slot, trailing action button group, optional corner resize grip, and automatic height adaptation.
public struct RagnarokBottomBar<Leading: View, Trailing: View>: View {
    var showsResizeGrip: Bool
    var leading: Leading
    var trailing: Trailing

    @Environment(\.controlSize) private var controlSize

    public var body: some View {
        let shape = ChamferedRectangle(chamfer: RagnarokMetrics.windowCornerRadius, corners: .bottom)

        HStack(spacing: metrics.isLarge ? 10 : 6) {
            if !(leading is EmptyView) {
                leading
            }

            Spacer(minLength: 0)

            if !(trailing is EmptyView) {
                HStack(spacing: metrics.isLarge ? 6 : 4) {
                    trailing
                }
            }
        }
        .font(metrics.font.caption)
        .foregroundStyle(.ragnarokTextSecondary)
        .padding(.leading, horizontalPadding)
        .padding(.trailing, trailingPadding)
        .padding(.vertical, verticalPadding)
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .background {
            PinstripeSurface(axis: .horizontal)
                .clipShape(shape)
        }
        .overlay(alignment: .bottomTrailing) {
            if showsResizeGrip {
                ResizeGrip(size: resizeGripSize)
                    .padding(metrics.isLarge ? 4 : 3)
            }
        }
        .overlay {
            shape
                .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var minHeight: CGFloat {
        trailing is EmptyView ? metrics.bottomBarHeight : metrics.bottomBarWideHeight
    }

    private var horizontalPadding: CGFloat {
        metrics.isLarge ? 10 : 6
    }

    private var verticalPadding: CGFloat {
        if trailing is EmptyView {
            return metrics.isLarge ? 6 : 4
        }
        return metrics.isLarge ? 7 : 4
    }

    private var trailingPadding: CGFloat {
        guard showsResizeGrip else {
            return horizontalPadding
        }
        return horizontalPadding + resizeGripSize + (metrics.isLarge ? 4 : 2)
    }

    private var resizeGripSize: CGFloat {
        metrics.isLarge ? 13 : 10
    }

    public init(
        showsResizeGrip: Bool = false,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.showsResizeGrip = showsResizeGrip
        self.leading = leading()
        self.trailing = trailing()
    }
}

extension RagnarokBottomBar where Leading == EmptyView {
    public init(
        showsResizeGrip: Bool = false,
        @ViewBuilder actions: () -> Trailing
    ) {
        self.showsResizeGrip = showsResizeGrip
        self.leading = EmptyView()
        self.trailing = actions()
    }
}

extension RagnarokBottomBar where Leading == Text, Trailing == EmptyView {
    public init(
        _ infoKey: LocalizedStringKey,
        showsResizeGrip: Bool = false
    ) {
        self.showsResizeGrip = showsResizeGrip
        self.leading = Text(infoKey)
        self.trailing = EmptyView()
    }

    public init<S: StringProtocol>(
        _ info: S,
        showsResizeGrip: Bool = false
    ) {
        self.showsResizeGrip = showsResizeGrip
        self.leading = Text(info)
        self.trailing = EmptyView()
    }
}

extension RagnarokBottomBar where Leading == EmptyView, Trailing == EmptyView {
    public init(
        showsResizeGrip: Bool = false
    ) {
        self.showsResizeGrip = showsResizeGrip
        self.leading = EmptyView()
        self.trailing = EmptyView()
    }
}
