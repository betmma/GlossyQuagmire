---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-rope',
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
        local function warning(pos,time,size)
            Bullet{kinematicState={pos=pos,speed=0,dir=0},sprite=BulletSprites.lightRound.red,lifeFrame=time,invincible=true,highlight=true,safe=true,spriteColor={1,0.5,0.5,0.5},extraUpdate={Action.ZoomIn(20),Action.ZoomOut(20)},size=size}
        end
        --- rope shape functions in R^2. cover x span of 2pi from t=0 to 1
        local ropefs={
            -- 12 small cycles on horizontal line
            function (t)
                local n=12
                local x=t*math.pi*2
                local u=(t*n)%1
                if u<0.2 or u>0.8 then
                    return {x=x,y=140}
                end
                local a=(u-0.2)/0.6*math.pi*2
                local sign=math.floor(t*n)%2==0 and 1 or -1
                return {
                    x=x+0.45*math.sin(a),
                    y=140+sign*35*(1-math.cos(a))
                }
            end,
            -- Alternating Top/Bottom Loops. x:y=2:1 Lissajous
            function (t)
                local n=10
                local phase=t*n*math.pi
                return {x=t*math.pi*2+math.sin(phase*2),y=140*(1+math.sin(phase))}
            end,
            -- Overlapping Coils
            function (t)
                local n=7
                local phase=t*n*math.pi*2
                return {x=t*math.pi*2+math.sin(phase),y=140*(1+math.cos(phase))}
            end,
            -- @s
            function (t)
                local n=4
                local cycles=2
                local rm=0.1
                local div,mod=math.ceil(t*n),t*n%1
                local centerX=math.pi*2/n*(div-0.5)
                local edge=0.1
                if mod<edge then
                    return{x=centerX+(mod/edge-1)*math.pi/n,y=140*(1+(div%2==1 and 1 or rm))}
                end
                if mod>1-edge then
                    mod=1-mod
                    return{x=centerX-(mod/edge-1)*math.pi/n,y=140*(1+(div%2==0 and 1 or rm))}
                end
                local ratio=(mod-edge)/(1-edge*2)
                local down=geo:to({x=centerX,y=140},{x=centerX,y=150})
                local angle=down+ratio*math.pi*2*cycles
                local r=140*(div%2==1 and 1-ratio*(1-rm) or rm+ratio*(1-rm))
                return geo:rThetaGo({x=centerX,y=140},r,angle)--{x=centerX+r*math.cos(angle),y=centerX+r*math.sin(angle)}
            end
        }

        local ropes={}
        local len=20
        for index, value in ipairs(ropefs) do
            local points0={}
            for i = 1, 1000 do
                points0[i]=value((i-0.5)/1000)
            end
            local dists={0}
            for i=1, #points0-1 do
                dists[i+1]=dists[i]+geo:distance(points0[i],points0[i+1])
            end
            local output={points0[1]}
            local count=math.ceil(dists[#points0]/len)
            local len2=dists[#points0]/count
            local j = 1
            for k = 1, count do
                local target = k * len2
                while j + 2 <= #dists and dists[j + 1] < target do
                    j = j + 1
                end
                local span = dists[j + 1] - dists[j]
                local t = (target - dists[j]) / span
                local p1,p2=points0[j],points0[j+1]
                output[#output + 1] = math.lerpTable(p1,p2,t)
            end
            ropes[index]=output
        end
        local extraUpdate={Action.FadeIn(20,true),Action.FadeOut(20,true)}
        local turn=function (self)
            self.kinematicState.dir=self.kinematicState.dir+self.any.omega
        end
        local function burst(pos,color)
            SFX:play('enemyShot2')
            Bullet{lifeFrame=20,sprite=BulletSprites.giant.red,extraUpdate={Action.FadeIn(10,false),Action.ZoomOut(20)},safe=true,highlight=true,kinematicState={pos=pos,dir=0,speed=0}}
            Effect.Larger{kinematicState={pos=pos,dir=0,speed=0},sprite=BulletSprites.shockwave.red,size=0,growSpeed=0.1,animationFrame=30,spriteTransparency=0.8}
            local sign=math.randomSign()
            BulletSpawner{kinematicState={pos=pos,dir=0,speed=0},period=15,lifeFrame=20,bulletNumber=50,angle='player',bulletSprite=BulletSprites.scale.white,range=0,bulletSpeed=100,bulletLifeFrame=300,bulletExtraUpdate={Action.ZoomIn(25),Action.FadeOut(15,true),turn},bulletEvents={function (cir,args,self)
                cir.spriteColor=color
                local index=args.index/self.bulletNumber
                local speed,dir=cir.kinematicState.speed,cir.kinematicState.dir
                local vx,vy=speed,0
                local phase,layer=index*math.pi*4,math.ceil(index*2-1)
                vx=vx+50*(1+layer*0.1)*math.cos(phase)
                vy=vy+80*(1+layer*0.1)*math.sin(phase)
                cir.kinematicState.speed,cir.kinematicState.dir=math.xy2rTheta(vx,vy)
                cir.kinematicState.dir=cir.kinematicState.dir+dir
                cir.any={omega=sign*0.005}
            end}}
        end
        local function spawnRope(i)
            local points=ropes[i]
            local lastPoses={}
            local x0=player.kinematicState.pos.x-math.pi+math.eval(0,0.2)
            local objs={}
            for index, value in ipairs(points) do
                local pos={x=value.x+x0,y=value.y}
                local r,g,b=math.hsvToRgb(index/120,0.5,1)
                warning(pos,40,1)
                if index%6==0 then
                    SFX:play('enemyShot')
                    wait()
                end
            end
            for index, value in ipairs(points) do
                local pos={x=value.x+x0,y=value.y}
                lastPoses[index]=copyTable(pos)
                local r,g,b=math.hsvToRgb(index/120,0.5,1)
                objs[index]=Bullet{kinematicState={pos=pos,dir=0,speed=0},lifeFrame=900,sprite=BulletSprites.rim.white,extraUpdate=extraUpdate,spriteColor={r,g,b,1}}
                if index%6==0 then
                    SFX:play('enemyShot')
                    wait()
                end
            end
            local n=#lastPoses
            local d=0.96
            local lastBurst=0
            for t=1,880 do
                wait()
                for k=2,n-1 do
                    local pos,prev=objs[k].kinematicState.pos,lastPoses[k]
                    local vx,vy=pos.x-prev.x,pos.y-prev.y
                    lastPoses[k].x,lastPoses[k].y=pos.x,pos.y
                    pos.x,pos.y=pos.x+vx*d,pos.y+vy*d
                end
                lastPoses[1]=copyTable(objs[1].kinematicState.pos)
                local pull=math.pi/50*math.smoothstep(t/60)
                objs[1].kinematicState.pos.x=objs[1].kinematicState.pos.x-pull
                objs[n].kinematicState.pos.x=objs[n].kinematicState.pos.x+pull
                for it=1,10 do
                    local a,b,c=1,n-1,1
                    if it%2==0 then
                        a,b,c=n-1,1,-1
                    end
                    for k=a,b,c do
                        pos,pos2=objs[k].kinematicState.pos,objs[k+1].kinematicState.pos
                        local dx,dy=pos2.x-pos.x,pos2.y-pos.y
                        local dist=geo:distance(pos,pos2)
                        local diff=(dist-len)/dist
                        local w0=k==1 and 0 or 1
                        local w1=k==n-1 and 0 or 1
                        local ws=w0+w1
                        pos.x,pos.y=pos.x+dx*diff*w0/ws,pos.y+dy*diff*w0/ws
                        pos2.x,pos2.y=pos2.x-dx*diff*w1/ws,pos2.y-dy*diff*w1/ws
                    end
                end
                for k=2,n-1 do
                    -- loop break detection
                    local p1,p2,p3,p4,p5,p6=objs[k-1].kinematicState.pos,objs[k].kinematicState.pos,objs[k+1].kinematicState.pos,lastPoses[k-1],lastPoses[k],lastPoses[k+1]
                    local a1=geo:to(p2,p1)
                    local a2=geo:to(p2,p3)
                    local a3=geo:to(p5,p4)
                    local a4=geo:to(p5,p6)
                    a1=math.modClamp(a1,a2)
                    a3=math.modClamp(a3,a4)
                    if math.angleDiff(a1,a2)<math.pi/2 and (a1-a2)*(a3-a4)<0 then
                        burst(p2,objs[k].spriteColor)
                        lastBurst=t
                    end
                end
                if t>180 and (t>lastBurst+120 or geo:distance(objs[1].kinematicState.pos,lastPoses[1])<1) then
                    break
                end
            end
            for i,obj in ipairs(objs) do
                obj.lifeFrame=obj.frame+20
            end
        end
        local index=math.random(1,#ropefs)
        for i=1,6 do
            spawnRope(index)
            index=(index-1+math.random(1,#ropefs-1))%#ropefs+1
        end
    end
}