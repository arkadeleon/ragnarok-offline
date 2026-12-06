//
//  WorldShading.h
//  RagnarokWorld
//
//  Created by Leon Li on 2026/12/5.
//

#ifndef WORLD_SHADING_H
#define WORLD_SHADING_H

#include <metal_stdlib>
using namespace metal;

inline float3 lambertLight(float3 worldNormal, float3 lightDirection, float3 ambient, float3 diffuse) {
    float ndotl = max(dot(normalize(worldNormal), normalize(lightDirection)), 0.0);
    return min(ndotl * diffuse + ambient, float3(1.0));
}

inline float3 applyLinearFog(float3 rgb, float3 viewPosition, float fogNear, float fogFar, float3 fogColor) {
    float distance = length(viewPosition);
    float factor = saturate((distance - fogNear) / max(fogFar - fogNear, 0.0001));
    return mix(rgb, fogColor, factor);
}

#endif
