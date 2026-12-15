---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-dubhe',
    bonusScore=30000,
    time=1800,
    hp=1600,
    condition={players={KOTOBA=true}},
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(450,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local iN=12
        local jNum=4
        local waitFrames=6
        local period=iN*waitFrames
        local half=period*2*4
        local bulletUpdate={Action.ZoomIn(period),Action.ZoomOut(period),function (self)
            local core,angle,r=self.any.core,self.any.angle,self.any.r
            self.kinematicState.pos,self.kinematicState.dir=geo:rThetaGo(core.kinematicState.pos,r,angle+core.kinematicState.dir)
            local t=self.frame
            local sign=core.frame>half and -1 or 1
            local dr=math.abs(math.cos(t/period*math.pi))*2
            self.any.r=r+dr*sign
        end}
        local function spawnCore(color)
            local core=DanmakuFuncs.sentry(boss.kinematicState.pos)
            core.lifeFrame=half*2
            core.kinematicState.dir=geo:to(core.kinematicState.pos,{x=core.kinematicState.pos.x+math.pi*2,y=50})
            Event.EaseEvent{obj=core,easeObj=core.kinematicState,aims={speed=120},duration=half*1.2,progressFunc=Event.sineBackProgressFunc}
            local decoration=Bullet{sprite=BulletSprites.lotus.blue,lifeFrame=core.lifeFrame,highlight=true,spriteTransparency=0.4,safe=true,invincible=true,extraUpdate={Action.ZoomIn(period),Action.ZoomOut(period)}}
            decoration:bindState(core)
            local angle0=math.eval(0,9)
            for i=1,60 do
                local angle=angle0+i*math.pi*2/iN
                for j=1,jNum do
                    local anglej=angle+j*math.pi*2/iN/jNum/1.5
                    local bullet=Bullet{sprite=BulletSprites.crossRim[color],lifeFrame=half*2-core.frame*2,size=2,extraUpdate=bulletUpdate,highlight=true}
                    bullet.any={core=core,angle=anglej,r=0}
                end
                SFX:play('enemyShot')
                wait(waitFrames)
            end
        end
        local sentry=DanmakuFuncs.sentry()
        for i=1,6 do
            Event{obj=sentry,action=function ()
                SFX:play('enemyPowerfulShot')
                spawnCore(i%2==1 and 'blue' or 'cyan')
            end}
            Event{obj=sentry,action=function ()
                wait(half)
                SFX:play('enemyShot4')
            end}
            wait(half*1.2)
        end
    end
}