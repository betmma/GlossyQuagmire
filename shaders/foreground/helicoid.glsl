extern vec2 centerXY;
extern float radius;
extern float angle1;
extern float angle2;

const float TAU = 6.283185307179586;
const float edge = 0.06;
const float innerRadius = 3.0;

vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
    vec2 p = screen_coords - centerXY;
    float r = length(p);
    float theta = atan(p.y, p.x);
    float span = mod(angle2 - angle1, TAU);
    float t = mod(theta - angle1, TAU);
    // Directed sector, plus the fade immediately before its start and after its end.
    // For equal angles, span=0: a single peak, not a full-circle mask.
    float sector = 1.0 - smoothstep(span, span + edge, t);
    sector = max(sector, smoothstep(TAU - edge, TAU, t));
    float outer = smoothstep(radius - 1.0, radius + 1.0, r);
    float inner = 1.0 - smoothstep(innerRadius - 1.0, innerRadius + 1.0, r);
    vec4 texcolor = Texel(tex, texture_coords) * color;
    if (r < innerRadius + 1.0)
        return vec4(0.0, 0.0, 0.0, max(inner, sector) * texcolor.a);
    return vec4(texcolor.rgb, texcolor.a * max(outer, sector));
}
