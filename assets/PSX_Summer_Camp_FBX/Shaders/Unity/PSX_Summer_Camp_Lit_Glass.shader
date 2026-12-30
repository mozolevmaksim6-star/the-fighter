// PS1-style glass: the same vertex snapping and texture warp as PSX Lit, blended.
// Universal Render Pipeline (first part) and Built-in pipeline (second part); Unity picks the right one.
Shader "PSX_Summer_Camp/PSX Glass"
{
    Properties
    {
        [MainTexture] _BaseMap ("Texture (point filter)", 2D) = "white" {}
        [MainColor] _BaseColor ("Tint", Color) = (1, 1, 1, 1)
        _Opacity ("Opacity", Range(0, 1)) = 0.45
        _SnapX ("Snap width", Float) = 320
        _SnapY ("Snap height", Float) = 240
        _Affine ("Texture warp", Range(0, 1)) = 0.5
    }

    SubShader
    {
        PackageRequirements { "com.unity.render-pipelines.universal" }
        Tags { "RenderPipeline" = "UniversalPipeline" "RenderType" = "Transparent" "Queue" = "Transparent" }
        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off

        Pass
        {
            Name "Forward"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_fog
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _FORWARD_PLUS _CLUSTER_LIGHT_LOOP
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);
            CBUFFER_START(UnityPerMaterial)
                float4 _BaseMap_ST;
                half4 _BaseColor;
                float _SnapX, _SnapY;
                half _Affine, _Opacity;
            CBUFFER_END

            struct Attributes { float4 positionOS : POSITION; float3 normalOS : NORMAL; float2 uv : TEXCOORD0; UNITY_VERTEX_INPUT_INSTANCE_ID };
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 warped : TEXCOORD1;
                float3 positionWS : TEXCOORD2;
                half3 normalWS : TEXCOORD3;
                half fog : TEXCOORD4;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            // Moves a vertex to the nearest point of a coarse screen grid. It slides along its own face on the way,
            // so papers, labels and stains stay in front of what they lie on.
            float4 SnapToGrid(float3 positionWS, float3 normalWS)
            {
                float3 view = TransformWorldToView(positionWS);
                float4 c = mul(UNITY_MATRIX_P, float4(view, 1));
                if (c.w > 0.05 && _SnapX > 1)
                {
                    float2 grid = float2(_SnapX, _SnapY);
                    float2 ndc = c.xy / c.w;
                    float2 snapped = (floor((ndc * 0.5 + 0.5) * grid + 0.5) / grid) * 2.0 - 1.0;
                    float3 moved = view;
                    moved.xy += (snapped - ndc) * c.w / float2(UNITY_MATRIX_P._m00, UNITY_MATRIX_P._m11);
                    float3 n = mul((float3x3)UNITY_MATRIX_V, normalWS);
                    float along = dot(n, moved);
                    if (UNITY_MATRIX_P._m33 < 0.5 && abs(along) > 0.0001) moved *= clamp(dot(n, view) / along, 0.9, 1.1);
                    c = mul(UNITY_MATRIX_P, float4(moved, 1));
                }
                return c;
            }

            Varyings Vert(Attributes v)
            {
                Varyings o = (Varyings)0;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                o.positionWS = TransformObjectToWorld(v.positionOS.xyz);
                o.normalWS = TransformObjectToWorldNormal(v.normalOS);
                float4 c = SnapToGrid(o.positionWS, o.normalWS);
                o.positionCS = c;
                o.uv = TRANSFORM_TEX(v.uv, _BaseMap);
                float w = max(c.w, 0.05);
                o.warped = float3(o.uv * w, w);
                o.fog = ComputeFogFactor(c.z);
                return o;
            }

            half3 Lambert(Light l, half3 n) { return l.color * (l.distanceAttenuation * saturate(dot(n, l.direction))); }

            half4 Frag(Varyings i) : SV_Target
            {
                half4 c = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, lerp(i.uv, i.warped.xy / i.warped.z, _Affine)) * _BaseColor;
                InputData inputData = (InputData)0;
                inputData.positionWS = i.positionWS;
                inputData.normalWS = normalize(i.normalWS);
                inputData.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(i.positionCS);
                half3 n = inputData.normalWS;
                half3 light = SampleSH(n) + Lambert(GetMainLight(), n);
                #if defined(_ADDITIONAL_LIGHTS) || defined(_ADDITIONAL_LIGHTS_VERTEX) || defined(_FORWARD_PLUS) || defined(_CLUSTER_LIGHT_LOOP)
                uint pixelLightCount = GetAdditionalLightsCount();
                LIGHT_LOOP_BEGIN(pixelLightCount)
                    light += Lambert(GetAdditionalLight(lightIndex, i.positionWS, half4(1, 1, 1, 1)), n);
                LIGHT_LOOP_END
                #endif
                return half4(MixFog(c.rgb * light, i.fog), c.a * _Opacity);
            }
            ENDHLSL
        }
    }

    SubShader
    {
        Tags { "RenderType" = "Transparent" "Queue" = "Transparent" }

        CGPROGRAM
        #pragma surface surf Lambert vertex:vert alpha:fade
        #pragma target 3.0

        sampler2D _BaseMap;
        float4 _BaseMap_ST;
        fixed4 _BaseColor;
        float _SnapX, _SnapY;
        half _Affine, _Opacity;

        struct Input
        {
            float2 plain;
            float3 warped;
        };

        void vert(inout appdata_full v, out Input o)
        {
            UNITY_INITIALIZE_OUTPUT(Input, o);
            float4 view = mul(UNITY_MATRIX_MV, float4(v.vertex.xyz, 1));
            float4 c = mul(UNITY_MATRIX_P, view);
            if (c.w > 0.05 && _SnapX > 1)
            {
                float2 grid = float2(_SnapX, _SnapY);
                float2 ndc = c.xy / c.w;
                float2 moved = (floor((ndc * 0.5 + 0.5) * grid + 0.5) / grid) * 2.0 - 1.0;
                float3 n = mul((float3x3)UNITY_MATRIX_IT_MV, v.normal);
                float before = dot(n, view.xyz);
                view.xy += (moved - ndc) * c.w / float2(UNITY_MATRIX_P._m00, UNITY_MATRIX_P._m11);
                float along = dot(n, view.xyz);
                if (UNITY_MATRIX_P._m33 < 0.5 && abs(along) > 0.0001) view.xyz *= clamp(before / along, 0.9, 1.1);
                v.vertex = mul(unity_WorldToObject, mul(UNITY_MATRIX_I_V, view));
                c = mul(UNITY_MATRIX_P, view);
            }
            float w = max(c.w, 0.05);
            o.plain = TRANSFORM_TEX(v.texcoord.xy, _BaseMap);
            o.warped = float3(o.plain * w, w);
        }

        void surf(Input i, inout SurfaceOutput o)
        {
            fixed4 c = tex2D(_BaseMap, lerp(i.plain, i.warped.xy / i.warped.z, _Affine)) * _BaseColor;
            o.Albedo = c.rgb;
            o.Alpha = c.a * _Opacity;
        }
        ENDCG
    }
    FallBack "Transparent/Diffuse"
}
