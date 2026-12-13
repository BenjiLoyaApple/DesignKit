#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

[[ stitchable ]]
half4 designKitShimmer(
    float2 position,
    half4 inColor,
    float time,
    float2 size,
    float angle,
    float bandWidth,
    float speed,
    half4 baseColor,
    half4 highlightColor
) {
    half sourceAlpha = inColor.a;
    if (sourceAlpha <= 0.001h) {
        return half4(0.0h);
    }

    float c = cos(angle);
    float s = sin(angle);
    float span = max(abs(size.x * c) + abs(size.y * s), 1.0);
    float center = mix(-bandWidth * 2.0, span + bandWidth * 2.0, fract(time * speed));
    float projected = position.x * c + position.y * s;
    float distance = projected - center;
    float shimmer = exp(-(distance * distance) / (2.0 * bandWidth * bandWidth));

    half amount = half(saturate(shimmer));
    half4 mixedColor = mix(baseColor, highlightColor, amount);
    half baseAlpha = max(baseColor.a, 0.001h);
    half coverage = saturate(sourceAlpha / baseAlpha);
    half outAlpha = coverage * mixedColor.a;

    return half4(mixedColor.rgb, outAlpha);
}
