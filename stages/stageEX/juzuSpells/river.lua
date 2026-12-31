---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-river',
    bonusScore=50000,
    time=2400,
    hp=2400,
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(600,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local border=player.border
        ---@cast border XYBorder
        local sentry=DanmakuFuncs.sentry()
        Event{obj=sentry,action=function ()
            wait(120)
            for i=1,9999 do
                local p=geo:rThetaGo(player.kinematicState.pos,200,player.viewDirection-math.pi/2)
                p.y=math.clamp(p.y,border.miny,border.maxy)
                local p2=boss.kinematicState.pos
                local r,to=geo:rThetaTo(p2,p)
                boss.kinematicState.pos=geo:rThetaGo(p2,math.min(r*0.01,2),to)
                wait()
            end
        end}
        -- Develop the channel on a plane at the midstream angular scale.
        local radius=140
        local scale=math.sqrt(radius^2+geo.pitch^2)
        local length=4*math.pi*scale
        local width,decay,mobility=22,20,26
        local river={}
        local function delta(x)
            return x-length*math.floor(x/length+0.5)
        end
        local clean=function (self)
            if self.kinematicState.pos.y>350 then
                self:remove()
            end
        end
        local initExtraUpdate={Action.ZoomIn(30),Action.FadeIn(120,true),Action.ZoomOut(15),clean}
        local extraUpdate={Action.ZoomOut(15),clean}
        local function node(x,y,frame,first)
            x=x%length
            local bullet=Bullet{
                kinematicState={pos={x=x/scale,y=y},dir=0,speed=0},
                lifeFrame=self.time-frame,sprite=BulletSprites.bigRound.purple,
                extraUpdate=first and initExtraUpdate or extraUpdate,highlight=true
            }
            return {x=x,y=y,bullet=bullet}
        end

        -- Howard & Knutson (1984). Store each incoming edge, including
        -- the closing edge, in the local unwrapped coordinates.
        local function migrate(dt)
            local n=#river
            local a=river[n]
            for i=1,n do
                local p=river[i]
                p.ex,p.ey=delta(p.x-a.x),p.y-a.y
                p.ds=math.sqrt(p.ex^2+p.ey^2)
                a=p
            end
            local sum,weight=0,0
            local broad,broadWeight=0,0
            for i=1,n do
                local p,b=river[i],river[i%n+1]
                local tx,ty=p.ex+b.ex,p.ey+b.ey
                local chord=math.max(math.sqrt(tx^2+ty^2),0.001)
                local curvature=2*(p.ex*b.ey-p.ey*b.ex)/math.max(p.ds*b.ds*chord,0.001)
                p.tx,p.ty=tx/chord,ty/chord
                p.retain=math.exp(-p.ds/decay)
                p.source=curvature*(1-p.retain)
                sum=sum*p.retain+p.source
                weight=weight*p.retain+1-p.retain
                p.longRetain=math.exp(-p.ds/(3*decay))
                p.longSource=curvature*(1-p.longRetain)
                broad=broad*p.longRetain+p.longSource
                broadWeight=broadWeight*p.longRetain+1-p.longRetain
                p.curvature=curvature
            end
            -- Solve for the periodic upstream average before applying it.
            -- Every node sees the same kernel, even across x=0.
            sum=sum/weight
            broad=broad/broadWeight
            for i=1,n do
                local p,b=river[i],river[i%n+1]
                sum=sum*p.retain+p.source
                broad=broad*p.longRetain+p.longSource
                -- Spell adaptation: subtract the broad upstream trend so
                -- tighter bends grow without driving a whole reach outward.
                local rate=math.clamp(mobility*(2.5*(sum-broad*DSWITCH{1,0.8})-p.curvature),-1,1)
                -- Slide along the tangent to even out local sample spacing.
                local slide=0.4*(b.ds-p.ds)
                p.x=(p.x+dt*(rate*p.ty+slide*p.tx))%length
                p.y=math.clamp(p.y+dt*(-rate*p.tx+slide*p.ty),border.miny+width,border.maxy-width)
            end
        end

        local function burst(first,count)
            SFX:play('enemyShot2')
            local n=#river
            local origin=river[first].x
            Effect.Larger{kinematicState={pos=river[first].bullet.kinematicState.pos,dir=0,speed=0},sprite=BulletSprites.shockwave.magenta,size=0,growSpeed=0.1,animationFrame=30,spriteTransparency=0.8}
            local x,y=0,0
            for k=1,count do
                local p=river[(first+k-1)%n+1]
                x,y=x+delta(p.x-origin),y+p.y
            end
            x,y=origin+x/count,y/count
            local index=first+1
            for k=1,count do
                if index>#river then index=1 end
                local p=table.remove(river,index)
                local bullet=p.bullet
                if not bullet.removed then
                    local state=bullet.kinematicState
                    local tangential=delta(p.x-x)*math.sqrt(p.y^2+geo.pitch^2)/scale
                    state.dir=state.pos.x+math.atan2(tangential,p.y-y)
                    state.speed=105
                    bullet.lifeFrame=bullet.frame+240
                    bullet.batch=BulletBatch
                end
            end
        end

        local function cutoff()
            local n=#river
            local x,s,longest=0,0,0
            local prev=river[n]
            for i=1,n do
                local p=river[i]
                local dx=delta(p.x-prev.x)
                local ds=math.sqrt(dx^2+(p.y-prev.y)^2)
                x,s=x+dx,s+ds
                p.unwrapped,p.arc=x,s
                longest=math.max(longest,ds)
                prev=p
            end
            for i=1,n do
                local a=river[i]
                local k=2
                while k<n do
                    local b=river[(i+k-1)%n+1]
                    local dx=b.unwrapped-a.unwrapped
                    local path=b.arc-a.arc
                    if i+k>n then
                        dx,path=dx+length,path+s
                    end
                    -- A detachable loop has zero winding. The complementary
                    -- path winds once and must remain the main channel.
                    local gap=math.sqrt(dx^2+(b.y-a.y)^2)
                    if path>6*width and gap<width then
                        burst(i,k-1)
                        return
                    end
                    -- Each edge can close the gap by at most its own length.
                    k=k+math.max(1,math.ceil(math.max(gap-width,6*width-path)/longest))
                end
            end
        end

        Event{obj=sentry,action=function ()
            -- Integer harmonics seed unequal bends without a seam or duplicate endpoint.
            local a,b,c=math.random(12,24),math.random(6,12),math.random(4,8)
            for i=0,239 do
                local t=2*math.pi*i/240
                local y=radius+a*math.sin(12*t)+b*math.sin(15*t)+c*math.cos(5*t)
                river[i+1]=node(length*i/240,y,0,true)
            end
            for frame=0,self.time-1 do
                local val=math.smoothstep(frame/600)*DSWITCH{2,1,1}+1
                local step=math.ceil(val)
                for s=1,step do migrate(val/step) end
                for _,p in ipairs(river) do
                    local pos=p.bullet.kinematicState.pos
                    pos.x,pos.y=p.x/scale,p.y
                end
                if frame%3==0 then
                    cutoff()
                    -- Fill stretched segments without moving distant bullets.
                    for i=#river,1,-1 do
                        local a,b=river[i],river[i%#river+1]
                        local dx,dy=delta(b.x-a.x),b.y-a.y
                        if dx^2+dy^2>14^2 then
                            table.insert(river,i+1,node(a.x+dx/2,a.y+dy/2,frame))
                        end
                    end
                end
                wait()
            end
        end}
    end
}
