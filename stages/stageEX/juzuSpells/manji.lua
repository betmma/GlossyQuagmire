---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-manji',
    bonusScore=50000,
    time=2400,
    hp=2400,
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(450,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local sentry=DanmakuFuncs.sentry()
        local bulletExtraUpdate={Action.ZoomIn(15,1,2),Action.FadeOut(20,true),function (self)
            if self.frame<30 then
                self.kinematicState.speed=self.kinematicState.speed*0.9
                return
            end
            if self.frame==30 then
                self.kinematicState.dir=geo:to(self.kinematicState.pos,player.kinematicState.pos)
            end
            self.kinematicState.speed=math.lerp(self.kinematicState.speed,360,0.01)
        end}
        local function warning(pos,time,size)
            Bullet{kinematicState={pos=pos,speed=0,dir=0},sprite=BulletSprites.round.yellow,lifeFrame=time,invincible=true,highlight=true,safe=true,spriteColor={1,0.5,0.5,0.5},extraUpdate={Action.FadeIn(10,false),Action.FadeOut(30,false)},size=size*4}
        end
        local laserUpdate=function (self)
            self.kinematicState.pos.x=self.any.angle0+self.any.core.any.dir
            self.kinematicState.dir=geo:to(self.kinematicState.pos,{x=self.kinematicState.pos.x,y=self.kinematicState.pos.y+10})+self.any.dir
            if sentry.removed and not self.flag then
                self.lifeFrame=self.frame+20
                self.flag=true
            end
        end
        local function spawnManjiLaser(lifeFrame)
            local prepTime=60
            local core=DanmakuFuncs.sentry()
            core.lifeFrame=lifeFrame
            core.any={dir=0}
            local angle0=player.kinematicState.pos.x
            for i=1,16 do
                local a,b=math.ceil(i/2),i%2
                local anglei=angle0+math.pi/2*a
                local rayAngle,size=0.02,1
                if b==1 then
                    rayAngle,size=0,1
                end
                local laser=GeoLaser{kinematicState={pos={x=anglei,y=180},dir=0,speed=0},rayAngle=rayAngle,size=size,meshBudget={step=60,num=4,capNum=2},lifeFrame=lifeFrame,sprite=BulletSprites.laser.yellow,invincible=true,extraUpdate={GeoLaser.presetActions.laserZoomIn(20),GeoLaser.presetActions.laserPrep(prepTime,0.5),GeoLaser.presetActions.laserZoomOut(20),laserUpdate}}
                laser.any={core=core,dir=math.pi*(b==0 and -1 or -1/2),angle0=anglei}
                if b==1 then
                    -- decorative ball at end point
                    local ball=Bullet{kinematicState={pos={x=anglei,y=180},dir=0,speed=0},lifeFrame=lifeFrame,sprite=BulletSprites.fog.yellow,highlight=true,extraUpdate={function (self)
                        self.kinematicState.pos.x=self.any.angle0+self.any.core.any.dir
                    end,Action.ZoomIn(20),Action.FadeOut(20,true),}}
                    ball.any={core=core,angle0=anglei}
                end
            end
            return core
        end
        local function lineWarning(pos1,pos2,time)
            local poses=DanmakuFuncs.midPoints(pos1,pos2,30,99)
            for index, value in ipairs(poses) do
                local ratio=index/(#poses+1)
                warning(value,time,Event.sineBackProgressFunc(ratio))
            end
        end
        local function cycle(sign,isOut)
            local pos2={x=player.kinematicState.pos.x,y=isOut and 280 or 40}
            lineWarning(boss.kinematicState.pos,pos2,120)
            SFX:play('enemyCharge')
            wait(30)
            DanmakuFuncs.moveToInTime(boss,pos2,120,Event.sineOProgressFunc)
            wait(120)
            SFX:play('enemyCharge')
            local laser2=spawnManjiLaser(300)
            Event.LoopEvent{obj=laser2,period=1,times=300,executeFunc=function (self, index, total)
                laser2.any.dir=laser2.any.dir+sign*math.pi*(isOut and 3.6 or 1)*1.25/total
                if isOut then
                    local x=player.kinematicState.pos.x
                    local x2=boss.kinematicState.pos.x+sign*math.pi*3.6*1.25/total
                    x=math.modClamp(x,x2,math.pi*2)
                    boss.kinematicState.pos.x=math.lerp(x2,x,0.05)
                else
                    boss.kinematicState.pos.x=boss.kinematicState.pos.x+sign*math.pi/total
                end
                boss.kinematicState.dir=geo:to(boss.kinematicState.pos,{x=boss.kinematicState.pos.x,y=150})
            end}
            wait(60)
            SFX:play('enemyPowerfulShot')
        end
        local spawner=BulletSpawner{lifeFrame=9999,period=5,firstPeriod=60,bulletSprite=BulletSprites.bird.yellow,spawnCircleRadius=40,spawnCircleAngle=0,bulletNumber=3,bulletLifeFrame=480,bulletSpeed=240,bulletExtraUpdate=bulletExtraUpdate}
        spawner:bindState(boss)
        Event.LoopEvent{obj=spawner,period=1,executeFunc=function ()
            spawner.spawnCircleAngle=spawner.spawnCircleAngle+math.pi/30
        end}
        local separate=0
        local spawner2=BulletSpawner{lifeFrame=9999,period=5,firstPeriod=60,bulletSprite=BulletSprites.round.orange,bulletNumber=6,angle='player',range=math.pi/4,bulletLifeFrame=180,bulletSpeed=360,bulletExtraUpdate={Action.ZoomIn(10,1,2),Action.FadeOut(20,true)},bulletEvents={function (cir,args,self)
            cir.kinematicState.dir=cir.kinematicState.dir+(args.index/self.bulletNumber<=0.5 and -1 or 1)*separate
        end}}
        spawner2:bindState(boss)
        Event.LoopEvent{obj=spawner2,period=1,executeFunc=function ()
            separate=math.pi*(1/4+math.sin(spawner2.frame/30)/12)
        end}
        for i=1,4 do
            local sign=math.mod2Sign(i)
            cycle(sign,false)
            wait(300)
            cycle(-sign,true)
            wait(420)
        end
    end
}