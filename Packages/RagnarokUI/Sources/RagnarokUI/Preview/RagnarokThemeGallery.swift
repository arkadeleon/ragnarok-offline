//
//  RagnarokThemeGallery.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct RagnarokThemeGallery: View {
    @Environment(\.controlSize) private var controlSize

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                colorSection
                RagnarokDivider()
                gelSection
                RagnarokDivider()
                surfacePrimitivesSection
                RagnarokDivider()
                symbolsSection
                RagnarokDivider()
                cooldownSection
                RagnarokDivider()
                richTextSection
                RagnarokDivider()
                typographySection
            }
            .padding(16)
        }
        .background(.ragnarokSurface)
    }

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Semantic Colors")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], spacing: 8) {
                swatch("surface", color: .ragnarokSurface)
                swatch("surfaceSubtle", color: .ragnarokSurfaceSubtle)
                swatch("surfaceTranslucent", color: .ragnarokSurfaceTranslucent)
                swatch("border", color: .ragnarokBorder)
                swatch("borderAccent", color: .ragnarokBorderAccent)
                swatch("textPrimary", color: .ragnarokTextPrimary)
                swatch("textAccent", color: .ragnarokTextAccent)
                swatch("textSecondary", color: .ragnarokTextSecondary)
                swatch("textDisabled", color: .ragnarokTextDisabled)
                swatch("accent", color: .ragnarokAccent)
                swatch("selection", color: .ragnarokSelection)
                swatch("positive", color: .ragnarokPositive)
                swatch("danger", color: .ragnarokDanger)
            }
        }
    }

    private var gelSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("GelSurface (45° Chamfer + 25% Crease)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 8) {
                ForEach(GelSurface.Tone.allCases, id: \.self) { tone in
                    ZStack {
                        GelSurface(tone: tone)
                        Text(tone.rawValue)
                            .font(metrics.font.body)
                            .foregroundStyle(tone == .disabled ? .ragnarokTextDisabled : .ragnarokTextPrimary)
                    }
                    .frame(height: metrics.buttonHeight)
                }
            }

            HStack(spacing: 8) {
                ForEach([("OK", GelSurface.Tone.silver), ("Cancel", .iceBlue), ("Close", .disabled)], id: \.0) { label, tone in
                    Text(label)
                        .font(metrics.font.body)
                        .foregroundStyle(tone == .disabled ? .ragnarokTextDisabled : .ragnarokTextPrimary)
                        .padding(.horizontal, 10)
                        .frame(minWidth: metrics.buttonMinWidth)
                        .frame(height: metrics.buttonHeight)
                        .background {
                            GelSurface(tone: tone)
                        }
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var surfacePrimitivesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Surface Primitives")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 12) {
                ForEach(OrbSurface.Tone.allCases, id: \.self) { tone in
                    VStack(spacing: 4) {
                        HStack(spacing: 6) {
                            OrbSurface(tone: tone)
                                .frame(width: metrics.titleBarOrbSize, height: metrics.titleBarOrbSize)
                            OrbSurface(tone: tone, isPressed: true)
                                .frame(width: metrics.titleBarOrbSize, height: metrics.titleBarOrbSize)
                        }
                        Text(tone.rawValue)
                            .font(metrics.font.caption)
                            .foregroundStyle(.ragnarokTextSecondary)
                    }
                }

                Spacer()

                VStack(spacing: 4) {
                    ZStack(alignment: .bottomTrailing) {
                        PinstripeSurface()
                            .frame(width: 48, height: 28)
                            .overlay {
                                Rectangle().strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
                            }
                        ResizeGrip()
                            .padding(3)
                    }
                    Text("resizeGrip")
                        .font(metrics.font.caption)
                        .foregroundStyle(.ragnarokTextSecondary)
                }
            }

            HStack(spacing: 12) {
                ForEach(CapsuleSurface.Tone.allCases, id: \.self) { tone in
                    VStack(spacing: 4) {
                        CapsuleSurface(tone: tone, style: .bar)
                            .frame(height: metrics.gaugeHeight)
                        CapsuleSurface(tone: tone, style: .thumb)
                            .frame(height: metrics.gaugeHeight)
                        Text(tone.rawValue)
                            .font(metrics.font.caption)
                            .foregroundStyle(.ragnarokTextSecondary)
                    }
                }
            }

            HStack(spacing: 12) {
                ForEach(TrackSurface.Style.allCases, id: \.self) { style in
                    VStack(spacing: 4) {
                        TrackSurface(style: style)
                            .frame(height: metrics.gaugeHeight)
                        Text("track.\(style.rawValue)")
                            .font(metrics.font.caption)
                            .foregroundStyle(.ragnarokTextSecondary)
                    }
                }
            }

            HStack(spacing: 10) {
                PinstripeSurface(axis: .horizontal)
                    .frame(height: metrics.bottomBarHeight)
                    .overlay {
                        Rectangle().strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
                    }
                    .overlay {
                        Text("Horizontal Pinstripe")
                            .font(metrics.font.caption)
                            .foregroundStyle(.ragnarokTextPrimary)
                    }

                PinstripeSurface(axis: .vertical)
                    .frame(height: metrics.bottomBarHeight)
                    .overlay {
                        Rectangle().strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
                    }
                    .overlay {
                        Text("Vertical Pinstripe")
                            .font(metrics.font.caption)
                            .foregroundStyle(.ragnarokTextPrimary)
                    }
            }

            HStack(spacing: 10) {
                ZStack(alignment: .leading) {
                    InsetSurface(isFocused: false)
                    Text("Inset (Normal)")
                        .font(metrics.font.body)
                        .foregroundStyle(.ragnarokTextSecondary)
                        .padding(.horizontal, 6)
                }
                .frame(height: metrics.textFieldHeight)

                ZStack(alignment: .leading) {
                    InsetSurface(isFocused: true)
                    Text("Inset (Focused)")
                        .font(metrics.font.body)
                        .foregroundStyle(.ragnarokTextPrimary)
                        .padding(.horizontal, 6)
                }
                .frame(height: metrics.textFieldHeight)
            }

            HStack(spacing: 10) {
                ZStack(alignment: .leading) {
                    SelectionHighlight(prominence: .subtle, chamfer: RagnarokMetrics.insetCornerRadius)
                    Text("Selection (.subtle)")
                        .font(metrics.font.body)
                        .foregroundStyle(.ragnarokTextPrimary)
                        .padding(.horizontal, 6)
                }
                .frame(height: metrics.buttonHeight)

                ZStack(alignment: .leading) {
                    SelectionHighlight(prominence: .prominent, chamfer: RagnarokMetrics.insetCornerRadius)
                    Text("Selection (.prominent)")
                        .font(metrics.font.body)
                        .foregroundStyle(.ragnarokTextPrimary)
                        .padding(.horizontal, 6)
                }
                .frame(height: metrics.buttonHeight)
            }
        }
    }

    private var symbolsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("RagnarokSymbol")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 8)], spacing: 8) {
                ForEach(RagnarokSymbol.Kind.allCases, id: \.self) { kind in
                    VStack(spacing: 4) {
                        RagnarokSymbol(kind)
                            .fill(Color(#colorLiteral(red: 0.4549019608, green: 0.631372549, blue: 0.9294117647, alpha: 1)))
                            .overlay {
                                RagnarokSymbol(kind)
                                    .stroke(Color(#colorLiteral(red: 0.2549019608, green: 0.3921568627, blue: 0.6901960784, alpha: 1)), lineWidth: 0.8)
                            }
                            .frame(width: metrics.isLarge ? 16 : 12, height: metrics.isLarge ? 16 : 12)
                            .frame(height: metrics.isLarge ? 22 : 18)
                        Text(kind.rawValue)
                            .font(metrics.font.caption)
                            .foregroundStyle(.ragnarokTextSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 4)
                    .background(.ragnarokSurfaceSubtle, in: ChamferedRectangle(chamfer: RagnarokMetrics.insetCornerRadius))
                    .overlay {
                        ChamferedRectangle(chamfer: RagnarokMetrics.insetCornerRadius)
                            .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
                    }
                }
            }
        }
    }

    private var cooldownSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CooldownOverlay (8-Segment Sweep)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 10) {
                ForEach([0.0, 0.2, 0.45, 0.72, 0.92], id: \.self) { progress in
                    VStack(spacing: 3) {
                        ZStack {
                            GelSurface(tone: .iceBlue)
                            Text("LV5")
                                .font(metrics.font.badge)
                                .foregroundStyle(.ragnarokTextAccent)
                            RagnarokCooldownOverlay(progress: progress)
                        }
                        .frame(width: metrics.slotSize, height: metrics.slotSize)
                        .clipShape(ChamferedRectangle())

                        Text("\(Int(progress * 100))%")
                            .font(metrics.font.caption)
                            .foregroundStyle(.ragnarokTextSecondary)
                    }
                }

                Spacer(minLength: 0)

                VStack(spacing: 3) {
                    ZStack {
                        GelSurface(tone: .silver)
                        Text("BUF")
                            .font(metrics.font.badge)
                            .foregroundStyle(.ragnarokTextPrimary)
                        RagnarokCooldownOverlay(progress: 0.65, direction: .clockwiseFill)
                    }
                    .frame(width: metrics.slotSize, height: metrics.slotSize)
                    .clipShape(ChamferedRectangle())

                    Text("Reverse")
                        .font(metrics.font.caption)
                        .foregroundStyle(.ragnarokTextSecondary)
                }
            }
        }
    }

    private var richTextSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("RichText & Text Outline")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            RagnarokRichText(
                "^0000FFRed Potion^000000 restores ^228B2245 HP^000000. Talk to <NAVI>Kafra Employee<INFO>prontera,152,326</INFO></NAVI> or inspect <ITEM>Apple<INFO>512</INFO></ITEM>. (^777777Weight: ^0000007)"
            )
            .font(metrics.font.body)
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ragnarokSurfaceSubtle, in: ChamferedRectangle(chamfer: RagnarokMetrics.insetCornerRadius))
            .overlay {
                ChamferedRectangle(chamfer: RagnarokMetrics.insetCornerRadius)
                    .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
            }

            HStack(spacing: 12) {
                RagnarokRichText("^FFFFFFHP 1,240^000000 / ^88CCFFSP 320", defaultColor: .white)
                    .font(metrics.font.numeric)
                    .ragnarokTextOutline()
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.ragnarokSurfaceTranslucent, in: ChamferedRectangle(chamfer: RagnarokMetrics.insetCornerRadius))

                Text("Prontera Castle")
                    .font(metrics.font.windowTitle)
                    .foregroundStyle(.ragnarokTextPrimary)
                    .ragnarokTextShadow(color: .white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background {
                        GelSurface(tone: .iceBlue)
                    }
            }
        }
    }

    private var typographySection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Typography (\(metrics.isLarge ? ".large" : ".regular"))")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            Text("Window Title — Prontera Field")
                .font(metrics.font.windowTitle)
                .foregroundStyle(.ragnarokTextPrimary)
            Text("Section Header — Character Status")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)
            Text("Body — Red Potion restores 45 HP.")
                .font(metrics.font.body)
                .foregroundStyle(.ragnarokTextPrimary)
            Text("Caption — Weight 7 / 2000")
                .font(metrics.font.caption)
                .foregroundStyle(.ragnarokTextSecondary)
            Text("Numeric — 12,345 / 99,999 Zeny")
                .font(metrics.font.numeric)
                .foregroundStyle(.ragnarokTextPrimary)
            Text("Badge — NEW 99+")
                .font(metrics.font.badge)
                .foregroundStyle(.ragnarokTextAccent)
        }
    }

    private func swatch(_ name: String, color: Color) -> some View {
        HStack(spacing: 6) {
            ChamferedRectangle(chamfer: RagnarokMetrics.insetCornerRadius)
                .fill(color)
                .frame(width: 22, height: 22)
                .overlay {
                    ChamferedRectangle(chamfer: RagnarokMetrics.insetCornerRadius)
                        .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
                }
            Text(name)
                .font(metrics.font.caption)
                .foregroundStyle(.ragnarokTextPrimary)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(4)
        .background(.ragnarokSurfaceSubtle, in: ChamferedRectangle(chamfer: RagnarokMetrics.insetCornerRadius))
    }
}

#Preview("Regular Size") {
    RagnarokThemeGallery()
        .controlSize(.regular)
        .frame(width: 420, height: 640)
}

#Preview("Large Size") {
    RagnarokThemeGallery()
        .controlSize(.large)
        .frame(width: 420, height: 640)
}
