//
//  TargetSelectorShaders.metal
//  RagnarokGame
//
//  Created by Leon Li on 2026/10/13.
//

#include <metal_stdlib>
using namespace metal;

struct TargetSelectorVertex {
    float2 position;                    // in pixels, 32 = 1 world unit, x right and y up on screen
    float4 color;
};

struct TargetSelectorVertexUniforms {
    float4x4 modelMatrix;
    float4x4 viewMatrix;
    float4x4 projectionMatrix;
    float3 worldPosition;               // Y-up world position of the target's anchor
    float2 offset;                      // in pixels, added to every vertex
};

typedef struct {
    float4 position [[position]];
    float4 color;
} RasterizerData;

vertex RasterizerData
targetSelectorVertexShader(const device TargetSelectorVertex *vertices [[buffer(0)]],
                           unsigned int vertexIndex [[vertex_id]],
                           constant TargetSelectorVertexUniforms &uniforms [[buffer(1)]])
{
    TargetSelectorVertex in = vertices[vertexIndex];

    float3 cameraRight = float3(uniforms.viewMatrix[0][0], uniforms.viewMatrix[1][0], uniforms.viewMatrix[2][0]);
    float3 cameraUp    = float3(uniforms.viewMatrix[0][1], uniforms.viewMatrix[1][1], uniforms.viewMatrix[2][1]);

    float3 anchor = (uniforms.modelMatrix * float4(uniforms.worldPosition, 1.0)).xyz;

    // The marker always faces the camera, like a sprite.
    float2 position = (in.position + uniforms.offset) / 32.0;
    float3 worldPosition = anchor + cameraRight * position.x + cameraUp * position.y;

    RasterizerData out;
    out.position = uniforms.projectionMatrix * uniforms.viewMatrix * float4(worldPosition, 1.0);
    out.color = in.color;
    return out;
}

fragment float4
targetSelectorFragmentShader(RasterizerData in [[stage_in]])
{
    return in.color;
}
