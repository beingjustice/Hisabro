#version 460 core

#include <flutter/runtime_effect.glsl>

precision highp float;

// Clear glass: the middle shows what is behind it as it is, and the rounded
// edge bends it as a thick lens would. All lengths are in physical pixels.

// Set by the engine: the size of what is behind, and its picture.
uniform vec2 uSize;
uniform sampler2D uBehind;

uniform vec4 uRect; // left, top, width, height
uniform float uRadius;
uniform float uBevel; // How far the bent edge reaches in.
uniform float uBend; // How far the outermost edge looks away.
uniform vec4 uTint; // Colour and strength.

out vec4 fragColor;

// Below zero inside the rounded rectangle.
float edgeDistance(vec2 p, vec2 halfSize) {
  vec2 q = abs(p) - halfSize + uRadius;
  return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - uRadius;
}

vec4 behind(vec2 p) {
  vec2 uv = clamp(p / uSize, vec2(0.0), vec2(1.0));
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uBehind, uv);
}

void main() {
  vec2 at = FlutterFragCoord().xy;
  vec2 halfSize = uRect.zw * 0.5;
  vec2 p = at - uRect.xy - halfSize;
  float inside = -edgeDistance(p, halfSize);
  vec2 outward = normalize(
    vec2(
      edgeDistance(p + vec2(1.0, 0.0), halfSize) -
        edgeDistance(p - vec2(1.0, 0.0), halfSize),
      edgeDistance(p + vec2(0.0, 1.0), halfSize) -
        edgeDistance(p - vec2(0.0, 1.0), halfSize)
    ) + vec2(1e-5)
  );

  // The slope of a round edge: steep outside, flat where the middle starts.
  float t = inside < 0.0 ? 0.0 : clamp(1.0 - inside / uBevel, 0.0, 1.0);
  float slope = 1.0 - sqrt(1.0 - t * t);
  vec2 shift = -outward * slope * uBend;

  // Glass bends blue a little more than red.
  vec4 color = behind(at + shift);
  color.r = behind(at + shift * 0.93).r;
  color.b = behind(at + shift * 1.07).b;

  // Colours look fuller through glass.
  float grey = dot(color.rgb, vec3(0.299, 0.587, 0.114));
  color.rgb = clamp(mix(vec3(grey), color.rgb, 1.35), 0.0, color.a);

  // Paler in the middle, where the text is, and clear along the edge.
  // While a page fades in there may be nothing behind, hence the alpha.
  float strength = uTint.a * (1.0 - 0.75 * t);
  color.rgb = mix(color.rgb, uTint.rgb, strength);
  color.a = mix(color.a, 1.0, strength);
  // Light from the top left on the edge, and its reflection opposite.
  float facing = dot(outward, normalize(vec2(-0.5, -1.0)));
  float light = pow(abs(facing), 2.0) * (facing > 0.0 ? 0.30 : 0.16);
  color.rgb = min(color.rgb + light * pow(t, 5.0), vec3(color.a));
  fragColor = color;
}
