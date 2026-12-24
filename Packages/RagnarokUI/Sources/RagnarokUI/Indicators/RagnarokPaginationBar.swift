//
//  RagnarokPaginationBar.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/24.
//

import SwiftUI

/// Classic Ragnarok Online pagination bar (`nc_firstpage`, `nc_prevpage`, `nc_nextpage`, `nc_lastpage`).
public struct RagnarokPaginationBar: View {
    @Binding var page: Int
    var pageCount: Int
    var showsEdgeButtons: Bool
    var formatPage: (Int, Int) -> String

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    public var body: some View {
        HStack(spacing: metrics.isLarge ? 10 : 8) {
            HStack(spacing: metrics.isLarge ? 4 : 2) {
                if showsEdgeButtons {
                    PaginationButton(kind: .first) {
                        page = 1
                    }
                    .disabled(!canGoPrevious)
                    .accessibilityLabel("First Page")
                }

                PaginationButton(kind: .previous) {
                    page -= 1
                }
                .disabled(!canGoPrevious)
                .accessibilityLabel("Previous Page")
            }

            Text(formatPage(page, pageCount))
                .font(metrics.font.numeric)
                .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                .lineLimit(1)
                .frame(minWidth: readoutMinWidth)

            HStack(spacing: metrics.isLarge ? 4 : 2) {
                PaginationButton(kind: .next) {
                    page += 1
                }
                .disabled(!canGoNext)
                .accessibilityLabel("Next Page")

                if showsEdgeButtons {
                    PaginationButton(kind: .last) {
                        page = pageCount
                    }
                    .disabled(!canGoNext)
                    .accessibilityLabel("Last Page")
                }
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var canGoPrevious: Bool {
        isEnabled && page > 1
    }

    private var canGoNext: Bool {
        isEnabled && page < pageCount
    }

    private var readoutMinWidth: CGFloat {
        metrics.isLarge ? 60 : 44
    }

    public init(
        page: Binding<Int>,
        pageCount: Int,
        showsEdgeButtons: Bool = true,
        formatPage: @escaping (Int, Int) -> String = { "\($0) / \($1)" }
    ) {
        self._page = page
        self.pageCount = pageCount
        self.showsEdgeButtons = showsEdgeButtons
        self.formatPage = formatPage
    }
}

// MARK: - Internal Implementation

private enum PaginationArrowKind {
    case first
    case previous
    case next
    case last
}

private struct PaginationButton: View {
    var kind: PaginationArrowKind
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            PaginationArrowView(kind: kind)
        }
        .buttonStyle(PaginationButtonStyle())
    }
}

private struct PaginationButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PaginationButtonBody(configuration: configuration)
    }
}

private struct PaginationButtonBody: View {
    var configuration: ButtonStyle.Configuration

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false

    var body: some View {
        let chamfer: CGFloat = metrics.isLarge ? RagnarokMetrics.controlCornerRadius : RagnarokMetrics.insetCornerRadius
        let side = metrics.buttonHeight

        configuration.label
            .foregroundStyle(strokeColor)
            .frame(width: side * 0.62, height: side * 0.56)
            .offset(
                x: configuration.isPressed && isEnabled ? 0.5 : 0,
                y: configuration.isPressed && isEnabled ? 0.5 : 0
            )
            .frame(width: side, height: side)
            .background {
                GelSurface(
                    tone: surfaceTone,
                    chamfer: chamfer
                )
            }
            .contentShape(ChamferedRectangle(chamfer: chamfer))
            .onHover { hovering in
                isHovering = hovering
            }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var surfaceTone: GelSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        if configuration.isPressed || isHovering {
            return .iceBlue
        }
        return .silver
    }

    private var strokeColor: Color {
        if !isEnabled {
            return .ragnarokTextDisabled
        }
        if configuration.isPressed || isHovering {
            return .ragnarokTextAccent
        }
        return Color(#colorLiteral(red: 0.3529411765, green: 0.4078431373, blue: 0.5254901961, alpha: 1))
    }
}

/// Classic outlined & light-filled single/double pagination arrows (`nc_firstpage/prevpage/nextpage/lastpage.bmp`).
private struct PaginationArrowView: View {
    var kind: PaginationArrowKind

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            // Slender 1:2 triangles matching nc_*page.bmp with a slightly wider double-arrow separation
            let triHeight = h * 0.92
            let triWidth = triHeight * 0.48
            let step = triHeight * 0.40
            let topY = (h - triHeight) / 2

            switch kind {
            case .previous:
                let rect = CGRect(x: (w - triWidth) / 2, y: topY, width: triWidth, height: triHeight)
                arrow(in: rect, pointingLeft: true, fill: frontFillColor)

            case .next:
                let rect = CGRect(x: (w - triWidth) / 2, y: topY, width: triWidth, height: triHeight)
                arrow(in: rect, pointingLeft: false, fill: frontFillColor)

            case .first:
                let totalWidth = triWidth + step
                let startX = (w - totalWidth) / 2
                ZStack {
                    arrow(
                        in: CGRect(x: startX, y: topY, width: triWidth, height: triHeight),
                        pointingLeft: true,
                        fill: backFillColor
                    )
                    arrow(
                        in: CGRect(x: startX + step, y: topY, width: triWidth, height: triHeight),
                        pointingLeft: true,
                        fill: frontFillColor
                    )
                }

            case .last:
                let totalWidth = triWidth + step
                let startX = (w - totalWidth) / 2
                ZStack {
                    arrow(
                        in: CGRect(x: startX + step, y: topY, width: triWidth, height: triHeight),
                        pointingLeft: false,
                        fill: backFillColor
                    )
                    arrow(
                        in: CGRect(x: startX, y: topY, width: triWidth, height: triHeight),
                        pointingLeft: false,
                        fill: frontFillColor
                    )
                }
            }
        }
    }

    private var frontFillColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)) // #FFFFFF
            : Color(#colorLiteral(red: 0.90, green: 0.90, blue: 0.90, alpha: 1))
    }

    private var backFillColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.8588235294, green: 0.8588235294, blue: 0.8588235294, alpha: 1)) // #DBDBDB
            : Color(#colorLiteral(red: 0.84, green: 0.84, blue: 0.84, alpha: 1))
    }

    private func arrow(in rect: CGRect, pointingLeft: Bool, fill: Color) -> some View {
        let shape = PaginationTriangleShape(pointingLeft: pointingLeft)
        return ZStack {
            shape.fill(fill)
            shape.stroke(style: StrokeStyle(lineWidth: 1, lineJoin: .miter, miterLimit: 4))
        }
        .frame(width: rect.width, height: rect.height)
        .position(x: rect.midX, y: rect.midY)
    }
}

private struct PaginationTriangleShape: Shape {
    var pointingLeft: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if pointingLeft {
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        } else {
            path.move(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        }
        path.closeSubpath()
        return path
    }
}
