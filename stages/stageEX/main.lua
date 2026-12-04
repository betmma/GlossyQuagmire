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
                    pos.x=pos.x+math.pi
                end
            end
        },
        {
            key='EX-2',
            type='midStage',
            func=function() -- -- 16 bars=22.59s=1355 frames
                local geo=G.runInfo.geometry
                ---@cast geo Helicoid
                local player=G.runInfo.player
                local pos=copyTable(player.kinematicState.pos)
                wait(60)
                wait(600)
            end
        },
    }
}
