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
};

struct RSMModelVertexUniforms {
    float4x4 modelMatrix;
    float4x4 viewMatrix;
    float4x4 projectionMatrix;

    float3 lightDirection;
    float3 lightAmbient;
    float3 lightDiffuse;

    int shadeType;
};

struct RSMModelInstanceUniforms {
    float4x4 modelMatrix;
    float3x3 normalMatrix;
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

typedef struct {
    float4 position [[position]];
    float2 textureCoordinate;
    float3 lightColor;
    float alpha;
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
rsmModelVertexShader(const device RSMModelVertex *vertices [[buffer(0)]],
                     unsigned int vertexIndex [[vertex_id]],
                     constant RSMModelVertexUniforms &uniforms [[buffer(1)]],
                     const device RSMModelInstanceUniforms *instances [[buffer(2)]],
                     unsigned int instanceIndex [[instance_id]],
                     constant RSMModelBoneUniforms &bone [[buffer(3)]])
{
    RSMModelVertex in = vertices[vertexIndex];
    RSMModelInstanceUniforms instance = instances[instanceIndex];
    float3x3 modelRotation = float3x3(uniforms.modelMatrix[0].xyz,
                                      uniforms.modelMatrix[1].xyz,
                                      uniforms.modelMatrix[2].xyz);
    float3 worldNormal = normalize(modelRotation * instance.normalMatrix * bone.boneNormalMatrix * in.normal);
    float3 lightDirection = normalize(uniforms.lightDirection);
    float dotProduct = dot(worldNormal, lightDirection);

    float4 viewPosition = uniforms.viewMatrix * uniforms.modelMatrix * instance.modelMatrix * bone.boneMatrix * float4(in.position, 1.0);

    RasterizerData out;
    out.position = uniforms.projectionMatrix * viewPosition;
    out.textureCoordinate = in.textureCoordinate;
    if (uniforms.shadeType == 0) {
        out.lightColor = lightMaxColor(uniforms.lightAmbient, uniforms.lightDiffuse);
    } else {
        out.lightColor = lightColor(dotProduct, uniforms.lightAmbient, uniforms.lightDiffuse);
    }
    out.alpha = in.alpha;
    out.fogDepth = -viewPosition.z;
    return out;
}

fragment float4
rsmModelFragmentShader(RasterizerData in [[stage_in]],
                       constant RSMModelFragmentUniforms &uniforms [[buffer(0)]],
                       texture2d<float> colorTexture [[texture(0)]])
{
    constexpr sampler textureSampler(mag_filter::linear, min_filter::linear, mip_filter::linear);
    float4 color = colorTexture.sample(textureSampler, in.textureCoordinate);

    if (color.a == 0.0) {
        discard_fragment();
    }

    color.rgb /= color.a;

    color.rgb *= in.lightColor;
    color.a *= in.alpha;

    if (uniforms.fogUse) {
        float fogAmount = smoothstep(uniforms.fogNear, uniforms.fogFar, in.fogDepth);
        color.rgb = mix(color.rgb, uniforms.fogColor, fogAmount);
    }

    return color;
}
