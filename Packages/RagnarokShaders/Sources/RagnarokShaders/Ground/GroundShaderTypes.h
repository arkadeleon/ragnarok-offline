//
//  GroundShaderTypes.h
//  RagnarokShaders
//
//  Created by Leon Li on 2020/6/22.
//

#include <simd/simd.h>

#ifdef __METAL_VERSION__
typedef struct {
    vector_float3 position;
    vector_float3 normal;
    vector_float2 textureCoordinate;
    vector_float2 lightmapCoordinate;
    vector_float3 color;
} GroundVertex;
#endif

typedef struct {
    matrix_float4x4 modelMatrix;
    matrix_float4x4 viewMatrix;
    matrix_float4x4 projectionMatrix;

    vector_float3 lightDirection;
    vector_float3 lightAmbient;
    vector_float3 lightDiffuse;
} GroundVertexUniforms;

typedef struct {
    int lightMapUse;

    int fogUse;
    float fogNear;
    float fogFar;
    vector_float3 fogColor;
} GroundFragmentUniforms;
