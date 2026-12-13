#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Helpers
static inline float hash12(float2 p) {
    float h = sin(dot(p, float2(127.1, 311.7))) * 43758.5453123;
    return fract(h);
}

static inline float noise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);

    float a = hash12(i);
    float b = hash12(i + float2(1.0, 0.0));
    float c = hash12(i + float2(0.0, 1.0));
    float d = hash12(i + float2(1.0, 1.0));

    float2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

static inline float fbm(float2 p) {
    float v = 0.0;
    float a = 0.5;
    float2 shift = float2(100.0, 100.0);

    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.0 + shift;
        a *= 0.5;
    }
    return v;
}

[[ stitchable ]]
half4 designKitGoldFoil(
    float2 position,
    half4 inColor,
    float time,
    float intensity,
    float speed,
    float scale,
    float sheenWidth,
    float sheenStrength
) {
    half a = inColor.a;
    if (a <= 0.001h) return half4(0.0h);

    float2 p = position * scale;
    float t = time * speed;

    // ---- Foil movement ----
    float flowSpeed = 2.5;
    float large = fbm(p * 0.9 + float2(t * 0.18 * flowSpeed, -t * 0.12 * flowSpeed));
    float mid   = fbm(p * 2.2 + float2(-t * 0.30 * flowSpeed,  t * 0.22 * flowSpeed));
    float fine  = fbm(p * 5.5 + float2(t * 0.65 * flowSpeed,   t * 0.48 * flowSpeed));
    float foil  = saturate(0.55 * large + 0.30 * mid + 0.15 * fine);

    // ---- Micro grain (adds metal realism) ----
    float grain = fbm(p * 10.0 + float2(t * 1.2, -t * 0.9));
    grain = 0.75 + 0.25 * grain; // 0.75..1.0

    // ---- Single sheen band ----
    float diag = (p.x * 0.55 + p.y * 0.8);
    float u = fract(diag - t * 0.55);
    float d = abs(u - 0.5);

    float w = max(sheenWidth * 0.55, 0.01);
    float sheen = exp(-(d * d) / (2.0 * w * w));
    sheen = saturate(sheen) * 0.65;

    // ---- Darker / richer gold palette ----
    half3 goldShadow = half3(0.18h, 0.10h, 0.02h); // new: deep shadow (brownish)
    half3 goldDeep   = half3(0.42h, 0.25h, 0.06h);
    half3 goldBase   = half3(0.86h, 0.60h, 0.16h);
    half3 goldLight  = half3(0.97h, 0.80h, 0.38h);
    half3 goldHi     = half3(0.97h, 0.90h, 0.65h);

    // ---- Contrast curve: push lows darker, highs slightly brighter ----
    float foilContrast = smoothstep(0.06, 0.92, foil);
    foilContrast = pow(foilContrast, 1.18); // more depth

    // Base shading stack (now includes shadow)
    half3 baseMix = mix(goldShadow, goldDeep, half(smoothstep(0.05, 0.35, foilContrast)));
    baseMix = mix(baseMix, goldBase,   half(smoothstep(0.20, 0.70, foilContrast)));
    baseMix = mix(baseMix, goldLight,  half(smoothstep(0.55, 1.00, foilContrast)));

    // apply grain to deepen/texture
    baseMix *= half(grain);

    // ---- Specular sheen (capped) ----
    half spec = half(sheenStrength) * half(sheen) * half(grain);
    spec = min(spec, 0.70h);

    half3 withSheen = mix(baseMix, goldHi, spec);

    // Final intensity (keeps your API)
    half strength = half(saturate(intensity));
    half3 outRGB = mix(baseMix, withSheen, strength);

    return half4(outRGB, a);
}
