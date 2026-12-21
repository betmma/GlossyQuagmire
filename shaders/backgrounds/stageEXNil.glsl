uniform vec2 screenCenter;
uniform vec3 translation;
uniform float pitch;
uniform float yaw;
uniform float roll;
uniform float period;
uniform float focalLength;

const float RADIUS = 0.93;
const float BORE = 0.24;

vec3 orientRay(vec3 d) {
    d.xz = vec2(cos(yaw)*d.x + sin(yaw)*d.z, -sin(yaw)*d.x + cos(yaw)*d.z);
    d.yz = vec2(cos(pitch)*d.y - sin(pitch)*d.z, sin(pitch)*d.y + cos(pitch)*d.z);
    d.xy = vec2(cos(roll)*d.x - sin(roll)*d.y, sin(roll)*d.x + cos(roll)*d.y);
    return d;
}

// Shade the coordinate sphere using its normal in the local Nil frame.
vec3 nacre(vec3 p, vec3 ray, float wall) {
    vec3 outerNormal = normalize(p + 0.5*p.z*vec3(-p.y,p.x,0.0));
    vec3 n = normalize(mix(outerNormal,vec3(-normalize(p.xy),0.0),wall));
    float facing = clamp(dot(n,-ray),0.0,1.0);
    vec3 light = normalize(vec3(-0.52,-0.65,0.60));
    float diffuse = dot(n,light)*0.5+0.5;
    vec3 reflection = reflect(ray,n);
    float shine = max(dot(light,reflection),0.0);
    float rim = 1.0-facing;
    float phase = 3.8*p.y + 2.0*p.x + sin(4.0*p.z+3.0*p.x) + 3.2*rim;
    phase += 0.19*sin(7.0*p.y - 3.0*p.z + sin(12.0*p.x));
    vec3 shell = vec3(0.48,0.51,0.64) + vec3(0.36,0.31,0.28)*cos(phase+vec3(0.5,2.7,3.95));
    shell *= 0.95+0.05*sin(13.0*phase+sin(19.0*p.x));
    vec3 pearl = shell*(0.33+0.7*diffuse) + vec3(0.13,0.10,0.22)*diffuse;
    pearl += vec3(0.40,0.70,0.78)*pow(rim,3.0);
    pearl += vec3(1.0,0.94,0.82)*(0.48*pow(shine,6.0)+0.74*pow(shine,70.0));
    // The cut exposes darker layers of nacre along the bore.
    float bands = sin(23.0*p.z + 1.5*n.x + sin(11.0*p.z + n.y));
    vec3 lining = 0.67*pearl + vec3(0.08,0.14,0.19)*pow(0.5+0.5*bands,4.0);
    return min(mix(pearl,lining,wall),vec3(1.0));
}

// Closed-form geodesics in the rotation-invariant model of Nil (see
// arxiv.org/abs/2002.00513). A full turn brings the ray back to the axis
// at a different height. Keep tracing past those turns to see the rings.
vec3 nilPoint(vec3 d, float t, out vec3 tangent) {
    float w = -d.z;
    float a = w*t;
    float s = sin(a), c = cos(a);
    tangent = vec3(c*d.xy+s*vec2(d.y,-d.x),d.z);
    // Use the horizontal limit for nearly straight rays.
    float sinc = abs(a)<0.01 ? 1.0-a*a/6.0 : s/a;
    float bend = abs(a)<0.01 ? 0.5*a : (1.0-c)/a;
    float area = abs(a)<0.05 ? a*(1.0-a*a/20.0)/6.0 : (a-s)/(a*a);
    vec2 offset = t*(sinc*d.xy+bend*vec2(d.y,-d.x));
    float z = a+0.5*dot(d.xy,d.xy)*t*t*area;
    return translation+vec3(offset,0.5*(translation.x*offset.y-translation.y*offset.x)-z);
}

const float TAU = 6.28318530718;
const float INNER = 1.64;
const float OUTER = 5.45;
const float STEPS = 24.0;
const float STEP_ANGLE = TAU/STEPS;
const float MAX_TRAVEL = 64.0; // At density 0.1, less than half an 8-bit color step remains.

// Use arc length along the ray for all geometry, including lensed images.
float visibility(float t) {
    return exp(-t*0.06);
}

// Analytic normal map for three concentric grooves per wave crest.
// Differentiate the profile in UV space at the hit, without extra ray samples.
vec2 waveSlope(vec2 uv, out float engraving) {
    float row = floor(uv.y*2.0);
    vec2 q = vec2(fract(uv.x+0.5*row)-0.5,uv.y-0.5*row);
    vec2 back = q + vec2(q.x<0.0 ? 0.5 : -0.5,0.5);
    if (dot(back,back)<0.5) q = back;
    float arc = length(q);
    float phase = arc*(3.0*TAU*sqrt(2.0));
    float crest = 0.5+0.5*cos(phase);
    engraving = crest*crest;
    return q/max(arc,0.0001)*(0.43*crest*sin(phase));
}

