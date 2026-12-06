//
//  WaterShaders.metal
//  RagnarokWorld
//
//  Created by Leon Li on 2020/6/28.
//

#include <metal_stdlib>
using namespace metal;

struct WaterVertex {
    float3 position;
    float2 textureCoordinate;
    float waveIndex;
};

struct WaterVertexUniforms {
    float4x4 modelMatrix;
    float4x4 viewMatrix;
    float4x4 projectionMatrix;

    float waveHeight;
    float wavePitch;
    float wavePhase;
};

struct WaterFragmentUniforms {
    float3 tintColor;
    float opacity;

    int fogUse;
    float fogNear;
    float fogFar;
    float3 fogColor;
};

struct WaterRasterizerData {
    float4 position [[position]];
    float2 textureCoordinate;
    float3 viewPosition;
};

vertex WaterRasterizerData
waterVertexShader(const device WaterVertex *vertices [[buffer(0)]],
                  unsigned int vertexIndex [[vertex_id]],
                  constant WaterVertexUniforms &uniforms [[buffer(1)]])
{
    WaterVertex in = vertices[vertexIndex];
    float angle = (in.waveIndex * uniforms.wavePitch + uniforms.wavePhase) * (M_PI_F / 180.0);
    float height = sin(angle) * uniforms.waveHeight;

    float4 viewPosition = uniforms.viewMatrix * uniforms.modelMatrix * float4(in.position.x, in.position.y - height, in.position.z, 1.0);

    WaterRasterizerData out;
    out.position = uniforms.projectionMatrix * viewPosition;
    out.textureCoordinate = in.textureCoordinate;
    out.viewPosition = viewPosition.xyz;
    return out;
}

fragment float4
waterFragmentShader(WaterRasterizerData in [[stage_in]],
                    constant WaterFragmentUniforms &uniforms [[buffer(0)]],
                    texture2d<float> colorTexture [[texture(0)]])
{
    constexpr sampler textureSampler(mag_filter::linear, min_filter::linear, mip_filter::linear);
    float3 rgb = colorTexture.sample(textureSampler, in.textureCoordinate).rgb * uniforms.tintColor;

    if (uniforms.fogUse) {
        float fogDistance = length(in.viewPosition);
        float fogAmount = saturate((fogDistance - uniforms.fogNear) / max(uniforms.fogFar - uniforms.fogNear, 0.0001));
        rgb = mix(rgb, uniforms.fogColor, fogAmount);
    }

    return float4(rgb, uniforms.opacity);
}
