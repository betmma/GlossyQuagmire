---@type GeometryBase
local GeometryBase=...

---@class Helicoid:GeometryBase
local Helicoid=GeometryBase:extend()

-- Position: x = unwrapped theta, y = r > 0. Directions are measured in
-- an orthonormal frame whose radial direction has angle theta.
-- ds^2 = dr^2 + (r^2 + pitch^2) dtheta^2.
Helicoid.pitch=80
Helicoid.radius=280
Helicoid.period=nil -- Set to 4*pi for the two-turn boss surface.
Helicoid.nearestLineIterations=6
Helicoid.viewConfig={
    following=true,
    conformalProjection=true,
    screenCenter={x=WINDOW_HEIGHT/2-WINDOW_WIDTH/40,y=WINDOW_HEIGHT/2},
}
local PI=math.pi
local asinh=math.asinh
local wrap=math.modClamp
local function hyp(r,a) return math.sqrt(r*r+a*a) end

function Helicoid:init()
    return {pos={x=PI/2,y=200},speed=0,dir=0}
end

-- Kernels use pitch-normalized radii and distances. All runtime integration
-- stages and cubic interpolation evaluations are explicit, with no solve loops.
local motion=love.filesystem.load('geometries/helicoidMotion.lua')()
local inverseLookup