vec3 stepColor(vec2 radial, float r, float u, float h, bool riser, float t, vec3 ray) {
    float light = 0.5+0.5*dot(radial,vec2(cos(0.8),-sin(0.8)));
    vec3 stone = mix(vec3(0.135,0.145,0.31),vec3(0.22,0.45,0.53),light);
    if (riser || abs(h)<0.48) {
        return stone*(0.31+0.26*smoothstep(-0.4,0.4,h));
    }
    float detail = 1.0-smoothstep(3.0,9.0,t);
    float across = (u-0.5)*STEP_ANGLE;
    vec2 uv = vec2(r-INNER,across*r);
    float engraving;
    vec2 slope = waveSlope(uv*1.7,engraving)*detail;

    // A constant-z tread is tilted in the local orthonormal Nil frame.
    // Across the tread, increasing u runs clockwise and stretches with r.
    vec2 angular = vec2(-radial.y,radial.x);
    float invStretch = inversesqrt(1.0+0.25*r*r);
    vec3 n = sign(h)*vec3(0.5*r*angular,1.0)*invStretch;
    vec3 bitangent = vec3(-angular,0.5*r)*invStretch;
    n = normalize(n - vec3(radial,0.0)*(slope.x+across*slope.y)
                    - bitangent*(invStretch*slope.y));

    vec3 lamp = normalize(vec3(-0.53,-0.72,-0.65));
    vec3 fill = normalize(vec3(0.85,0.43,-0.45));
    vec3 reflected = reflect(ray,n);
    float diffuse = max(0.0,dot(n,lamp)) + 0.52*max(0.0,dot(n,fill));
    float sheen = pow(max(0.0,dot(reflected,lamp)),14.0)
                + 0.45*pow(max(0.0,dot(reflected,fill)),9.0);
    float edge = min(r-INNER,OUTER-r);
    float bevel = 1.0-smoothstep(0.0,0.045,min(u*r*STEP_ANGLE,edge));
    float grain = 0.009*sin(uv.y*155.0+1.6*sin(uv.y*55.0));
    stone *= 0.79+0.38*diffuse;
    stone += vec3(0.20,0.25,0.30)*sheen;
    stone += vec3(0.036,0.046,0.06)*engraving*detail+grain*detail;
    stone *= 1.0-0.48*smoothstep(0.50,1.0,u);
    return stone+vec3(0.14,0.17,0.20)*bevel;
}

vec3 traceScene(vec3 d, vec3 sky) {
    float speed = length(d.xy);
    // The projected ray has diameter 2*speed/abs(d.z). Axial rays can
    // stay inside the stairwell for their entire flight.
    bool canReachStairs = 2.0*speed > abs(d.z)*(INNER-length(translation.xy));
    float turn = period/3.0;
    float rise = turn/STEPS;
    float t = 0.0;
    float closest = 100.0;
    float closestT = MAX_TRAVEL;
    vec3 background = sky;
    for (int i=0; i<96; i++) {
        if (t>=MAX_TRAVEL) break;
        vec3 ray;
        vec3 p = nilPoint(d,t,ray);
        float r = length(p.xy);

        // One drilled pearl per period. Keep world coordinates for the stairs.
        vec3 pearl = p;
        pearl.z -= floor(p.z/period+0.5)*period;
        float radius = length(pearl);
        float shell = radius-RADIUS;
        float bore = BORE-r;
        float gap = max(shell,bore);
        if (gap < 0.001) {
            float wall = smoothstep(-0.035,0.035,bore-shell);
            return mix(sky,nacre(pearl,ray,wall),visibility(t));
        }
        if (gap < closest) {
            closest = gap;
            closestT = t;
        }
        // Bound the coordinate sphere's gradient in Nil and the horizontal
        // travel to the bore wall. Limit long steps near the axis for glow.
        float pearlStep = max(shell*inversesqrt(1.0+0.0625*radius*radius),bore/max(speed,0.45));
        float radial = max(INNER-r,r-OUTER);
        float stairStep = canReachStairs ? radial/speed : MAX_TRAVEL;
        if (canReachStairs && radial < 0.15) {
            float angle = atan(p.y,p.x);
            // Each sector rises one step. Three whole turns repeat per pearl.
            float index = angle/STEP_ANGLE;
            float u = fract(index);
            float h = mod(p.z+(floor(index)+0.5)*rise+0.5*turn,turn)-0.5*turn;
            // Check the tread in this sector and the adjoining riser.
            // Over one sector, radius can grow by at most speed*sector.
            // Integrate |dz/dt| <= |d.z| + r*speed/2 to bound the height
            // change even along the outer edges of wide steps.
            float sector = r*sin(STEP_ANGLE)/speed;
            float zRate = abs(d.z)+0.5*speed*(r+0.5*speed*sector);
            float tread = (abs(h)-0.5*rise)/zRate;
            float side = sector*(h>0.0 ? u : 1.0-u);
            float neighbor = max(side,tread-rise/zRate);
            stairStep = max(stairStep,min(sector,min(tread,neighbor)));
            if (stairStep < 0.0005) {
                bool riser = neighbor < tread;
                vec3 stone = stepColor(p.xy/r,r,u,h/rise-(riser ? sign(h) : 0.0),riser,t,ray);
                background = mix(sky,stone,visibility(t));
                break;
            }
        }
        t += min(pearlStep,stairStep);
    }
    return background + vec3(0.075,0.14,0.27)*exp(-6.0*closest)*visibility(closestT);
}

vec3 night(vec3 view) {
    vec2 uv = view.xy/(1.0+abs(view.z));
    float haze = exp(-4.0*abs(uv.y+0.48*uv.x-0.14));
    vec3 sky = vec3(0.018,0.021,0.074) + vec3(0.039,0.052,0.095)*haze;
    return sky;
}

vec4 effect(vec4 color, Image texture, vec2 textureCoords, vec2 screenCoords) {
    vec2 uv = (screenCoords-screenCenter)/love_ScreenSize.y;
    vec3 view = orientRay(normalize(vec3(uv, focalLength)));
    vec3 d = vec3(view.xy,-view.z);
    return vec4(traceScene(d,night(view)),1.0)*color;
}
