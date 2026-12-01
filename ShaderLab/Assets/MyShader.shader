// This defines the name of our shader
Shader "MyShaders/MyShader"
{
    // These are the parameters that will show up in the material properties
    Properties
    {
        _Colour("Colour", Color) = (1, 1, 1, 1)
        _MyTexture("MyTexture", 2D) = "white" {}
    }

    // The one and only subshader of this shader
    // One shader may contain multiple subshaders
    SubShader
    {
        // The tags for this subshader
        Tags
        {
            "RenderType" = "Opaque" // This material is not transparent
        }

        // Standard settings for an opaque shader to render correctly
        LOD 200
        ZWrite On
        ZTest LEqual

        // This keyword tells unity that this section until "ENDCG" is actual code and not configuration
        CGINCLUDE

        // Define what our vertex function and fragment functions are
        #pragma vertex vert
        #pragma fragment frag

        // Include the standard Unity shader functions
        #include "UnityCG.cginc"

        // These are our structs that store the vertex data
        struct v2f
        {
            float4 position : SV_POSITION;
            float2 texcoord : TEXCOORD0;
        };
        struct appdata
        {
            float4 vertex : POSITION;
            float2 texcoord : TEXCOORD0;
        };

        sampler2D _MyTexture;
        float4 _Colour;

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
                output.texcoord = v.texcoord;

                // Return output
                return output;
            }

            // This is our fragment function
            // The fragment function is run once for each pixel on the screen that our mesh is being rendered to
            float4 frag (v2f input) : SV_Target
            {
                // Declare output
                float4 output = _Colour;

                output.xyz *= tex2D(_MyTexture, input.texcoord.xy).xyz;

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