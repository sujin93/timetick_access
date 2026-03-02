#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uResolution;
uniform float uTime;
uniform sampler2D uTexture; // This captures the UI behind the glass

out vec4 fragColor;

void main() {
    vec2 uv = FlutterFragCoord().xy / uResolution;

    // The math that creates the fluid/liquid distortion
    float waveX = sin(uv.y * 15.0 + uTime * 2.0) * 0.01;
    float waveY = cos(uv.x * 10.0 - uTime * 1.5) * 0.015;

    vec2 distortedUv = uv + vec2(waveX, waveY);

    // Grab the background pixels and apply the distortion
    vec4 baseColor = texture(uTexture, distortedUv);

    // Add a slight white glare to make it look like physical glass
    baseColor.rgb += vec3(0.08);

    fragColor = baseColor;
}