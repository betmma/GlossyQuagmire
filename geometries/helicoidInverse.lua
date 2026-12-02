-- Generated cubic residual evaluator: 33 x 33 x 129 float32 pairs.
-- Domain: r/pitch in [0.0375,8], angle in [0,4*pi]. No runtime solve loops.
-- Shared row pointers keep the evaluator within default x64 LuaJIT limits.
return function(data,sqrt,log,atan2) return function(r1,r2,angle)
local x=(log(r1+sqrt(1+r1*r1))-0.03749121649467755)*11.683176790784882
local y=(log(r2+sqrt(1+r2*r2))-0.03749121649467755)*11.683176790784882
local z=(angle/(2*math.pi))*64
local ix=math.min(29,math.max(0,math.floor(x)-1)); local iy=math.min(29,math.max(0,math.floor(y)-1)); local iz=math.min(125,math.max(0,math.floor(z)-1))
local fx=x-ix; local fy=y-iy; local fz=z-iz; local base=((ix*33+iy)*129+iz)*2
local x0=-(fx-1)*(fx-2)*(fx-3)/6
local x1=fx*(fx-2)*(fx-3)/2
local x2=-fx*(fx-1)*(fx-3)/2
local x3=fx*(fx-1)*(fx-2)/6
local y0=-(fy-1)*(fy-2)*(fy-3)/6
local y1=fy*(fy-2)*(fy-3)/2
local y2=-fy*(fy-1)*(fy-3)/2
local y3=fy*(fy-1)*(fy-2)/6
local z0=-(fz-1)*(fz-2)*(fz-3)/6
local z1=fz*(fz-2)*(fz-3)/2
local z2=-fz*(fz-1)*(fz-3)/2
local z3=fz*(fz-1)*(fz-2)/6

local p
p=data+base+0
local r000=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r001=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+258
local r010=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r011=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+516
local r020=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r021=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+774
local r030=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r031=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
local s00=r000*y0+r010*y1+r020*y2+r030*y3
local s01=r001*y0+r011*y1+r021*y2+r031*y3
p=data+base+8514
local r100=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r101=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+8772
local r110=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r111=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+9030
local r120=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r121=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+9288
local r130=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r131=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
local s10=r100*y0+r110*y1+r120*y2+r130*y3
local s11=r101*y0+r111*y1+r121*y2+r131*y3
p=data+base+17028
local r200=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r201=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+17286
local r210=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r211=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+17544
local r220=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r221=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+17802
local r230=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r231=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
local s20=r200*y0+r210*y1+r220*y2+r230*y3
local s21=r201*y0+r211*y1+r221*y2+r231*y3
p=data+base+25542
local r300=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r301=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+25800
local r310=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r311=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+26058
local r320=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r321=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
p=data+base+26316
local r330=p[0]*z0+p[2]*z1+p[4]*z2+p[6]*z3
local r331=p[1]*z0+p[3]*z1+p[5]*z2+p[7]*z3
local s30=r300*y0+r310*y1+r320*y2+r330*y3
local s31=r301*y0+r311*y1+r321*y2+r331*y3
local v0=s00*x0+s10*x1+s20*x2+s30*x3
local v1=s01*x0+s11*x1+s21*x2+s31*x3
v0=r2-r1+angle*angle*v0; v1=angle*v1
return sqrt(v0*v0+v1*v1),atan2(v1,v0) end end
