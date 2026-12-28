//
//  Peel.metal
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

#include <metal_stdlib>
using namespace metal;

static float paperEdge(float2 p, float2 size, float corner) {
    float2 q = abs(p - size * 0.5f) - size * 0.5f + corner;
    return length(max(q, 0.f)) + min(max(q.x, q.y), 0.f) - corner;
}

// Preserve the premultiplied color of the front, including custom artwork.
[[ stitchable ]] half4 peelSticker(float2 p, half4 ink, float4 bounds,
                                   float2 direction, float2 displacement,
                                   float progress, float radius, float corner,
                                   half4 backTint, float shadowIntensity, float highlightIntensity) {
    float2 size = bounds.zw;
    // Fade only the last point of a pull, never the default lift of a small sticker.
    float fadeDistance = min(1.f, max(abs(direction.x), abs(direction.y)));
    if (fadeDistance == 0.f) return ink;
    float2 axis = normalize(direction);
    float span = dot(abs(axis), size);
    float distance = dot(p - size * 0.5f, axis) + span * 0.5f;
    // The leading edge is fold - r. Solve for the travel at which it reaches
    // the opposite edge, accounting for the radius limit on short pulls.
    constexpr float bend = M_PI_F - 2.f;
    constexpr float tightness = 0.24f;
    float endRadius = min(radius, 2.f * span * tightness / (1.f + bend * tightness));
    float endTravel = 2.f * span - bend * endRadius;
    float travel = mix(min(length(displacement), endTravel), endTravel, progress);
    if (travel <= 0.f) return ink;
    float r = min(radius, travel * tightness);
    half visibility = half(smoothstep(0.f, fadeDistance, travel));
    half shadows = half(shadowIntensity);

    // In a half turn the sheet spends pi*r points on the cylinder.
    // The part on the back travels in the opposite direction.
    float fold = (travel + M_PI_F * r) * 0.5f;
    float d = distance - fold;
    if (d < -r) {
        half shadow = 0.30h * half(exp((d + r) / 8.f) * saturate((1.f - progress) * 10.f));
        return mix(ink, half4(0.h, 0.h, 0.h, shadow * shadows), visibility);
    }

    float arc = d < 0.f ? asin(clamp(-d / max(r, 0.001f), 0.f, 1.f)) : 0.f;
    float back = d < 0.f ? fold - r * (M_PI_F - arc) : travel - distance;
    float2 source = p + (back - distance) * axis;
    float edge = paperEdge(source, size, min(corner, min(size.x, size.y) * 0.5f));
    half opacity = visibility * half(1.f - smoothstep(-0.45f, 0.45f, edge));
    half3 paper = 0.h;
    if (opacity > 0.h) {
        half daylight = half(smoothstep(-r - 1.f, 0.38f * span, d));
        // SwiftUI supplies a premultiplied tint. Composite over white to keep the back opaque.
        half3 tint = backTint.rgb + (1.h - backTint.a);
        paper = tint * mix(half3(0.65h, 0.66h, 0.75h), half3(0.96h, 0.96h, 1.h), daylight);
        if (highlightIntensity > 0.f) {
            // A broad reflected band follows the normal of the curled surface.
            float band = abs(d + 0.58f * r) / (1.2f + 0.20f * r);
            half gleam = half(exp(-band * band));
            paper += half(highlightIntensity) * (gleam * 0.32h + 0.12h * half(exp(-abs(edge) / 1.4f)));
        }
        paper -= shadows * 0.23h * half(exp(-abs(d + r) / (0.7f + 0.16f * r)));
        paper = max(paper, 0.h);
        if (opacity >= 1.h) return half4(paper, 1.h);
    }

    half3 foil = ink.rgb;
    if (shadows > 0.h) {
        half contact = visibility * shadows;
        foil *= 1.h - contact * 0.32h * half(exp(-max(edge, 0.f) / 11.f));
        foil *= 1.h - contact * 0.17h * half(exp(-abs(d) / 10.f)) * half(exp(-max(edge, 0.f) / 18.f));
    }
    return mix(half4(foil, ink.a), half4(paper, 1.h), opacity);
}

[[ stitchable ]] half4 peelFinish(float2 p, half4 input, float4 bounds, half4 low, half4 high,
                                  float highlightIntensity) {
    float2 size = max(bounds.zw, float2(1.f));
    float2 uv = p / size;
    float wave = uv.y + 0.34f * sin(uv.x * 4.7f + uv.y * 1.4f);
    half blend = half(smoothstep(-0.08f, 1.16f, uv.x * 0.68f + wave * 0.52f));
    half3 foil = mix(low.rgb, high.rgb, blend);
    if (highlightIntensity == 0.f) return half4(foil, 1.h);
    half shine = half(exp(-abs(wave - 0.56f) * 9.f));
    half lines = half(smoothstep(0.87f, 1.f, cos(wave * 121.f)));
    half reflection = half(highlightIntensity) * (0.54h * shine + 0.12h * lines);
    foil = mix(foil, half3(1.h), saturate(reflection));
    return half4(foil, 1.h);
}
