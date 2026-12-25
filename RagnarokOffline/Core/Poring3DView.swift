//
//  Poring3DView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/22.
//

import SwiftUI

struct Poring3DView: View {
    var isScrolling = false

    @Environment(\.scenePhase) private var scenePhase

    @State private var scrollStartDate: Date = .now
    @State private var hopStartDate: Date?
    @State private var hopTask: Task<Void, Never>?
    @State private var shaderTimeOffset: TimeInterval = 0
    @State private var animationStartDate: Date?
    @State private var tiltX: CGFloat = 0
    @State private var tiltY: CGFloat = 0

    private let animator = PoringActAnimator()

    var body: some View {
        TimelineView(.animation(paused: !isAnimating)) { timeline in
            let pose = currentPose(at: timeline.date)
            let shaderTime = currentShaderTime(at: timeline.date)
            let shadowOpacity = 0.34 * pose.shadowScale

            ZStack {
                Ellipse()
                    .fill(Color(red: 0.97, green: 0.45, blue: 0.62).opacity(shadowOpacity))
                    .frame(width: iconSize * 0.62 * pose.shadowScale, height: iconSize * 0.16 * pose.shadowScale)
                    .blur(radius: 3)
                    .offset(y: iconSize * 0.40)

                Poring25DSurface(
                    size: iconSize,
                    time: shaderTime,
                    tiltX: tiltX,
                    tiltY: tiltY
                )
                .scaleEffect(
                    x: pose.scaleX,
                    y: pose.scaleY,
                    anchor: .bottom
                )
                .rotation3DEffect(
                    .degrees(Double(tiltX) * 14),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.6
                )
                .rotation3DEffect(
                    .degrees(Double(tiltY) * 14),
                    axis: (x: 1, y: 0, z: 0),
                    perspective: 0.6
                )
                .offset(y: pose.offsetY * iconSize)
            }
            .animation(.easeOut(duration: 0.16), value: isScrolling)
        }
        .frame(width: iconSize, height: iconSize)
        .contentShape(Circle())
        .onChange(of: isScrolling) { _, scrolling in
            if scrolling {
                scrollStartDate = Date.now
            }
        }
        .onChange(of: isAnimating) { _, animating in
            if animating {
                animationStartDate = Date.now
            } else if let startDate = animationStartDate {
                shaderTimeOffset += max(0, Date.now.timeIntervalSince(startDate))
                animationStartDate = nil
            }
        }
        .onTapGesture {
            triggerHop()
        }
        #if os(macOS)
        .onContinuousHover { phase in
            switch phase {
            case .active(let location):
                let half = iconSize / 2
                tiltX = max(-1, min(1, (location.x - half) / half))
                tiltY = max(-1, min(1, -(location.y - half) / half))
            case .ended:
                withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                    tiltX = 0
                    tiltY = 0
                }
            }
        }
        #endif
        .onDisappear {
            hopTask?.cancel()
            hopTask = nil
        }
        .accessibilityHidden(true)
    }

    private var iconSize: CGFloat {
        #if os(macOS)
        32
        #else
        40
        #endif
    }

    private var isAnimating: Bool {
        scenePhase == .active && (isScrolling || hopStartDate != nil)
    }

    private func currentPose(at date: Date) -> PoringPose {
        if let hopStartDate {
            let dt = date.timeIntervalSince(hopStartDate)
            if dt >= 0, dt < animator.hopDuration {
                return animator.hopPose(at: dt)
            }
        }

        if isScrolling {
            let dt = max(0, date.timeIntervalSince(scrollStartDate))
            return animator.idlePose(at: dt)
        }

        return animator.restPose
    }

    private func currentShaderTime(at date: Date) -> TimeInterval {
        if isAnimating, let animationStartDate {
            return shaderTimeOffset + max(0, date.timeIntervalSince(animationStartDate))
        }
        return shaderTimeOffset
    }

    private func triggerHop() {
        let now = Date.now
        hopStartDate = now
        hopTask?.cancel()
        hopTask = Task {
            try? await Task.sleep(for: .seconds(animator.hopDuration))
            guard !Task.isCancelled else {
                return
            }
            if hopStartDate == now {
                if isScrolling {
                    scrollStartDate = Date.now
                }
                hopStartDate = nil
            }
        }
    }
}

private struct PoringPose {
    var scaleX: CGFloat
    var scaleY: CGFloat
    var offsetY: CGFloat
    var shadowScale: CGFloat

    func interpolated(to next: PoringPose, t: CGFloat) -> PoringPose {
        let s = t * t * (3 - 2 * t)
        return PoringPose(
            scaleX: scaleX + (next.scaleX - scaleX) * s,
            scaleY: scaleY + (next.scaleY - scaleY) * s,
            offsetY: offsetY + (next.offsetY - offsetY) * s,
            shadowScale: shadowScale + (next.shadowScale - shadowScale) * s
        )
    }
}

