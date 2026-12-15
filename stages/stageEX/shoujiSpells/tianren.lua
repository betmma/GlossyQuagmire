---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-tianren',
    bonusScore=30000,
    time=1800,
    hp=1600,
    condition={players={REIMU=true}},
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(450,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local sentry=DanmakuFuncs.sentry()
        sentry:bindState(boss)
        local bulletUpdate={Action.ZoomIn(20),function (self)
            if self.kinematicState.pos.y>280 and not self.flag then
                self.flag=true
                SFX:play('enemyShot3')
                self.kinematicState.dir=self.kinematicState.dir+math.pi+math.eval(0,1.5)
            elseif not self.flag then
                self.kinematicState.speed=self.kinematicState.speed+2
            end
        end}
        Event.LoopEvent{obj=sentry,period=300,firstPeriod=60,executeFunc=function (self, index, total)
            SFX:play('enemyCharge')
            local pos=copyTable(player.kinematicState.pos)
            pos.x=pos.x+math.pi/2
            pos.y=0
            local warningNum=5
            for i=1,warningNum do
                i=i-warningNum/2-0.5
                local posj={x=pos.x+i*math.pi/9,y=pos.y}
                local warningBullet=Bullet{kinematicState={pos=copyTable(posj),dir=geo:to(posj,{x=posj.x,y=30}),speed=240},lifeFrame=120,sprite=BulletSprites.flame.orange,spriteColor={1,0.3,0.3,0.4},safe=true,extraUpdate={Action.Trail(120,12)},size=3,highlight=true}
            end
            Event{obj=sentry,action=function ()
                wait(60)
                SFX:play('enemyPowerfulShot')
                for i=1,10 do
                    for j=1,i do
                        j=j-i/2-0.5
                        local posj={x=pos.x+j*math.pi/18,y=pos.y}
                        local dir=geo:to(posj,{x=posj.x,y=30})
                        Bullet{kinematicState={pos=posj,dir=dir,speed=40},lifeFrame=600,sprite=BulletSprites.stone.orange,extraUpdate=bulletUpdate}
                    end
                    SFX:play('enemyShot',nil,2)
                    wait(6)
                end
            end}
        end}
        BulletSpawner{lifeFrame=9999,bulletNumber=3,bulletSpeed=280,bulletSprite=BulletSprites.bigRound.orange,highlight=true,period=5,firstPeriod=120,range=math.pi/2,angle=math.eval(0,9),bulletEvents={function (cir,args,self)
            if args.index==1 then
                self.angle=self.angle+math.pi/18
            end
        end},bulletExtraUpdate={Action.ZoomIn(20),Action.ZoomOut(20),function (self)
            self.kinematicState.speed=math.lerp(self.kinematicState.speed,70,0.005)
        end},bulletLifeFrame=300}:bindState(boss)
        BulletSpawner{lifeFrame=9999,bulletNumber=3,bulletSpeed=240,bulletSprite=BulletSprites.bigRound.yellow,highlight=true,period=5,firstPeriod=240,range=math.pi/2,angle=math.eval(0,9),bulletEvents={function (cir,args,self)
            if args.index==1 then
                self.angle=self.angle-math.pi/24
            end
        end},bulletExtraUpdate={Action.ZoomIn(20),Action.ZoomOut(20),function (self)
            self.kinematicState.speed=math.lerp(self.kinematicState.speed,50,0.005)
        end},bulletLifeFrame=300}:bindState(boss)
    end
}