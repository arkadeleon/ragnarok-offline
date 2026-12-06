//
//  TileShaders.metal
//  RagnarokGame
//
//  Created by Leon Li on 2026/3/23.
//

#include <metal_stdlib>
using namespace metal;

struct TileVertex {
    float3 position;
};

struct TileVertexUniforms {
    float4x4 modelMatrix;
    float4x4 viewMatrix;
    float4x4 projectionMatrix;
};

struct TileFragmentUniforms {
    float4 color;
    int fogUse;
    float fogNear;
    float fogFar;
    float3 fogColor;
};

typedef struct {
    float4 position [[position]];
    float3 viewPosition;
} RasterizerData;

vertex RasterizerData
tileVertexShader(const device TileVertex *vertices [[buffer(0)]],
                 unsigned int vertexIndex [[vertex_id]],
                 constant TileVertexUniforms &uniforms [[buffer(1)]])
{
    TileVertex in = vertices[vertexIndex];

    float4 viewPosition = uniforms.viewMatrix * uniforms.modelMatrix * float4(in.position, 1.0);

    RasterizerData out;
    out.position = uniforms.projectionMatrix * viewPosition;
    out.viewPosition = viewPosition.xyz;
    return out;
}

fragment float4
tileFragmentShader(RasterizerData in [[stage_in]],
                   constant TileFragmentUniforms &uniforms [[buffer(0)]])
{
    float4 color = uniforms.color;

    if (uniforms.fogUse) {
        float fogDistance = length(in.viewPosition);
        float fogAmount = saturate((fogDistance - uniforms.fogNear) / max(uniforms.fogFar - uniforms.fogNear, 0.0001));
        color.rgb = mix(color.rgb, uniforms.fogColor, fogAmount);
    }

    return color;
}
