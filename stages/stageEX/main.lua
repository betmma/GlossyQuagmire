local borderSpeed=0
local borderTargetSpeed=0
local borderEvent
local function setBorderSpeed(speed)
    borderTargetSpeed=speed
    if not borderEvent then
        borderEvent=Event.LoopEvent{obj=G.runInfo.player,period=1,executeFunc=function ()
            borderSpeed=math.lerp(borderSpeed,borderTargetSpeed,0.05)
            local border=G.runInfo.player.border--[[@as XYBorder]]
            if border then
                border.minx=border.minx+borderSpeed
                border.maxx=border.maxx+borderSpeed
            end
        end}
    end
end

---@type OneStageDataRaw
return{
    init=function(stageKey)
        G.geometries.Helicoid.period=nil
        borderSpeed=0
        borderTargetSpeed=0
        borderEvent=nil
        setBorderSpeed(math.pi/338.8)
        G:replaceBackgroundPatternIfNot(BackgroundPattern.StageEXNil)
        local border=Border.XYBorder{minx=-math.pi,maxx=math.pi*3,miny=0,maxy=280}
        G.runInfo.player.border=border
        StageManager.commonStageInit(stageKey)
    end,
    segments={
        require"stages.stageEX.juzu", -- put it at first during development
        {
            key='EX-1',
            type='midStage',
            func=function() -- 16 bars=22.59s=1355 frames
                local geo=G.runInfo.geometry
                ---@cast geo Helicoid
                local player=G.runInfo.player
                local pos=copyTable(player.kinematicState.pos)
                local beat=math.floor(3600/170) -- 21.176->21. delay 1 frame for every 6 beats becomes 21.166 which is enough
                pos.y=pos.y-30
                for i=1,2 do
                    -- 4 bars 338.8 frames
                    --- 12 small fairies
                    local function smallFairyDieEffect(self)
                        BulletSpawner{kinematicState={pos=copyTable(self.kinematicState.pos),dir=0,speed=0},lifeFrame=20,firstPeriod=1,period=9,bulletNumber=(i-1)*2+3,range=math.pi*2,angle='player',bulletSprite=BulletSprites.rim.blue,bulletSpeed=60,bulletLifeFrame=480,bulletExtraUpdate={Action.FadeIn(20,true),Action.ZoomIn(20),Action.FadeOut(10,true),function (self)
                            self.kinematicState.speed=self.kinematicState.speed+0.5
                        end},bulletEvents={}}
                    end
                    for j=1,12 do
                        local posi={x=pos.x+math.pi*(3/4+j/12),y=pos.y}
                        local fairy=Enemy{kinematicState=copyTable{pos=posi,dir=math.pi/2,speed=0},maxhp=25,sprite=Asset.fairySprites.small.blue,lifeFrame=339+20,extraUpdate={Enemy.presetActions.fadeAndHint,Action.Finale(20)},dropItems={powerSmall=1,point=2},extraDieEffects={smallFairyDieEffect}}
                        smallFairyDieEffect(fairy)
                        fairy.extraHitRadius=16
                        wait(beat+(j%6==0 and 1 or 0))
                    end
                    --- 8 medium fairies
                    for j=1,8 do
                        local posi={x=pos.x+math.pi*(3/4+(9-j)/8),y=pos.y+math.mod2Sign(j)*50}
                        local fairy=Enemy{kinematicState=copyTable{pos=posi,dir=math.pi/2,speed=0},maxhp=60,sprite=Asset.fairySprites.medium.blue,lifeFrame=339,extraUpdate={Enemy.presetActions.fadeAndHint},dropItems={powerSmall=2,point=3}}
                        fairy.extraHitRadius=16
                        local bulletSpawner=BulletSpawner{lifeFrame=9999,period=20,bulletLifeFrame=300,firstPeriod=30,bulletNumber=(i-1)*2+3,bulletSpeed=0,angle=math.eval(0,99),bulletSprite=BulletSprites.ellipse.blue,bulletEvents={function (cir,args,self)
                            if args.index==1 then
                                self.angle=self.angle+2.4
                            end
                        end},bulletExtraUpdate={Action.FadeIn(40,true),Action.ZoomIn(80),Action.FadeOut(10,true),function (self)
                            self.kinematicState.speed=self.kinematicState.speed+1
                        end}}
                        bulletSpawner:bindState(fairy)
                        SFX:play('enemyShot2')
                        wait(10+j%2)
                    end
                    wait(339)
                    if i==1 then
                        DynamicUIObjs.showStageTitle('stageEX')
                    end
                    pos.x=pos.x+math.pi*1.5
                end
            end
        },
        {
            key='EX-2',
            type='midStage',
            func=function() -- 15 bars=21.18s=1270 frames
                -- BGM.data[BGM.currentAudio]:seek(22.59,'seconds')
                local geo=G.runInfo.geometry
                ---@cast geo Helicoid
                local player=G.runInfo.player
                local pos=copyTable(player.kinematicState.pos)
                local sprites={BulletSprites.bigRound.purple,BulletSprites.giant.purple}
                local function growUpdate(self)
                    if self.any.sentry.any.flag==self.any.index and self.any.changeTimes<2 then
                        self.any.changeTimes=self.any.changeTimes+1
                        self:changeSprite(sprites[self.any.changeTimes])
                        if self.any.changeTimes==2 then
                            self.batch=Asset.bulletHighlightBatch
                        end
                        self.size=self.size/2
                        Event.EaseEvent{obj=self,aims={size=self.size*2},duration=20,progressFunc=Event.sineOProgressFunc}
                    end
                end
                local function spawnGrow(fairy,sentry,index,round)
                    BulletSpawner{lifeFrame=3,period=4,firstPeriod=1,useRelativeAngle=true,bulletNumber=25+(round-1)*10,range=math.pi*1.2,bulletSpeed=(index-1)*40+30,bulletSprite=BulletSprites.rice.purple,angle=math.eval(0,0.1),bulletEvents={function (cir,args,self)
                        if round==2 then
                            cir.kinematicState.speed=cir.kinematicState.speed*(math.abs(args.index/self.bulletNumber*8%1-0.5)*0.2+0.8)
                        end
                        cir.any={sentry=sentry,index=index,changeTimes=0,round=round,bulletIndex=args.index/self.bulletNumber}
                    end},bulletExtraUpdate={Action.FadeIn(20,true),Action.FadeOut(20,true),growUpdate}}:bindState(fairy)
                end
                local beat=math.floor(3600/170) -- 21.176->21.
                local sevenBeats=math.floor(3600/170*7) -- 148
                local growBeats={2.5,3,3.5,9.5,10,10.5,18,19.5,21,25,25.5,26}
                for index, value in ipairs(growBeats) do
                    growBeats[index]=math.floor(3600/170*value)
                end
                for round=1,2 do -- 7.5 bars
                    local sentry=DanmakuFuncs.sentry()
                    sentry.lifeFrame=1300
                    sentry.any={index=1}
                    sentry.extraUpdate = {function (self)
                        if growBeats[self.any.index]==self.frame then
                            self.any.flag=(self.any.index-1)%3+1
                            self.any.index=self.any.index+1
                            SFX:play('enemyShot3')
                        else
                            self.any.flag=false
                        end
                    end}
                    for j=1,4 do -- 7+7+8+8 beats
                        pos=copyTable(player.kinematicState.pos)
                        local sign=math.mod2Sign(j)
                        local pos2={x=pos.x,y=140+150*sign}
                        local fairy=Enemy{kinematicState={pos=pos2,dir=geo:to(pos2,player.kinematicState.pos),speed=10},maxhp=50,sprite=Asset.fairySprites.medium.purple,lifeFrame=300,extraUpdate={Enemy.presetActions.fadeAndHint},dropItems={powerSmall=5,point=10}}
                        fairy:addHPProtection(60,999)
                        local delay={21,10,sevenBeats-31}
                        if j==3 then
                            delay[3]=delay[3]+beat
                        end
                        if j==4 then
                            delay[1]=11
                            delay[3]=delay[3]+beat+10
                        end
                        for t=1,3 do
                            spawnGrow(fairy,sentry,t,round)
                            if t==3 then
                                Event.EaseEvent{obj=fairy,easeObj=fairy.kinematicState,aims={speed=100},duration=30}
                            end
                            wait(delay[t])
                        end
                    end
                end
                -- wait(600)
            end
        },
        {
            key='EX-3',
            type='midStage',
            func=function() -- 16 bars=22.59s=1355 frames
                -- BGM.data[BGM.currentAudio]:seek(43.77,'seconds')
                local geo=G.runInfo.geometry
                ---@cast geo Helicoid
                local player=G.runInfo.player
                local pos=copyTable(player.kinematicState.pos)
                -- fairies rotating along the border
                local shootBeats={2,2.5,3,3.5,9,9.5,10,10.5,18,19.5,21,25,25.5,26}
                local vals={0,1,2,3,0,1,2,3,0,1,2,0,1,2}
                for index, value in ipairs(shootBeats) do
                    shootBeats[index]=math.floor(3600/170*value)
                end
                for round=1,2 do -- 7.5 bars
                    local bulletExtraUpdate={Action.FadeIn(20,true),Action.FadeOut(20,true),function (self)
                        self.kinematicState.speed=math.lerp(self.kinematicState.speed,round==1 and 200 or 300,0.01)
                    end}
                    local awry=round==1 and 0.008 or 0.005
                    local sprite=round==1 and BulletSprites.rice.orange or BulletSprites.flame.orange
                    local function fairyUpdate(self)
                        self.kinematicState.pos.x=self.kinematicState.pos.x+borderSpeed
                        if self.any.sentry.any.flag then
                            local dir=geo:to(self.kinematicState.pos,player.kinematicState.pos)
                            dir=math.eval(dir,self.any.sentry.any.flag*awry)
                            Bullet{kinematicState={pos=copyTable(self.kinematicState.pos),dir=dir,speed=90},sprite=sprite,highlight=true,lifeFrame=400,extraUpdate=bulletExtraUpdate}
                        end
                    end
                    local sentry=DanmakuFuncs.sentry()
                    sentry.lifeFrame=1300
                    sentry.any={index=1}
                    sentry.extraUpdate = {function (self)
                        if shootBeats[self.any.index]==self.frame then
                            self.any.flag=vals[self.any.index]
                            self.any.index=self.any.index+1
                            SFX:play('enemyShot3')
                        else
                            self.any.flag=false
                        end
                    end}
                    local duration=math.ceil(3600/170*30)
                    local function groupFairy(i)
                        local sign=math.mod2Sign(i)
                        local sign2=math.mod2Sign(math.ceil(i/2))
                        local n=20
                        for index=1,n do
                            local x=player.border--[[@as XYBorder]].minx+math.pi*4/n*(index-0.5+sign2*0.25)
                            local y=140+120*sign
                            local fairy=Enemy{kinematicState={pos={x=x,y=y},dir=0,speed=0},maxhp=20,sprite=Asset.fairySprites.small.orange,lifeFrame=duration-sentry.frame,extraUpdate={Enemy.presetActions.fadeAndHint,fairyUpdate},dropItems={powerSmall=1,point=1}}
                            fairy.any={sentry=sentry}
                        end
                    end
                    Event{obj=sentry,action=function ()
                        groupFairy(1)
                        wait(math.ceil(3600/170*7))
                        groupFairy(2)
                        wait(math.ceil(3600/170*7))
                        groupFairy(3)
                        wait(math.ceil(3600/170*8))
                        groupFairy(4)
                    end}
                    wait(duration)
                end
                wait(math.ceil(3600/170*4))
            end
        },
        require"stages.stageEX.shouji",
        {
            key='EX-4',
            type='midStage',
            skip=function ()
                setBorderSpeed(math.pi/240)
            end,
            func=function() -- 36s
                setBorderSpeed(math.pi/240)
                local geo=G.runInfo.geometry
                ---@cast geo Helicoid
                local player=G.runInfo.player
                local border=player.border
                ---@cast border XYBorder
                local pos=copyTable(player.kinematicState.pos)
                local bulletExtraUpdate={Action.FadeIn(10,true),Action.FadeOut(15,true),function (self)
                    self.kinematicState.speed=math.min(self.kinematicState.speed+0.5,120)
                end}
                local bulletExtraUpdate2={Action.FadeIn(10,true),Action.ZoomIn(20),Action.FadeOut(15,true),function (self)
                    self.kinematicState.speed=math.min(self.kinematicState.speed+0.5,240)
                    self.kinematicState.dir=self.kinematicState.dir+self.any.omega
                end}
                local warningUpdate={Action.FadeIn(10,false)}
                local fairyUpdate=function (self)
                    if (self.any.mode==0 or self.frame%6<3) and self.frame<300 then
                        Bullet{kinematicState={pos=copyTable(self.kinematicState.pos),dir=self.kinematicState.dir+math.pi/2*math.mod2Sign(math.ceil((self.frame+1)/6)),speed=0},sprite=BulletSprites.scale.green,lifeFrame=360,extraUpdate=bulletExtraUpdate}
                        SFX:play('enemyShot')
                    end
                    if self.any.mode>=1 and self.frame<300 and self.frame%12==4 then
                        Bullet{kinematicState={pos=copyTable(self.kinematicState.pos),dir=geo:to(self.kinematicState.pos,player.kinematicState.pos),speed=-60},sprite=BulletSprites.bigStar.green,lifeFrame=360,extraUpdate=bulletExtraUpdate2}.any={omega=math.eval(0,1/300)}
                        SFX:play('enemyShot2')
                    end
                    if self.frame>480 then
                        self.kinematicState.pos.x=math.lerp(self.kinematicState.pos.x,player.kinematicState.pos.x,0.002*math.smoothstep((self.frame-480)/60))
                        -- local r,theta=geo:rThetaTo(self.kinematicState.pos,player.kinematicState.pos)
                        -- self.kinematicState.dir=theta
                        -- self.kinematicState.speed=r*0.1*math.smoothstep((self.frame-480)/60)
                        return
                    end
                    local ratio=1
                    if self.frame<60 then
                        ratio=math.smoothstep(self.frame/60)
                    end
                    if self.frame>240 then
                        ratio=math.exp(-(self.frame-240)/60)
                    end
                    local x,y=self.kinematicState.pos.x,self.kinematicState.pos.y
                    local x2,y2=x+math.pi/60*ratio,140+150*math.sin(self.any.phase+self.any.omega*ratio)*(math.min(1,ratio*2.718)*0.5+0.5)
                    self.any.phase=self.any.phase+self.any.omega*ratio
                    self.kinematicState.dir=geo:to(self.kinematicState.pos,{x=x2,y=y2})
                    self.kinematicState.pos={x=x2,y=y2}
                    -- warning
                    if self.frame<240 then
                        local t=60
                        local nx,ny=x+math.pi/60*ratio*t,140+150*math.sin(self.any.phase+self.any.omega*ratio*t)
                        Bullet{kinematicState={pos={x=nx,y=ny},dir=0,speed=0},sprite=BulletSprites.cross.red,size=2,highlight=true,lifeFrame=t,safe=true,extraUpdate=warningUpdate,spriteColor={1,0.5,0.5,0.5}}
                    end
                end
                local sentry=DanmakuFuncs.sentry()
                sentry.lifeFrame=2160
                local function spawn(omega,phase,mode)
                    local pos1={x=math.max(border.minx,player.kinematicState.pos.x-math.pi),y=140+150*math.sin(phase)}
                    local fairy=Enemy{kinematicState={pos=pos1,dir=0,speed=0},maxhp=200,sprite=Asset.fairySprites.large.green,lifeFrame=sentry.lifeFrame-sentry.frame,extraUpdate={Enemy.presetActions.fadeAndHint,fairyUpdate},dropItems={powerSmall=15,point=10}}
                    fairy:addHPProtection(300,10)
                    fairy.any={mode=mode,phase=phase,omega=omega}
                    SFX:play('enemyPowerfulShot')
                end
                -- spawn(math.pi/60,math.pi/2,0)
                -- wait(480)
                spawn(math.pi/30,-math.pi/2,0)
                wait(480)
                for i=1,2 do
                    spawn(math.pi/30,math.pi*i,0)
                end
                wait(480)
                for i=1,3 do
                    spawn(math.pi/45,math.pi*2/3*i,1)
                end
                wait(480)
                for i=1,4 do
                    spawn(math.pi/60,math.pi*2/4*i,1)
                end
                wait(720)
            end
        },
        {
            key='EX-5',
            type='midStage',
            skip=function ()
                G.geometries.Helicoid.period=math.pi*4
                local player=G.runInfo.player
                local border=player.border
                ---@cast border XYBorder
                setBorderSpeed(0)
                border.minx=-99
                border.maxx=99
            end,
            func=function () -- 30s
                local geo=G.runInfo.geometry
                ---@cast geo Helicoid
                local player=G.runInfo.player
                local border=player.border
                ---@cast border XYBorder
                local duration=180
                local sentry=DanmakuFuncs.sentry()
                sentry.lifeFrame=1500
                local bulletExtraUpdate={Action.FadeIn(10,true),Action.FadeOut(15,true),function (self)
                    if not border:isInside(self.kinematicState.pos) and not self.flag then
                        self.flag=true
                        self.lifeFrame=self.frame+15
                    end
                    -- self.kinematicState.speed=math.min(self.kinematicState.speed+0.5,120)
                end}
                local function fairyUpdate(self)
                    local pos={x=self.kinematicState.pos.x,y=self.kinematicState.pos.y}
                    self.kinematicState.pos.x=self.kinematicState.pos.x+self.any.omega
                    self.any.omega=self.any.omega+self.any.beta
                    self.kinematicState.pos.y=self.kinematicState.pos.y+self.any.dy
                    if sentry.frame>240 and self.frame==self.any.t then
                        Effect.Larger{kinematicState=self.kinematicState,sprite=BulletSprites.shockwave.blue,size=2,growSpeed=-2/30,animationFrame=30,spriteTransparency=0.8}
                        BulletSpawner{--[[kinematicState=copyTable(self.kinematicState),]]period=1,lifeFrame=math.clamp(sentry.frame/1500*50-12,16,38),angle=geo:to(pos,player.kinematicState.pos),bulletNumber=1,bulletSprite=BulletSprites.bigStar.blue,bulletLifeFrame=240,bulletExtraUpdate=bulletExtraUpdate,bulletSpeed=180+self.any.side*80,highlight=true,bulletEvents={function (cir,args,self)
                            cir.spriteExtraDirection=self.spawnTimes*0.4
                            cir.spriteRotationSpeed=0.1
                        end}}:bindState(self)
                        SFX:play('EnemyShot2')
                    end
                    if self.frame%3==0 and self.frame+20<self.lifeFrame then
                        local flag=false--math.abs(self.any.omega)<0.01
                        local dir=geo:to(pos,self.kinematicState.pos)--math.modClamp(geo:to(pos,self.kinematicState.pos),geo:to(pos,player.kinematicState.pos),math.pi/3)
                        Bullet{kinematicState={pos=copyTable(self.kinematicState.pos),dir=dir,speed=0},sprite=BulletSprites.flame.blue,lifeFrame=flag and 360 or 40,extraUpdate=bulletExtraUpdate,highlight=true}
                        SFX:play('EnemyShot')
                    end
                end
                -- move from minx or maxx move to minx+duration*borderTargetSpeed+moveAngle or maxx+duration*borderTargetSpeed-moveAngle in duration then move backward until leaving border
                local function spawnFairy(side,moveAngle)
                    local durationi=duration*math.smoothstep(moveAngle/math.pi)
                    local omega0=moveAngle/durationi*2
                    local beta=-omega0/durationi
                    local x=border.minx
                    local y=math.eval(140,135)
                    local dy=math.eval(140-y,120)/durationi
                    if side==-1 then
                        x=border.maxx
                        omega0=-omega0
                        beta=-beta
                    end
                    omega0=omega0+borderTargetSpeed
                    local fairy=Enemy{kinematicState={pos={x=x,y=y},dir=0,speed=0},maxhp=20,sprite=Asset.fairySprites.small.blue,lifeFrame=durationi*2,extraUpdate={Enemy.presetActions.fadeAndHint,fairyUpdate},dropItems={powerSmall=2,point=1}}
                    fairy.any={omega=omega0,beta=beta,dy=dy,t=math.ceil(durationi),side=side}
                    fairy:addHPProtection(durationi,20)
                end
                for i=1,150 do
                    spawnFairy(math.mod2Sign(i),math.min(1,i/40)*math.pi*1.6)
                    wait(10)
                end
                G.geometries.Helicoid.period=math.pi*4
                setBorderSpeed(0)
                border.minx=-99
                border.maxx=99
                wait(300)
            end
        },
    }
}
