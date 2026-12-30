// PS1-style material: vertices snap to a coarse screen grid, textures warp, everything is matte.
// Universal Render Pipeline (first part) and Built-in pipeline (second part); Unity picks the right one.
Shader "PSX_Summer_Camp/PSX Lit"
{
    Properties
    {
        [MainTexture] _BaseMap ("Texture (point filter)", 2D) = "white" {}
        [MainColor] _BaseColor ("Tint", Color) = (1, 1, 1, 1)
        _SnapX ("Snap width", Float) = 320
        _SnapY ("Snap height", Float) = 240
        _Affine ("Texture warp", Range(0, 1)) = 0.5
        _Cutoff ("Cut-out (0 = off)", Range(0, 1)) = 0
        _Glow ("Glow", Range(0, 8)) = 0
        [Enum(Off, 0, Back, 2)] _Cull ("Faces", Float) = 2
    }

    // ---------------------------------------------------------------- Universal Render Pipeline
    SubShader
    {
        PackageRequirements { "com.unity.render-pipelines.universal" }
        Tags { "RenderPipeline" = "UniversalPipeline" "RenderType" = "Opaque" "Queue" = "Geometry" }
        Cull [_Cull]

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

        TEXTURE2D(_BaseMap);
        SAMPLER(sampler_BaseMap);
        CBUFFER_START(UnityPerMaterial)
            float4 _BaseMap_ST;
            half4 _BaseColor;
            float _SnapX, _SnapY, _Cull;
            half _Affine, _Cutoff, _Glow;
        CBUFFER_END

        struct Attributes
        {
            float4 positionOS : POSITION;
            float3 normalOS : NORMAL;
            float2 uv : TEXCOORD0;
            UNITY_VERTEX_INPUT_INSTANCE_ID
        };

        struct Varyings
        {
            float4 positionCS : SV_POSITION;
            float2 uv : TEXCOORD0;
            float3 warped : TEXCOORD1;
            float3 positionWS : TEXCOORD2;
            half3 normalWS : TEXCOORD3;
            half fog : TEXCOORD4;
            UNITY_VERTEX_INPUT_INSTANCE_ID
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
            UNITY_TRANSFER_INSTANCE_ID(v, o);
            UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
            o.positionWS = TransformObjectToWorld(v.positionOS.xyz);
            o.normalWS = TransformObjectToWorldNormal(v.normalOS);
            o.positionCS = SnapToGrid(o.positionWS, o.normalWS);
            o.uv = TRANSFORM_TEX(v.uv, _BaseMap);
            float w = max(o.positionCS.w, 0.05);
            o.warped = float3(o.uv * w, w);
            o.fog = ComputeFogFactor(o.positionCS.z);
            return o;
        }

        half4 Sample(Varyings i)
        {
            half4 c = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, lerp(i.uv, i.warped.xy / i.warped.z, _Affine)) * _BaseColor;
            if (_Cutoff > 0.001) clip(c.a - _Cutoff);
            return c;
        }

        half4 DepthFrag(Varyings i) : SV_Target
        {
            UNITY_SETUP_INSTANCE_ID(i);
            Sample(i);
            return 0;
        }

        half4 NormalsFrag(Varyings i) : SV_Target
        {
            UNITY_SETUP_INSTANCE_ID(i);
            Sample(i);
            return half4(normalize(i.normalWS), 0);
        }
        ENDHLSL

        Pass
        {
            Name "Forward"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
            #pragma multi_compile_fragment _ _SHADOWS_SOFT
            #pragma multi_compile _ _FORWARD_PLUS _CLUSTER_LIGHT_LOOP

            half3 Lambert(Light l, half3 n)
            {
                return l.color * (l.distanceAttenuation * l.shadowAttenuation * saturate(dot(n, l.direction)));
            }

            half4 Frag(Varyings i, bool front : SV_IsFrontFace) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(i);
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
                half4 c = Sample(i);
                InputData inputData = (InputData)0;
                inputData.positionWS = i.positionWS;
                inputData.normalWS = normalize(i.normalWS) * (front ? 1.0 : -1.0);
                inputData.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(i.positionCS);
                half3 n = inputData.normalWS;
                half3 light = SampleSH(n) + Lambert(GetMainLight(TransformWorldToShadowCoord(i.positionWS)), n);
                #if defined(_ADDITIONAL_LIGHTS) || defined(_ADDITIONAL_LIGHTS_VERTEX) || defined(_FORWARD_PLUS) || defined(_CLUSTER_LIGHT_LOOP)
                uint pixelLightCount = GetAdditionalLightsCount();
                #if defined(_FORWARD_PLUS) || defined(_CLUSTER_LIGHT_LOOP)
                for (uint d = 0; d < min(URP_FP_DIRECTIONAL_LIGHTS_COUNT, MAX_VISIBLE_LIGHTS); d++)
                    light += Lambert(GetAdditionalLight(d, i.positionWS, half4(1, 1, 1, 1)), n);
                #endif
                LIGHT_LOOP_BEGIN(pixelLightCount)
                    light += Lambert(GetAdditionalLight(lightIndex, i.positionWS, half4(1, 1, 1, 1)), n);
                LIGHT_LOOP_END
                #endif
                half3 rgb = c.rgb * light + c.rgb * _Glow;
                return half4(MixFog(rgb, i.fog), 1);
            }
            ENDHLSL
        }

        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }
            ZWrite On
            ColorMask 0

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex ShadowVert
            #pragma fragment DepthFrag
            #pragma multi_compile_instancing
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"

            float3 _LightDirection;
            float3 _LightPosition;

            Varyings ShadowVert(Attributes v)
            {
                Varyings o = Vert(v);
                #if _CASTING_PUNCTUAL_LIGHT_SHADOW
                float3 dir = normalize(_LightPosition - o.positionWS);
                #else
                float3 dir = _LightDirection;
                #endif
                o.positionCS = TransformWorldToHClip(ApplyShadowBias(o.positionWS, o.normalWS, dir));
                #if UNITY_REVERSED_Z
                o.positionCS.z = min(o.positionCS.z, UNITY_NEAR_CLIP_VALUE);
                #else
                o.positionCS.z = max(o.positionCS.z, UNITY_NEAR_CLIP_VALUE);
                #endif
                o.warped = float3(o.uv, 1);
                return o;
            }
            ENDHLSL
        }

        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }
            ZWrite On
            ColorMask R

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex Vert
            #pragma fragment DepthFrag
            #pragma multi_compile_instancing
            ENDHLSL
        }

        Pass
        {
            Name "DepthNormals"
            Tags { "LightMode" = "DepthNormals" }
            ZWrite On

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex Vert
            #pragma fragment NormalsFrag
            #pragma multi_compile_instancing
            ENDHLSL
        }
    }

    // ---------------------------------------------------------------- Built-in pipeline
    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue" = "Geometry" }
        Cull [_Cull]

        CGPROGRAM
        #pragma surface surf Lambert vertex:vert addshadow fullforwardshadows
        #pragma target 3.0

        sampler2D _BaseMap;
        float4 _BaseMap_ST;
        fixed4 _BaseColor;
        float _SnapX, _SnapY;
        half _Affine, _Cutoff, _Glow;

        struct Input
        {
            float2 plain;
            float3 warped;
            float face : VFACE;
        };

        void vert(inout appdata_full v, out Input o)
        {
            UNITY_INITIALIZE_OUTPUT(Input, o);
            float w = 1;
            #if !defined(UNITY_PASS_SHADOWCASTER)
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
            w = max(c.w, 0.05);
            #endif
            o.plain = TRANSFORM_TEX(v.texcoord.xy, _BaseMap);
            o.warped = float3(o.plain * w, w);
        }

        void surf(Input i, inout SurfaceOutput o)
        {
            fixed4 c = tex2D(_BaseMap, lerp(i.plain, i.warped.xy / i.warped.z, _Affine)) * _BaseColor;
            if (_Cutoff > 0.001) clip(c.a - _Cutoff);
            o.Albedo = c.rgb;
            o.Emission = c.rgb * _Glow;
            o.Normal = float3(0, 0, i.face > 0 ? 1 : -1);
            o.Alpha = 1;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
