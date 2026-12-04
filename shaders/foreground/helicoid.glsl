extern vec2 centerXY;
extern float radius;
extern float angle1;
extern float angle2;

const float TAU = 6.283185307179586;
const float angleEdge = 0.06;
const float innerRadius = 50.0;
const float outEdge=10.0;

vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
    vec2 p = screen_coords - centerXY;
    float dist = length(p);
    float theta = atan(p.y, p.x);
    float span = mod(angle2 - angle1, TAU);
    float t = mod(theta - angle1, TAU);
    // Directed sector, plus the fade immediately before its start and after its end.
    // 1 - span - 0
    float sector = 1.0 - smoothstep(span, span + angleEdge, t);
    // 0 - 2pi - 1, after max 1 - span - 0 - 2pi - 1, 0 is visible. so t between span and 2pi is visible, so angle2 to angle1+2pi is visible
    sector = max(sector, smoothstep(TAU - angleEdge, TAU, t));
    float outer = smoothstep(radius - 1.0, radius + 1.0, dist);
    float inner = 1.0 - smoothstep(innerRadius - 1.0, innerRadius + 1.0, dist);
    vec4 texcolor = Texel(tex, texture_coords) * color;
    float alpha = -smoothstep(innerRadius/2.0,innerRadius,dist)+1.0;
    alpha=max(alpha,outer);
    alpha=max(alpha,sector);
    vec3 whiteColor=vec3(1.0,1.0,1.0);
    float white = 0.0;
    if(dist>=radius && dist <= radius+outEdge){
        white=1.0-smoothstep(0.0,outEdge,dist-radius);
        white=white*0.5;
    }
    vec3 finalColor = mix(texcolor.rgb,whiteColor,white);
    return vec4(finalColor, texcolor.a * alpha);
}
