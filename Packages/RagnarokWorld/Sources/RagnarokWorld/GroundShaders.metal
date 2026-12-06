//
//  GroundShaders.metal
//  RagnarokWorld
//
//  Created by Leon Li on 2020/6/23.
//

#include <metal_stdlib>
using namespace metal;

struct GroundVertex {
    float3 position;
    float3 normal;
    float2 textureCoordinate;
    float2 lightmapCoordinate;
    float3 color;
};

struct GroundVertexUniforms {
    float4x4 modelMatrix;
    float4x4 viewMatrix;
    float4x4 projectionMatrix;

    float3 lightDirection;
    float3 lightAmbient;
    float3 lightDiffuse;
    float3 weatherLightColor;
};

struct GroundFragmentUniforms {
    int lightMapUse;

    int fogUse;
    float fogNear;
    float fogFar;
    float3 fogColor;
};

struct GroundRasterizerData {
    float4 position [[position]];
    float2 textureCoordinate;
    float2 lightmapCoordinate;
    float3 color;
    float3 viewPosition;
};

vertex GroundRasterizerData
groundVertexShader(const device GroundVertex *vertices [[buffer(0)]],
                   unsigned int vertexIndex [[vertex_id]],
                   constant GroundVertexUniforms &uniforms [[buffer(1)]])
{
    GroundVertex in = vertices[vertexIndex];
    float3x3 modelRotation = float3x3(uniforms.modelMatrix[0].xyz,
                                      uniforms.modelMatrix[1].xyz,
                                      uniforms.modelMatrix[2].xyz);
    float3 worldNormal = normalize(modelRotation * in.normal);
    float ndotl = max(dot(worldNormal, normalize(uniforms.lightDirection)), 0.0);
    float3 light = min(ndotl * uniforms.lightDiffuse + uniforms.lightAmbient, float3(1.0));

    float4 viewPosition = uniforms.viewMatrix * uniforms.modelMatrix * float4(in.position, 1.0);

    GroundRasterizerData out;
    out.position = uniforms.projectionMatrix * viewPosition;
    out.textureCoordinate = in.textureCoordinate;
    out.lightmapCoordinate = in.lightmapCoordinate;
    out.color = light * in.color * uniforms.weatherLightColor;
    out.viewPosition = viewPosition.xyz;
    return out;
}

fragment float4
groundFragmentShader(GroundRasterizerData in [[stage_in]],
                     constant GroundFragmentUniforms &uniforms [[buffer(0)]],
                     texture2d<float> colorTexture [[texture(0)]],
                     texture2d<float> lightmap [[texture(1)]])
{
    constexpr sampler textureSampler(mag_filter::linear, min_filter::linear, mip_filter::linear);
    float4 texture = colorTexture.sample(textureSampler, in.textureCoordinate);

    if (texture.a == 0.0) {
        discard_fragment();
    }

    texture.rgb /= texture.a;

    float3 rgb = texture.rgb * in.color;

    if (uniforms.lightMapUse) {
        float4 lightmapColor = lightmap.sample(textureSampler, in.lightmapCoordinate);
        rgb = rgb * lightmapColor.a + clamp(lightmapColor.rgb, 0.0, 1.0);
    }

    rgb = clamp(rgb, 0.0, 1.0);

    if (uniforms.fogUse) {
        float fogDistance = length(in.viewPosition);
        float fogAmount = saturate((fogDistance - uniforms.fogNear) / max(uniforms.fogFar - uniforms.fogNear, 0.0001));
        rgb = mix(rgb, uniforms.fogColor, fogAmount);
    }

    return float4(rgb, texture.a);
}