do
    local ffi=require('ffi')
    -- Contiguous float32 storage: 33*33*129 grid points, two residuals per point.
    -- r/pitch in [0.0375,8], angular separation in [0,4*pi].
    -- The generated evaluator retains data; the temporary file string can be GC'd.
    local bytes=assert(love.filesystem.read('geometries/helicoidInverse.bin'))
    assert(#bytes==33*33*129*2*4,'Invalid helicoid inverse table size')
    local data=ffi.new('float[?]',33*33*129*2)
    ffi.copy(data,bytes,#bytes)
    inverseLookup=love.filesystem.load('geometries/helicoidInverse.lua')()(data,math.sqrt,math.log,math.atan2)
end

function Helicoid:rThetaGo(position,length,direction)
    if length==0 then return {x=position.x,y=position.y},direction end
    local pitch=self.pitch
    local beta=direction-position.x
    local radius,theta,newBeta
    if math.abs(length)<=pitch*0.05 then
        radius,theta,newBeta=motion.frame(position.y/pitch,beta,length/pitch)
    else
        radius,theta,newBeta=motion.dispatch(position.y/pitch,beta,length/pitch)
    end
    -- Preserve the caller's heading winding; atan2 returns a principal angle.
    return {x=position.x+theta,y=radius*pitch},direction+theta+wrap(newBeta-beta)
end

function Helicoid:update(state,dt)
    local position=state.pos
    local direction=state.dir
    local distance=state.speed*(dt or (1/60))
    if distance==0 then
        return
    end
    local pitch=self.pitch
    local beta=direction-position.x
    local radius,theta,newBeta
    if math.abs(distance)<=pitch*0.05 then
        radius,theta,newBeta=motion.frame(position.y/pitch,beta,distance/pitch)
    else
        radius,theta,newBeta=motion.dispatch(position.y/pitch,beta,distance/pitch)
    end
    state.pos.x=state.pos.x+theta
    state.pos.y=radius*pitch
    state.dir=direction+theta+wrap(newBeta-beta)
end

function Helicoid:rThetaTo(pos1,pos2)
    local delta=pos2.x-pos1.x
    if self.period then delta=wrap(delta,0,self.period/2) end
    local angle=math.abs(delta)
    if angle==0 then return math.abs(pos2.y-pos1.y),pos1.x+(pos2.y>=pos1.y and 0 or PI) end
    local pitch=self.pitch
    local r1,r2=pos1.y/pitch,pos2.y/pitch
    -- The evaluator bounds its grid indices, so queries beyond the sampled
    -- domain extrapolate from the boundary cells without rejecting positions
    -- or clamping their radius/angular separation. Accuracy there is uncalibrated.
    local distance,beta=inverseLookup(r1,r2,angle)
    return distance*pitch,pos1.x+(delta<0 and -beta or beta)
end

function Helicoid:distance(pos1,pos2) local d=self:rThetaTo(pos1,pos2); return d end
function Helicoid:to(pos1,pos2) local _,d=self:rThetaTo(pos1,pos2); return d end

---@param geometry GeometryBase
---@param position Position
---@param linePoint1 Position
---@param dir number
---@param distanceOnLine number
---@return number|nil
---@return Position
local function lineProjectionResidual(geometry,position,linePoint1,dir,distanceOnLine)
    local point,tangent=geometry:rThetaGo(linePoint1,distanceOnLine,dir)
    -- Newton probes must stay in the positive-radius coordinate patch.
    if point.y<=0 then return nil,point end
    local distance,heading=geometry:rThetaTo(point,position)
    return distance*math.cos(heading-tangent),point
end

function Helicoid:nearestToLine(position,linePoint1,linePoint2)
    local length,dir=self:rThetaTo(linePoint1,linePoint2)
    if length<1e-10 then return {x=linePoint1.x,y=linePoint1.y} end
    local distance,towardP=self:rThetaTo(linePoint1,position)
    local origin=distance*math.cos(towardP-dir)
    local distanceOnLine=origin
    local residual,nearest=lineProjectionResidual(self,position,linePoint1,dir,distanceOnLine)
    local left,right,leftValue,rightValue
    -- Negative curvature bounds the foot between A and its tangent-plane
    -- projection. Keep this interval to prevent large Newton overshoots.
    if distanceOnLine>=0 then
        left,right,leftValue,rightValue=0,distanceOnLine,origin,residual or -distance
    else
        left,right,leftValue,rightValue=distanceOnLine,0,residual or distance,origin
    end
    if not residual then
        distanceOnLine=0
        residual,nearest=lineProjectionResidual(self,position,linePoint1,dir,distanceOnLine)
    end
    ---@cast residual number
    for _=1,self.nearestLineIterations do
        if math.abs(residual)<=0.05 then break end
        if residual>0 then left,leftValue=distanceOnLine,residual
        else right,rightValue=distanceOnLine,residual end
        local epsilon=math.max(self.pitch*0.00125,math.abs(distanceOnLine)*1e-5)
        local plus=lineProjectionResidual(self,position,linePoint1,dir,distanceOnLine+epsilon)
        local minus=lineProjectionResidual(self,position,linePoint1,dir,distanceOnLine-epsilon)
        local derivative=(plus and minus) and (plus-minus)/(2*epsilon) or -1
        local step=-residual/math.min(-1,derivative)
        step=math.max(-(right-left)/2,math.min((right-left)/2,step))
        local trial=distanceOnLine+step
        if trial<=left or trial>=right then
            trial=(left*rightValue-right*leftValue)/(rightValue-leftValue)
        end
        local nextResidual,nextPoint=lineProjectionResidual(self,position,linePoint1,dir,trial)
        -- Two explicit reductions handle a probe approaching the axis; this
        -- limits the numerical probe, not player or bullet movement.
        if not nextResidual then
            trial=(distanceOnLine+trial)/2
            nextResidual,nextPoint=lineProjectionResidual(self,position,linePoint1,dir,trial)
        end
        if not nextResidual then
            trial=(distanceOnLine+trial)/2
            nextResidual,nextPoint=lineProjectionResidual(self,position,linePoint1,dir,trial)
        end
        if nextResidual then distanceOnLine,residual,nearest=trial,nextResidual,nextPoint end
    end
    -- The extra results let segment queries classify the foot by arc length
    -- instead of subtracting several approximate geodesic distances.
    return nearest
end

function Helicoid:sideToLine(position,linePoint1,linePoint2)
    return math.sin(self:to(linePoint1,position)-self:to(linePoint1,linePoint2))>0
end

function Helicoid:distanceToSegment(position,segPoint1,segPoint2)
    local distance,onSegment=self:distanceToLine(position,segPoint1,segPoint2)
    if onSegment then return distance end
    return math.min(self:distance(position,segPoint1),self:distance(position,segPoint2))
end

-- The source canvas is conformal: (theta, asinh(r/a)), with equal scales.
-- Keep padding beyond the visible turn so seam-straddling meshes stay intact.
Helicoid.sourceScale=160
-- Leave room below v=0: the final logarithmic projection samples negative v
-- inside the r=0 reference circle. At the default radius, the canvas now
-- covers display radii down to about 1.6 pixels, beneath the center dot.
Helicoid.sourceCenter={x=640,y=512}
Helicoid.canvas=love.graphics.newCanvas(1280,1024)
Helicoid.hasPixelShader=true
Helicoid.pixelShaderCanvasClearColor={0,0,0,0}
Helicoid.projectionShader=ShaderScan:load_shader('shaders/helicoid.glsl')

function Helicoid:camera(viewer)
    viewer=viewer or G.runInfo.player
    if not self.viewConfig.following or not viewer then return 0,0 end
    local pos=viewer.kinematicState.pos
    return pos.x,viewer.viewDirection
end

function Helicoid:toScreen(position)
    local center=self:camera()
    local delta=position.x-center
    if self.period then delta=wrap(delta,0,self.period/2) end
    local y=self.sourceCenter.y+self.sourceScale*asinh(position.y/self.pitch)
    if self.period then
        -- The 4*pi cut lies outside the sampled +/-pi strip. Do not draw
        -- other lifts: those would join vertices across that off-screen cut.
        if math.abs(delta)>PI+0.75 then return {GeometryBase.Dummy} end
    end
    return {{x=self.sourceCenter.x+self.sourceScale*delta,y=y,rotation=PI/2-position.x,flip=true}}
end

function Helicoid:zoomFactorToScreen(position)
    local scale=self.sourceScale/hyp(position.y,self.pitch)
    return {scale}
end

function Helicoid:canSimpleDraw(position,radius)
    local ratio=radius/hyp(position.y,self.pitch)
    return true,math.min(64,math.max(8,math.ceil(ratio*64)))
end

function Helicoid:applyVertexShader() end

function Helicoid:applyPixelShader(viewer)
    local center,rotation=self:camera(viewer)
    local shader=self.projectionShader
    love.graphics.setShader(shader)
    shader:send('centerXY',{self.viewConfig.screenCenter.x,self.viewConfig.screenCenter.y})
    shader:send('sourceCenter',{self.sourceCenter.x,self.sourceCenter.y})
    shader:send('canvasSize',{self.canvas:getDimensions()})
    shader:send('sourceScale',self.sourceScale)
    -- The conformal annulus puts r=3.5*pitch on the outer screen radius
    -- (r=280 with the default pitch). r=0 projects at about 14% of this.
    shader:send('radius',self.radius)
    shader:send('pitch',self.pitch)
    shader:send('conformalProjection',self.viewConfig.conformalProjection==true)
    shader:send('playerAngle',center)
    shader:send('viewRotation',rotation)
end

function Helicoid:applyForegroundShader()
    local center,rotation=self:camera()
    local seam=center-rotation+PI
    local angle1,angle2=seam,seam
    -- A future player border can supply a world-space angle; no border physics here.
    local player=G.runInfo.player
    local border=player.border
    if border and border:is(Border.XYBorder) then
        ---@cast border XYBorder
        local minAngle,maxAngle=border.minx-rotation,border.maxx-rotation
        -- visible range is seam-2pi to seam.
        -- the foreground blocks angle1 to angle2, so if minAngle>seam-2pi, angle2 becomes minAngle. if maxAngle<seam, angle1 becomes maxAngle
        angle2=math.max(minAngle,seam-PI*2)+PI*2
        angle1=math.min(maxAngle,seam)
    end
    -- prevent some weird glitches from -+2pi
    angle2=math.max(angle1+0.0001,angle2)
    -- love.graphics.print('angle1='..angle1..', angle2='..angle2,100,100)
    G.CONSTANTS.USE_FOREGROUND_SHADER('HELICOID',{
        centerXY={self.viewConfig.screenCenter.x,self.viewConfig.screenCenter.y},
        radius=self.radius,angle1=angle1,angle2=angle2,
    })
end

return Helicoid
