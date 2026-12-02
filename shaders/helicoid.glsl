extern vec2 centerXY;
extern vec2 sourceCenter;
extern vec2 canvasSize;
extern float sourceScale;
extern float radius;
extern float pitch;
extern bool conformalProjection;
extern float playerAngle;
extern float viewRotation;
const float PI = 3.141592653589793;
const float TAU = 6.283185307179586;
// exp(-asinh(3.5)): the r=0 reference circle, not a clipping boundary.
// Display radius R=radialScale*exp(asinh(worldRadius/pitch)).
const float radialScaleRatio = 0.140054944640259;

vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
    vec2 p = screen_coords - centerXY;
    float r = length(p);
    float radialScale = radius * radialScaleRatio;
    float theta = atan(p.y, p.x) + viewRotation;
    float u = mod(theta - playerAngle + PI, TAU) - PI;
    float v;
    if (conformalProjection) {
        v = log(r / radialScale);
    } else {
        // Original top-down projection: displayed radius equals world radius.
        float ratio = r / pitch;
        v = log(ratio + sqrt(1.0 + ratio * ratio));
    }
    vec2 source = sourceCenter + sourceScale * vec2(u, v);
    if (any(lessThan(source, vec2(0.5))) || any(greaterThan(source, canvasSize-vec2(0.5))))
        return vec4(0.0);
    return Texel(tex, source / canvasSize) * color;
}
