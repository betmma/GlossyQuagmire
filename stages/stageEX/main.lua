---@type OneStageDataRaw
return{
    init=function(stageKey)
        G:replaceBackgroundPatternIfNot(BackgroundPattern.Empty)
        StageManager.commonStageInit(stageKey)
    end,
    segments={
        {
            key='EX-1',
            type='midStage',
            func=function() -- 20s
                local geo=G.runInfo.geometry
                ---@cast geo Helicoid
                local player=G.runInfo.player
                local pos=copyTable(player.kinematicState.pos)
                wait(60)
                local function dieEffect(self)
                    BulletSpawner{kinematicState={pos=copyTable(self.kinematicState.pos),dir=0,speed=0},spawnSFX='enemyShot2',lifeFrame=30,firstPeriod=1,period=9,bulletNumber=7,range=math.pi*2,angle='player',bulletSprite=BulletSprites.giant.blue,bulletSpeed=60,bulletLifeFrame=480,bulletExtraUpdate={Action.ZoomIn(10),Action.FadeOut(10,true),function (self)
                        self.kinematicState.speed=self.kinematicState.speed+0.5
                    end},bulletEvents={}}
                end
                for i=1,24 do
                    local posi={x=pos.x+math.pi*(1/2+i/12),y=pos.y}
                    local fairy=Enemy{kinematicState=copyTable{pos=posi,dir=math.pi/2,speed=0},maxhp=20,sprite=Asset.fairySprites.small.blue,lifeFrame=600,extraUpdate={Enemy.presetActions.fadeAndHint,Action.Finale(20)},dropItems={powerSmall=5},extraDieEffects={dieEffect}}
                    wait(10)
                end
                wait(99999)
                
                DynamicUIObjs.showStageTitle('stageEX')
                wait(300)
            end
        },
    }
}
