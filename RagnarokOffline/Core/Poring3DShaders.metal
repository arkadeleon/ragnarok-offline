//
//  Poring3DShaders.metal
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/22.
//

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

[[ stitchable ]]
half4 poring25D(
    float2 position,
    SwiftUI::Layer layer,
    float2 size,
    float time,
    float2 tilt
) {
    half4 sample = layer.sample(position);
    float alpha = float(sample.a);
    if (alpha <= 0.001) {
        return half4(0.0);
    }

    float3 base = float3(sample.rgb) / max(alpha, 0.001);

    // Estimate 2.5D inflated pillow height and bevel normal from surrounding alpha
    float minDim = max(min(size.x, size.y), 1.0);
    float r1 = minDim * 0.045;
    float r2 = minDim * 0.11;

    float2 grad = float2(0.0);
    float coverage = 0.0;
    const float kStep = 0.78539816339; // pi / 4 (8 directions)

    for (int i = 0; i < 8; i++) {
        float angle = float(i) * kStep;
        float2 dir = float2(cos(angle), sin(angle));

        float a1 = float(layer.sample(position + dir * r1).a);
        float a2 = float(layer.sample(position + dir * r2).a);

        grad += dir * (a1 * 0.65 + a2 * 0.35);
        coverage += a1 * 0.55 + a2 * 0.45;
    }

    coverage /= 8.0;
    grad /= 4.0;

    // Combine edge bevel gradient with a gentle spherical dome over the body
    float2 dome = (position - 0.5 * size) / (minDim * 0.48);
    // Flip Y into +Y-up lighting space
    float3 N = normalize(float3(
        -grad.x * 1.45 + dome.x * 0.55,
        grad.y * 1.45 - dome.y * 0.55,
        1.35
    ));

    float3 V = float3(0.0, 0.0, 1.0);
    float3 L = normalize(float3(
        -0.36 + tilt.x * 0.68 + sin(time * 1.4) * 0.14,
        0.64 + tilt.y * 0.56 + cos(time * 1.1) * 0.09,
        0.88
    ));
    float3 H = normalize(L + V);

    // Preserve crisp dark hand-drawn strokes, eyes, and w-mouth while shading the pink jelly body
    float luma = dot(base, float3(0.299, 0.587, 0.114));
    float isPink = smoothstep(0.16, 0.40, luma);

    // 1. Soft 3D volume shading (bright upper-left, deeper rose lower-right)
    float wrapDiff = clamp((dot(N, L) + 0.55) / 1.55, 0.0, 1.0);
    float3 shadedPink = base * mix(float3(0.84, 0.74, 0.80), float3(1.10, 1.06, 1.07), wrapDiff);

    // 2. Subtle warm translucent bounce near the lower-bevel edge
    float ndv = max(dot(N, V), 0.0);
    float sss = pow(1.0 - ndv, 2.0) * smoothstep(0.0, 0.8, -N.y * 0.5 + 0.5);
    shadedPink += float3(0.22, 0.08, 0.13) * sss;

    float3 lit = mix(base, shadedPink, isPink);

    // 3. Curved wet-jelly specular highlight + subtle clearcoat over strokes
    float specTight = pow(max(dot(N, H), 0.0), 42.0) * 0.58;
    float specSoft = pow(max(dot(N, H), 0.0), 10.0) * 0.14;
    float clearcoatMask = mix(0.22, 1.0, isPink);
    lit += float3(1.0, 0.96, 0.98) * (specTight + specSoft) * clearcoatMask;

    // 4. Delicate glass/jelly rim sheen along the puffed contour
    float rim = pow(1.0 - ndv, 2.6) * smoothstep(0.15, 0.95, coverage);
    lit += float3(1.0, 0.90, 0.95) * rim * 0.30 * isPink;

    float3 premul = clamp(lit, 0.0, 1.0) * alpha;
    return half4(half3(premul), half(alpha));
}
