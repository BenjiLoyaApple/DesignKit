#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

[[ stitchable ]]
float2 designKitRippleLoader(
    float2 position,
    float2 origin,
    float progress,
    float amplitude,
    float startRadius,
    float targetRadius,
    float bandWidth,
    float cycles
) {
    float2 delta = position - origin;
    float distanceFromCenter = length(delta);

    if (distanceFromCenter < 0.001) {
        return position;
    }

    float safeProgress = saturate(progress);
    float safeBandWidth = max(bandWidth, 1.0);
    float ringRadius = mix(startRadius, targetRadius, safeProgress);
    float ringDistance = distanceFromCenter - ringRadius;

    float gaussian = exp(-pow(ringDistance / safeBandWidth, 2.0));
    float oscillation = sin((ringDistance / safeBandWidth) * cycles);
    float attenuation = (1.0 - safeProgress * 0.55);
    float strength = gaussian * oscillation * amplitude * attenuation;

    float2 direction = delta / distanceFromCenter;
    return position + direction * strength;
}
