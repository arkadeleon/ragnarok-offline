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
};

struct GroundFragmentUniforms {
    int lightMapUse;

    int fogUse;
    float fogNear;
    float fogFar;
    float3 fogColor;
};

typedef struct {
    float4 position [[position]];
    float2 textureCoordinate;
    float2 lightmapCoordinate;
    float3 color;
    float3 lightColor;
    float fogDepth;
} RasterizerData;

inline float3 lightMaxColor(float3 lightAmbient, float3 lightDiffuse) {
    float3 maxLight = max(lightDiffuse, lightAmbient);
    float3 minLight = min(lightDiffuse, lightAmbient);
    return min(maxLight + (1.0 - maxLight) * minLight, 1.0);
}

inline float3 lightColor(float dotProduct, float3 lightAmbient, float3 lightDiffuse) {
    float NL = clamp(dotProduct, 0.0, 1.0);
    float3 ambientFactor = (1.0 - lightAmbient) * lightAmbient;
    float3 ambient = lightAmbient - ambientFactor + ambientFactor * lightDiffuse;
    float3 diffuseFactor = (1.0 - lightDiffuse) * lightDiffuse;
    float3 diffuse = lightDiffuse - diffuseFactor + diffuseFactor * lightAmbient;
    float3 lightColor = min(NL * diffuse + ambient, 1.0);
    return clamp(min(lightColor, lightMaxColor(lightAmbient, lightDiffuse)), 0.0, 1.0);
}

vertex RasterizerData
groundVertexShader(const device GroundVertex *vertices [[buffer(0)]],
                   unsigned int vertexIndex [[vertex_id]],
                   constant GroundVertexUniforms &uniforms [[buffer(1)]])
{
    GroundVertex in = vertices[vertexIndex];
    float3x3 modelRotation = float3x3(uniforms.modelMatrix[0].xyz,
                                      uniforms.modelMatrix[1].xyz,
                                      uniforms.modelMatrix[2].xyz);
    float3 worldNormal = normalize(modelRotation * in.normal);
    float3 lightDirection = normalize(uniforms.lightDirection);
    float dotProduct = dot(worldNormal, lightDirection);

    float4 viewPosition = uniforms.viewMatrix * uniforms.modelMatrix * float4(in.position, 1.0);

    RasterizerData out;
    out.position = uniforms.projectionMatrix * viewPosition;
    out.textureCoordinate = in.textureCoordinate;
    out.lightmapCoordinate = in.lightmapCoordinate;
    out.color = in.color;
    out.lightColor = lightColor(dotProduct, uniforms.lightAmbient, uniforms.lightDiffuse);
    out.fogDepth = -viewPosition.z;
    return out;
}

fragment float4
groundFragmentShader(RasterizerData in [[stage_in]],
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

    float3 rgb = texture.rgb * in.lightColor * in.color;

    if (uniforms.lightMapUse) {
        float4 lightmapColor = lightmap.sample(textureSampler, in.lightmapCoordinate);
        rgb = rgb * lightmapColor.a + clamp(lightmapColor.rgb, 0.0, 1.0);
    }

    float4 color = float4(clamp(rgb, 0.0, 1.0), texture.a);

    if (uniforms.fogUse) {
        float fogAmount = smoothstep(uniforms.fogNear, uniforms.fogFar, in.fogDepth);
        color.rgb = mix(color.rgb, uniforms.fogColor, fogAmount);
    }

    return color;
}