/// Keyframe curves derived from `data\sprite\몬스터\poring.act` & `poring.spr`:
/// - Action 0 (Idle, 4 frames): 37x36 -> 39x37 -> 41x39 -> 39x33 (y: -12, -11, -11, -9)
/// - Action 8 (Hop, 10 frames): squash 39x30/41x30 -> launch 35x31 -> apex 34x34 (y: -24) -> land 37x31
private struct PoringActAnimator {
    let idleCycleDuration: TimeInterval = 0.56
    let hopDuration: TimeInterval = 0.62

    let restPose = PoringPose(scaleX: 1.00, scaleY: 1.00, offsetY: 0.000, shadowScale: 1.00)

    // Action 0: 4-frame idle jiggle (played while Sidebar is scrolling)
    private let idleFrames: [PoringPose] = [
        PoringPose(scaleX: 1.00, scaleY: 1.00, offsetY: 0.000, shadowScale: 1.00),
        PoringPose(scaleX: 1.05, scaleY: 1.02, offsetY: 0.008, shadowScale: 1.04),
        PoringPose(scaleX: 1.10, scaleY: 1.06, offsetY: 0.008, shadowScale: 1.08),
        PoringPose(scaleX: 1.06, scaleY: 0.91, offsetY: 0.025, shadowScale: 1.06),
    ]

    // Action 8: 11-keyframe classic Poring hop (played on tap)
    private let hopFrames: [PoringPose] = [
        PoringPose(scaleX: 1.00, scaleY: 1.00, offsetY:  0.000, shadowScale: 1.00), // F0: 37x31, y=-12
        PoringPose(scaleX: 1.05, scaleY: 0.94, offsetY:  0.015, shadowScale: 1.05), // F2: 39x30, y=-12
        PoringPose(scaleX: 1.13, scaleY: 0.87, offsetY:  0.032, shadowScale: 1.12), // F3: 41x30, y=-12 (deepest squash)
        PoringPose(scaleX: 1.06, scaleY: 0.96, offsetY: -0.055, shadowScale: 0.92), // F4: 41x30, y=-16 (push off)
        PoringPose(scaleX: 0.94, scaleY: 1.07, offsetY: -0.115, shadowScale: 0.78), // F5: 35x31, y=-20 (stretch up)
        PoringPose(scaleX: 0.91, scaleY: 1.11, offsetY: -0.175, shadowScale: 0.66), // F6: 34x34, y=-24 (apex)
        PoringPose(scaleX: 0.92, scaleY: 1.09, offsetY: -0.170, shadowScale: 0.68), // F7: 34x34, y=-24 (hang time)
        PoringPose(scaleX: 0.98, scaleY: 1.02, offsetY: -0.125, shadowScale: 0.76), // F8: 37x31, y=-22 (descend)
        PoringPose(scaleX: 1.02, scaleY: 0.97, offsetY: -0.060, shadowScale: 0.88), // F9: 37x31, y=-19 (approaching ground)
        PoringPose(scaleX: 1.10, scaleY: 0.90, offsetY:  0.024, shadowScale: 1.08), // landing squash settle
        PoringPose(scaleX: 1.00, scaleY: 1.00, offsetY:  0.000, shadowScale: 1.00), // recover
    ]

    func idlePose(at elapsed: TimeInterval) -> PoringPose {
        let progress = (elapsed / idleCycleDuration).truncatingRemainder(dividingBy: 1.0)
        return sample(frames: idleFrames, progress: progress, loops: true)
    }

    func hopPose(at elapsed: TimeInterval) -> PoringPose {
        sample(frames: hopFrames, progress: elapsed / hopDuration, loops: false)
    }

    private func sample(frames: [PoringPose], progress: Double, loops: Bool) -> PoringPose {
        let clamped = max(0, min(1, progress))
        if loops {
            let scaled = clamped * Double(frames.count)
            let index = Int(scaled) % frames.count
            let nextIndex = (index + 1) % frames.count
            let fraction = CGFloat(scaled - floor(scaled))
            return frames[index].interpolated(to: frames[nextIndex], t: fraction)
        } else {
            let maxIndex = frames.count - 1
            let scaled = clamped * Double(maxIndex)
            let index = min(Int(scaled), maxIndex)
            let nextIndex = min(index + 1, maxIndex)
            let fraction = CGFloat(scaled - floor(scaled))
            return frames[index].interpolated(to: frames[nextIndex], t: fraction)
        }
    }
}

private struct Poring25DSurface: View, Animatable {
    var size: CGFloat
    var time: TimeInterval
    var tiltX: CGFloat
    var tiltY: CGFloat

    nonisolated var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get {
            AnimatablePair(tiltX, tiltY)
        }
        set {
            tiltX = newValue.first
            tiltY = newValue.second
        }
    }

    var body: some View {
        Image("PoringIcon")
            .resizable()
            .scaledToFit()
            .layerEffect(
                ShaderLibrary.poring25D(
                    .float2(Float(size), Float(size)),
                    .float(Float(time)),
                    .float2(Float(tiltX), Float(tiltY))
                ),
                maxSampleOffset: CGSize(width: 8, height: 8)
            )
    }
}

#Preview {
    Poring3DView()
        .padding(40)
}
