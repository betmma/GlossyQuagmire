---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-tianying',
    bonusScore=30000,
    time=1800,
    hp=1600,
    condition={players={MARISA=true}},
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(600,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local border=player.border
        ---@cast border XYBorder
        local sentry=DanmakuFuncs.sentry()
        sentry.lifeFrame=1800
        sentry:bindState(boss)
        local bulletUpdate={Action.ZoomIn(10,1,2,true),Action.FadeIn(10,true),Action.ZoomOut(20),function (self)
            self.kinematicState.speed=math.lerp(self.kinematicState.speed,200,0.005)
        end}
        local offset=0
        Event.LoopEvent{obj=sentry,period=60,firstPeriod=60,executeFunc=function (self, index, total)
            SFX:play('enemyShot2')
            local bulletSpawner=BulletSpawner{kinematicState={pos={x=border.minx,y=280},dir=0,speed=0},lifeFrame=400,period=2,bulletNumber=1,angle=0,bulletSprite=BulletSprites.flame.red,highlight=true,bulletLifeFrame=400,bulletSpeed=30,bulletExtraUpdate=bulletUpdate}
            local spawnerBullet=Bullet{sprite=BulletSprites.giant.red,highlight=true,lifeFrame=bulletSpawner.lifeFrame,extraUpdate={Action.ZoomIn(20),Action.FadeIn(15,true),Action.ZoomOut(20)}}
            spawnerBullet:bindState(bulletSpawner)
            Event.LoopEvent{obj=bulletSpawner,period=1,executeFunc=function ()
                bulletSpawner.kinematicState.pos.x=bulletSpawner.kinematicState.pos.x+math.pi/90
                local pos=bulletSpawner.kinematicState.pos
                bulletSpawner.kinematicState.dir=geo:to(pos,{x=pos.x+0.1,y=pos.y})
                local period=20
                local t=(bulletSpawner.frame%period)/period
                bulletSpawner.angle=geo:to(pos,{x=pos.x+offset,y=20})
                bulletSpawner.bulletNumber=t<0.5 and 1 or 0
                bulletSpawner.bulletSpeed=30+(1-math.abs(0.25-t)*4)*((offset-1)*15)
                local color=(math.ceil(bulletSpawner.frame/period)+index)%2==1 and 'red' or 'purple'
                bulletSpawner.bulletSprite=BulletSprites.flame[color]
                spawnerBullet:changeSpriteColor(color)
            end}
        end}
        Event.LoopEvent{obj=sentry,period=1,executeFunc=function (self)
            offset=(2-math.cos(sentry.frame/180))
        end}
    end
}