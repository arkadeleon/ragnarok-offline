//
//  RagnarokIndicatorsGallery.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

struct RagnarokIndicatorsGallery: View {
    @Environment(\.controlSize) private var controlSize

    @State private var hpRatio = 0.78
    @State private var lowHPRatio = 0.18
    @State private var spRatio = 0.62
    @State private var loadingProgress = 0.68
    @State private var currentPage = 3
    @State private var compactPage = 1
    @State private var indicatorPage = 1
    @State private var isToastPresented = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                gaugesSection
                progressSection
                badgesSection
                statusDotsSection
                paginationSection
                pageIndicatorSection
                toastSection
                emptyStateSection
                scrollIndicatorSection
            }
            .padding(16)
        }
        .background(.ragnarokSurface)
        .ragnarokToast(
            isPresented: $isToastPresented,
            title: "Item Acquired",
            message: "Red Potion (10) added to inventory.",
            tone: .green
        )
    }

    private var gaugesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Gauges (.ragnarok / .ragnarok(tone:))")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            VStack(alignment: .leading, spacing: 8) {
                Gauge(value: hpRatio) {
                    Text("HP")
                } currentValueLabel: {
                    Text("\(Int(hpRatio * 4820)) / 4820")
                }
                .gaugeStyle(.ragnarok)

                Gauge(value: lowHPRatio) {
                    Text("HP (Low)")
                } currentValueLabel: {
                    Text("\(Int(lowHPRatio * 4820)) / 4820")
                }
                .gaugeStyle(.ragnarok(tone: .red))

                Gauge(value: spRatio) {
                    Text("SP")
                } currentValueLabel: {
                    Text("\(Int(spRatio * 1240)) / 1240")
                }
                .gaugeStyle(.ragnarok(tone: .blue))
            }

            HStack(spacing: 12) {
                Gauge(value: 0.65) {
                    Text("Green")
                } currentValueLabel: {
                    Text("65%")
                }
                .gaugeStyle(.ragnarok(tone: .green))

                Gauge(value: 0.5) {
                    Text("Disabled")
                } currentValueLabel: {
                    Text("50%")
                }
                .gaugeStyle(.ragnarok)
                .disabled(true)
            }
        }
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Progress (.ragnarok)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            VStack(alignment: .leading, spacing: 8) {
                ProgressView(value: loadingProgress) {
                    Text("Loading Map")
                } currentValueLabel: {
                    Text("\(Int(loadingProgress * 100))%")
                }
                .progressViewStyle(.ragnarok)

                ProgressView(value: 0.32) {
                    Text("Downloading Patch")
                } currentValueLabel: {
                    Text("32%")
                }
                .progressViewStyle(.ragnarok)

                ProgressView(value: 1.0) {
                    Text("Complete")
                } currentValueLabel: {
                    Text("100%")
                }
                .progressViewStyle(.ragnarok)

                ProgressView {
                    Text("Connecting...")
                }
                .progressViewStyle(.ragnarok)

                ProgressView(value: 0.5) {
                    Text("Disabled")
                } currentValueLabel: {
                    Text("50%")
                }
                .progressViewStyle(.ragnarok)
                .disabled(true)
            }
        }
    }

    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Badges (RagnarokBadge)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 8) {
                RagnarokBadge("N", tone: .red)
                RagnarokBadge("NEW", tone: .red)
                RagnarokBadge(3)
                RagnarokBadge(128)
                RagnarokBadge("Lv.99")
                RagnarokBadge("ON", tone: .green)
                RagnarokBadge("Passive", tone: .neutral)
                RagnarokBadge("OFF")
                    .disabled(true)
            }
        }
    }

    private var statusDotsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Status Dots (RagnarokStatusDot)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 14) {
                HStack(spacing: 5) {
                    RagnarokStatusDot(tone: .green)
                    Text("Online")
                }

                HStack(spacing: 5) {
                    RagnarokStatusDot(tone: .blue)
                    Text("Active")
                }

                HStack(spacing: 5) {
                    RagnarokStatusDot(tone: .yellow)
                    Text("Away")
                }

                HStack(spacing: 5) {
                    RagnarokStatusDot(tone: .red)
                    Text("Alert")
                }

                HStack(spacing: 5) {
                    RagnarokStatusDot(tone: .neutral)
                    Text("Offline")
                }

                HStack(spacing: 5) {
                    RagnarokStatusDot(tone: .green)
                    Text("Disabled")
                }
                .disabled(true)
            }
            .font(metrics.font.caption)
            .foregroundStyle(.ragnarokTextPrimary)
        }
    }

    private var paginationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Pagination (RagnarokPaginationBar)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            VStack(alignment: .leading, spacing: 8) {
                RagnarokPaginationBar(page: $currentPage, pageCount: 12)

                RagnarokPaginationBar(
                    page: $compactPage,
                    pageCount: 5,
                    showsEdgeButtons: false
                ) { page, count in
                    "Page \(page) of \(count)"
                }

                RagnarokPaginationBar(page: .constant(2), pageCount: 8)
                    .disabled(true)
            }
        }
    }

    private var pageIndicatorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Page Indicator (RagnarokPageIndicator)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            HStack(spacing: 20) {
                RagnarokPageIndicator(currentPage: $indicatorPage, pageCount: 5)
                RagnarokPageIndicator(currentPage: 2, pageCount: 5)
                RagnarokPageIndicator(currentPage: 1, pageCount: 5)
                    .disabled(true)
            }
        }
    }

    private var toastSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Toast Banner (RagnarokToastBanner)")
                    .font(metrics.font.sectionHeader)
                    .foregroundStyle(.ragnarokTextAccent)

                Spacer()

                Button("Show Toast") {
                    isToastPresented = true
                }
                .buttonStyle(.ragnarokCompact)
            }

            VStack(alignment: .leading, spacing: 8) {
                RagnarokToastBanner(
                    "Connected to Prontera",
                    message: "Latency 18 ms",
                    tone: .blue,
                    onDismiss: {}
                )

                RagnarokToastBanner("Settings saved.", tone: .green)

                RagnarokToastBanner(
                    "Weight Over 50%",
                    message: "HP and SP natural recovery paused.",
                    tone: .yellow
                )

                RagnarokToastBanner(
                    "Connection Lost",
                    message: "Unable to reach the map server.",
                    tone: .red,
                    onDismiss: {}
                )
            }
        }
    }

    private var emptyStateSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Empty State (RagnarokEmptyState)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            RagnarokEmptyState(
                "No Items Found",
                description: "Try adjusting your search filter or check another storage tab."
            ) {
                Button("Reset Filter") {}
            }
            .background(.ragnarokSurfaceSubtle)
            .overlay {
                Rectangle()
                    .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
            }
        }
    }

    private var scrollIndicatorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Scroll Indicator (RagnarokScrollIndicator)")
                .font(metrics.font.sectionHeader)
                .foregroundStyle(.ragnarokTextAccent)

            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(1...16, id: \.self) { index in
                        HStack {
                            Text("Prontera Field \(index)")
                                .font(metrics.font.body)
                                .foregroundStyle(.ragnarokTextPrimary)
                            Spacer()
                            Text("Lv.\(index * 5)")
                                .font(metrics.font.numeric)
                                .foregroundStyle(.ragnarokTextSecondary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                    }
                }
                .padding(.vertical, 4)
            }
            .ragnarokScrollIndicator(.vertical)
            .frame(height: 110)
            .background(.ragnarokSurface)
            .overlay {
                Rectangle()
                    .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
            }

            RagnarokScrollIndicator(axis: .horizontal, progress: 0.35, visibleRatio: 0.3)
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }
}

#Preview("Indicators — Regular") {
    RagnarokIndicatorsGallery()
        .controlSize(.regular)
        .frame(width: 460, height: 560)
}

#Preview("Indicators — Large") {
    RagnarokIndicatorsGallery()
        .controlSize(.large)
        .frame(width: 460, height: 560)
}
