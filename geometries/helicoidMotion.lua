-- Inputs r and length are divided by pitch.
-- beta is heading relative to the radial direction. Returns rNew,deltaTheta,betaNew.
local sqrt,sin,cos,atan2=math.sqrt,math.sin,math.cos,math.atan2

local function RK4(r,v,t,c,h)
    local r1=r
    local v1=v
    local z1=1/(1+r1*r1)
    local k1r=v1
    local k1v=c*c*r1*z1*z1
    local k1t=c*z1
    local r2=r+h*0.5*k1r
    local v2=v+h*0.5*k1v
    local z2=1/(1+r2*r2)
    local k2r=v2
    local k2v=c*c*r2*z2*z2
    local k2t=c*z2
    local r3=r+h*0.5*k2r
    local v3=v+h*0.5*k2v
    local z3=1/(1+r3*r3)
    local k3r=v3
    local k3v=c*c*r3*z3*z3
    local k3t=c*z3
    local r4=r+h*k3r
    local v4=v+h*k3v
    local z4=1/(1+r4*r4)
    local k4r=v4
    local k4v=c*c*r4*z4*z4
    local k4t=c*z4
    return r+h*(1/6)*k1r+h*(1/3)*k2r+h*(1/3)*k3r+h*(1/6)*k4r,
        v+h*(1/6)*k1v+h*(1/3)*k2v+h*(1/3)*k3v+h*(1/6)*k4v,
        t+h*(1/6)*k1t+h*(1/3)*k2t+h*(1/3)*k3t+h*(1/6)*k4t
end

local function DP5(r,v,t,c,h)
    local r1=r
    local v1=v
    local z1=1/(1+r1*r1)
    local k1r=v1
    local k1v=c*c*r1*z1*z1
    local k1t=c*z1
    local r2=r+h*(1/5)*k1r
    local v2=v+h*(1/5)*k1v
    local z2=1/(1+r2*r2)
    local k2r=v2
    local k2v=c*c*r2*z2*z2
    local k2t=c*z2
    local r3=r+h*(3/40)*k1r+h*(9/40)*k2r
    local v3=v+h*(3/40)*k1v+h*(9/40)*k2v
    local z3=1/(1+r3*r3)
    local k3r=v3
    local k3v=c*c*r3*z3*z3
    local k3t=c*z3
    local r4=r+h*(44/45)*k1r+h*(-56/15)*k2r+h*(32/9)*k3r
    local v4=v+h*(44/45)*k1v+h*(-56/15)*k2v+h*(32/9)*k3v
    local z4=1/(1+r4*r4)
    local k4r=v4
    local k4v=c*c*r4*z4*z4
    local k4t=c*z4
    local r5=r+h*(19372/6561)*k1r+h*(-25360/2187)*k2r+h*(64448/6561)*k3r+h*(-212/729)*k4r
    local v5=v+h*(19372/6561)*k1v+h*(-25360/2187)*k2v+h*(64448/6561)*k3v+h*(-212/729)*k4v
    local z5=1/(1+r5*r5)
    local k5r=v5
    local k5v=c*c*r5*z5*z5
    local k5t=c*z5
    local r6=r+h*(9017/3168)*k1r+h*(-355/33)*k2r+h*(46732/5247)*k3r+h*(49/176)*k4r+h*(-5103/18656)*k5r
    local v6=v+h*(9017/3168)*k1v+h*(-355/33)*k2v+h*(46732/5247)*k3v+h*(49/176)*k4v+h*(-5103/18656)*k5v
    local z6=1/(1+r6*r6)
    local k6r=v6
    local k6v=c*c*r6*z6*z6
    local k6t=c*z6
    return r+h*(35/384)*k1r+h*(500/1113)*k3r+h*(125/192)*k4r+h*(-2187/6784)*k5r+h*(11/84)*k6r,
        v+h*(35/384)*k1v+h*(500/1113)*k3v+h*(125/192)*k4v+h*(-2187/6784)*k5v+h*(11/84)*k6v,
        t+h*(35/384)*k1t+h*(500/1113)*k3t+h*(125/192)*k4t+h*(-2187/6784)*k5t+h*(11/84)*k6t
end

local function integrate(r,b,s,step,steps)
    local c=sqrt(1+r*r)*sin(b)
    local v=cos(b)
    local t=0
    local h=s/steps
    for _=1,steps do
        r,v,t=step(r,v,t,c,h)
    end
    return r,t,atan2(c/sqrt(1+r*r),v)
end

local function frame(r,b,s)
    return integrate(r,b,s,RK4,1)
end

local function mesh(r,b,s)
    return integrate(r,b,s,RK4,4)
end

local function long(r,b,s)
    return integrate(r,b,s,DP5,32)
end

local function dispatch(r,b,s)
    local length=math.abs(s)
    if length<=0.05 then
        return frame(r,b,s)
    elseif length<=0.5 then
        return integrate(r,b,s,RK4,2)
    elseif length<=1 then
        return mesh(r,b,s)
    elseif length<=2 then
        return integrate(r,b,s,DP5,4)
    elseif length<=4 then
        return integrate(r,b,s,DP5,8)
    else
        return long(r,b,s)
    end
end

return {
    frame=frame,
    mesh=mesh,
    long=long,
    dispatch=dispatch,
}
