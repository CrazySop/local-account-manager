#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uSize;
uniform float uRadius;
uniform float uPressure;
uniform vec3 uBase;
uniform vec3 uGlint;
out vec4 fragColor;

void main() {
  vec2 halfSize = max(uSize * 0.5, vec2(1.0));
  float radius = min(uRadius, min(halfSize.x, halfSize.y));
  vec2 p = FlutterFragCoord().xy - halfSize;
  vec2 q = abs(p) - halfSize + radius;
  vec2 corner = max(q, vec2(0.0));
  float d = length(corner) + min(max(q.x, q.y), 0.0) - radius;
  float coverage = 1.0 - smoothstep(-0.8, 0.2, d);
  vec2 normal = length(corner) > 0.001
      ? normalize(corner) * sign(p)
      : (q.x > q.y ? vec2(sign(p.x), 0.0) : vec2(0.0, sign(p.y)));

  // Bend a local light field, never pixels from the application behind the lens.
  float depth = max(-d, 0.0);
  float lip = exp(-depth / (3.8 + 3.0 * uPressure));
  vec2 bent = (p - normal * (11.0 + 9.0 * uPressure) * lip) / halfSize;
  float stripe = (bent.x + 0.28 * bent.y - 0.48 + 0.22 * uPressure) * 3.8;
  float band = exp(-stripe * stripe);
  float highlight = max(dot(normal, normalize(vec2(-0.40, -0.92))), 0.0);
  float hairline = exp(-abs(depth - 1.1) * 2.0);
  vec3 face = mix(uBase, uGlint, 0.03 + band * 0.11 + highlight * lip * 0.36);
  face *= 1.0 - lip * (1.0 - highlight) * 0.20;
  face = mix(face, vec3(1.0), hairline * (0.13 + 0.48 * highlight));
  fragColor = vec4(face * coverage, coverage);
}
