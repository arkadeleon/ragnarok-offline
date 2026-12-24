//
//  RSMModelShaders.metal
//  RagnarokWorld
//
//  Created by Leon Li on 2020/6/9.
//

#include <metal_stdlib>
using namespace metal;

struct RSMModelVertex {
    float3 position;
    float3 normal;
    float2 textureCoordinate;
    float alpha;
    float shadeFactor;
};

struct RSMModelVertexUniforms {
    float4x4 modelMatrix;
    float4x4 viewMatrix;
    float4x4 projectionMatrix;

    float3 lightDirection;
    float3 lightAmbient;
    float3 lightDiffuse;
    float3 weatherLightColor;

    int shadeType;
};

struct RSMModelInstanceUniforms {
    float4x4 modelMatrix;
    float3x3 normalMatrix;
    float4 tintColor;
};

struct RSMModelFragmentUniforms {
    int fogUse;
    float fogNear;
    float fogFar;
    float3 fogColor;
};

struct RSMModelBoneUniforms {
    float4x4 boneMatrix;
    float3x3 boneNormalMatrix;
};

struct RSMModelTextureTransformUniforms {
    float2 offset;
    float2 scale;
    float rotation;
    float padding;
};

struct RSMModelRasterizerData {
    float4 position [[position]];
    float2 textureCoordinate;
    float3 color;
    float alpha;
    float3 viewPosition;
};

vertex RSMModelRasterizerData
rsmModelVertexShader(const device RSMModelVertex *vertices [[buffer(0)]],
                     unsigned int vertexIndex [[vertex_id]],
                     constant RSMModelVertexUniforms &uniforms [[buffer(1)]],
                     const device RSMModelInstanceUniforms *instances [[buffer(2)]],
                     unsigned int instanceIndex [[instance_id]],
                     constant RSMModelBoneUniforms &bone [[buffer(3)]],
                     constant RSMModelTextureTransformUniforms &textureTransform [[buffer(4)]])
{
    RSMModelVertex in = vertices[vertexIndex];
    RSMModelInstanceUniforms instance = instances[instanceIndex];

    float3 light;
    if (uniforms.shadeType == 0) {
        light = float3(1.0);
    } else {
        float3x3 modelRotation = float3x3(uniforms.modelMatrix[0].xyz,
                                          uniforms.modelMatrix[1].xyz,
                                          uniforms.modelMatrix[2].xyz);
        float3 worldNormal = normalize(modelRotation * instance.normalMatrix * bone.boneNormalMatrix * in.normal);
        float ndotl = max(dot(worldNormal, normalize(uniforms.lightDirection)), 0.0);
        light = min(ndotl * uniforms.lightDiffuse + uniforms.lightAmbient, float3(1.0)) * in.shadeFactor;
    }

    float4 viewPosition = uniforms.viewMatrix * uniforms.modelMatrix * instance.modelMatrix * bone.boneMatrix * float4(in.position, 1.0);

    float2 centeredUV = in.textureCoordinate - 0.5;
    float c = cos(textureTransform.rotation);
    float s = sin(textureTransform.rotation);
    float2 rotatedUV = float2(
        c * centeredUV.x - s * centeredUV.y,
        s * centeredUV.x + c * centeredUV.y
    );

    RSMModelRasterizerData out;
    out.position = uniforms.projectionMatrix * viewPosition;
    out.textureCoordinate = rotatedUV * textureTransform.scale + 0.5 + textureTransform.offset;
    out.color = light * uniforms.weatherLightColor * instance.tintColor.rgb;
    out.alpha = in.alpha * instance.tintColor.a;
    out.viewPosition = viewPosition.xyz;
    return out;
}

fragment float4
rsmModelFragmentShader(RSMModelRasterizerData in [[stage_in]],
                       constant RSMModelFragmentUniforms &uniforms [[buffer(0)]],
                       texture2d<float> colorTexture [[texture(0)]])
{
    constexpr sampler textureSampler(mag_filter::linear, min_filter::linear, mip_filter::linear, address::repeat);
    float4 color = colorTexture.sample(textureSampler, in.textureCoordinate);

    if (color.a == 0.0) {
        discard_fragment();
    }

    color.rgb /= color.a;
    color.rgb = clamp(color.rgb * in.color, 0.0, 1.0);
    color.a *= in.alpha;

    if (uniforms.fogUse) {
        float fogDistance = length(in.viewPosition);
        float fogAmount = saturate((fogDistance - uniforms.fogNear) / max(uniforms.fogFar - uniforms.fogNear, 0.0001));
        color.rgb = mix(color.rgb, uniforms.fogColor, fogAmount);
    }

    return color;
}
