//
//  ModelShaderTypes.h
//  RagnarokShaders
//
//  Created by Leon Li on 2020/6/9.
//

#include <simd/simd.h>

#ifdef __METAL_VERSION__
typedef struct {
    vector_float3 position;
    vector_float3 normal;
    vector_float2 textureCoordinate;
    float alpha;
} ModelVertex;
#endif

typedef struct {
    matrix_float4x4 modelMatrix;
    matrix_float4x4 viewMatrix;
    matrix_float4x4 projectionMatrix;

    vector_float3 lightDirection;
    vector_float3 lightAmbient;
    vector_float3 lightDiffuse;

    int shadeType;
} ModelVertexUniforms;

typedef struct {
    matrix_float4x4 modelMatrix;
    matrix_float3x3 normalMatrix;
} ModelInstanceUniforms;

typedef struct {
    int fogUse;
    float fogNear;
    float fogFar;
    vector_float3 fogColor;
} ModelFragmentUniforms;

#ifdef __METAL_VERSION__
typedef struct {
    matrix_float4x4 boneMatrix;
    matrix_float3x3 boneNormalMatrix;
} ModelBoneUniforms;
#endif
