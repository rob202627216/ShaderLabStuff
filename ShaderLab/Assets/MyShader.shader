// This defines the name of our shader
Shader "MyShaders/MyShader"
{
    // These are the parameters that will show up in the material properties
    Properties
    {
        _FirstColour("FirstColour", Color) = (1, 1, 1, 1)
        _SecondColour("SecondColour", Color) = (0, 0, 0, 1)
        _AlphaDesired("Alpha", Range(0, 1)) = 1.0
        _MyTexture("MyTexture", 2D) = "white" {}
    }

    // The one and only subshader of this shader
    // One shader may contain multiple subshaders
    SubShader
    {
        // The tags for this subshader
        Tags
        {
            "RenderType" = "Transparent"
            "RenderQueue" = "AlphaTest"
            "LightMode" = "ForwardBase"
        }

        // Standard settings for an opaque shader to render correctly
        Cull Back
        AlphaTest Greater [_AlphaDesired] // NEW
        LOD 200

        // This keyword tells unity that this section until "ENDCG" is actual code and not configuration
        CGINCLUDE

        // Define what our vertex function and fragment functions are
        #pragma vertex vert
        #pragma fragment frag

        // Include the standard Unity shader functions
        #include "UnityCG.cginc"
        #include "Lighting.cginc"

        // These are our structs that store the vertex data
        struct v2f
        {
            float4 position : SV_POSITION;
            float3 normal : NORMAL;
            float2 texcoord : TEXCOORD0;
        };
        struct appdata
        {
            float4 vertex : POSITION;
            float3 normal : NORMAL;
            float2 texcoord : TEXCOORD0;
        };

        sampler2D _MyTexture;
        float4 _FirstColour;
        float4 _SecondColour;
        float _AlphaDesired;

        ENDCG

        // Each subshader may have one or more passes that are applied sequentially
        Pass
        {
            // This keyword tells unity that this section until "ENDCG" is actual code and not configuration
            CGPROGRAM

            // This is our vertex function
            // The vertex function is run for every vertex on the model
            v2f vert(appdata v)
            {
                // Declare output
                v2f output;

                // Pass in values
                output.position = UnityObjectToClipPos(v.vertex);
                output.normal = normalize(v.normal);
                output.texcoord = v.texcoord;

                // Return output
                return output;
            }

            // This is our fragment function
            // The fragment function is run once for each pixel on the screen that our mesh is being rendered to
            float4 frag (v2f input) : SV_Target
            {
                float3 worldNormal = mul((float3x3)UNITY_MATRIX_IT_MV, input.normal);
                float3 shl = ShadeSH9(float4(normalize(worldNormal),1));

                // Calculate diffuse
                float3 diffuse = saturate(_LightColor0.xyz * (dot(_WorldSpaceLightPos0.xyz, input.normal))) * (1 - _WorldSpaceLightPos0.w);

                // Declare output
                float4 output = _FirstColour;

                output.xyz = lerp(_FirstColour.xyz, _SecondColour.xyz, (_SinTime.w / 2.0f + 0.5f));
                output.xyz *= tex2D(_MyTexture, input.texcoord.xy).xyz;

                // Apply lighting
                output.xyz *= diffuse + shl;

                // Use texture as alpha
                output.w = tex2D(_MyTexture, input.texcoord).x; // NEW

                // Clip
                clip(output.w - _AlphaDesired); // NEW

                // Return output
                return output;
            }

            ENDCG
        }

        // Use Unity's built-in shader's shadow sending pass
        UsePass "Legacy Shaders/VertexLit/SHADOWCASTER"
    }

    // What shader to use given that this shader cannot run on the current hardware
    Fallback "Diffuse"
}