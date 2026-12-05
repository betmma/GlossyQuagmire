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
        borderSpeed=0
        borderTargetSpeed=0
        borderEvent=nil
        setBorderSpeed(math.pi/338.8)
        G:replaceBackgroundPatternIfNot(BackgroundPattern.Empty)
        local border=Border.XYBorder{minx=-math.pi,maxx=math.pi*3,miny=0,maxy=280}
        G.runInfo.player.border=border
        StageManager.commonStageInit(stageKey)
    end,
    segments={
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
                        wait(beat+(j%6==0 and 1 or 0))
                    end
                    --- 8 medium fairies
                    for j=1,8 do
                        local posi={x=pos.x+math.pi*(3/4+(9-j)/8),y=pos.y+math.mod2Sign(j)*50}
                        local fairy=Enemy{kinematicState=copyTable{pos=posi,dir=math.pi/2,speed=0},maxhp=60,sprite=Asset.fairySprites.medium.blue,lifeFrame=339,extraUpdate={Enemy.presetActions.fadeAndHint},dropItems={powerSmall=2,point=3}}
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
                BGM.data[BGM.currentAudio]:seek(22.59,'seconds')
                local geo=G.runInfo.geometry
                ---@cast geo Helicoid
                local player=G.runInfo.player
                local pos=copyTable(player.kinematicState.pos)
                local sprites={BulletSprites.bigRound.purple,BulletSprites.giant.purple}
                local function growUpdate(self)
                    if self.any.sentry.any.flag==self.any.index and self.any.changeTimes<2 then
                        self.any.changeTimes=self.any.changeTimes+1
                        if self.any.round==2 and (self.any.bulletIndex-0.5)^2>0.15 then
                            self.kinematicState.dir=geo:to(self.kinematicState.pos,player.kinematicState.pos)
                            local speed=self.kinematicState.speed
                            self.kinematicState.speed=0
                            Event.EaseEvent{obj=self,easeObj=self.kinematicState,aims={speed=speed},duration=40,progressFunc=Event.sineOProgressFunc}
                            self:changeSprite(BulletSprites.ellipse.red)
                        else
                            self:changeSprite(sprites[self.any.changeTimes])
                            if self.any.changeTimes==2 then
                                self.batch=Asset.bulletHighlightBatch
                            end
                        end
                        self.size=self.size/2
                        Event.EaseEvent{obj=self,aims={size=self.size*2},duration=20,progressFunc=Event.sineOProgressFunc}
                    end
                end
                local function spawnGrow(fairy,sentry,index,round)
                    BulletSpawner{lifeFrame=3,period=4,firstPeriod=1,useRelativeAngle=true,bulletNumber=25,range=math.pi*1.2,bulletSpeed=(index-1)*40+30,bulletSprite=BulletSprites.rice.purple,angle=math.eval(0,0.1),bulletEvents={function (cir,args,self)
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
                    for j=1,4 do -- 7+7+8+8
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
    }
}
