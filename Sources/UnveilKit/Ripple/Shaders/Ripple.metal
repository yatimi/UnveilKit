//
//  Ripple.metal
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Refract a narrow band of the cover. The view underneath is never sampled.
[[ stitchable ]] half4 rippleReveal(float2 p, SwiftUI::Layer cover, float4 bounds,
                                   float2 center, float radius, float progress,
                                   float width, float amplitude, float pixelLength) {
    float2 delta = p - center;
    float distance = length(delta);
    float edge = distance - radius * progress;
    if (edge < -1.f) return half4(0.h);
    if (edge >= width) return cover.sample(p);

    // Keep the displacement inside the declared sampling radius and the cover.
    float t = saturate(edge / width);
    float envelope = (1.f - smoothstep(0.f, 1.f, t)) * smoothstep(0.f, 0.06f, progress)
                   * (1.f - smoothstep(0.86f, 1.f, progress));
    float offset = amplitude * envelope * sin(t * 2.f * M_PI_F);
    float2 source = p + delta / max(distance, 0.001f) * offset;
    // At the exact boundary the linear sampler blends in transparent padding.
    float2 inset = 0.5f * min(bounds.zw, float2(pixelLength));
    half4 ink = cover.sample(clamp(source, bounds.xy + inset, bounds.xy + bounds.zw - inset));
    // A light crest and a dim trough also read on solid colors. Preserve premultiplied alpha.
    half crest = half(envelope * (1.f - smoothstep(0.f, 0.32f, t)));
    half trough = half(envelope * (1.f - smoothstep(0.f, 0.24f, abs(t - 0.39f))));
    ink.rgb = mix(ink.rgb, half3(ink.a), crest * 0.52h) * (1.h - trough * 0.23h);
    return ink * half(smoothstep(-0.75f, 0.75f, edge));
}
