---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-lovi',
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
            self.kinematicState.speed=math.lerp(self.kinematicState.speed,120,0.005)
        end}
        local function warning(pos,time,size)
            Bullet{kinematicState={pos=pos,speed=0,dir=0},sprite=BulletSprites.round.red,lifeFrame=time,invincible=true,highlight=true,safe=true,spriteColor={1,0.5,0.5,0.5},extraUpdate={Action.FadeIn(10,false),Action.FadeOut(30,false)},size=size*4}
        end
        local function showArrow(pos,dir0,sign)
            local posi,diri
            for i=1,25 do
                posi,diri=geo:rThetaGo(pos,100,dir0+i*math.pi/30*sign)
                warning(posi,90,0.5)
            end
            -- head
            diri=diri+math.pi/2*sign
            for side=-1,1,2 do
                for j=1,4 do
                    local posj=geo:rThetaGo(posi,15*j,diri+math.pi*2/3*side)
                    warning(posj,90,0.5)
                end
            end
        end
        local function spawnSweepLaser(lifeFrame,arrowSign,bulletSign)
            bulletSign=bulletSign or arrowSign
            local prepTime=60
            local laser=GeoLaser{rayAngle=0.08,size=0.1,meshBudget={step=50,num=20,capNum=2},lifeFrame=lifeFrame,sprite=BulletSprites.laser.red,invincible=true,extraUpdate={GeoLaser.presetActions.laserZoomIn(20),GeoLaser.presetActions.laserPrep(prepTime,0.5),GeoLaser.presetActions.laserZoomOut(20),function (self)
                self.kinematicState.pos=boss.kinematicState.pos
                self.kinematicState.dir=boss.kinematicState.dir+self.any.dir
                if sentry.removed and not self.flag then
                    self.lifeFrame=self.frame+20
                    self.flag=true
                end
                if self.frame==prepTime then
                    SFX:play('enemyPowerfulShot')
                end
                if self.frame>prepTime and self.frame%5==0 then
                    -- spawn bullets along laser until reaches edge
                    local step=40
                    Event{obj=sentry,action=function ()
                        local pos1,dir1=copyTable(self.kinematicState.pos),self.kinematicState.dir
                        local count=1
                        while player.border:isInside(pos1) do
                            SFX:play('enemyShot2')
                            Bullet{kinematicState={pos=pos1,dir=dir1+math.pi/2*bulletSign,speed=0},sprite=BulletSprites.crystal.red,lifeFrame=360,highlight=true,extraUpdate=bulletExtraUpdate}--dir1+math.pi+math.mod2Sign(count)*0.1
                            wait(1)
                            pos1,dir1=geo:rThetaGo(pos1,step,dir1)
                            count=count+1
                        end
                    end}
                end
            end}}
            laser.any={dir=0}
            Event{obj=laser,action=function ()
                showArrow(boss.kinematicState.pos,boss.kinematicState.dir+laser.any.dir,arrowSign)
            end}
            return laser
        end
        local function lineWarning(pos1,pos2,time)
            local poses=DanmakuFuncs.midPoints(pos1,pos2,30,99)
            for index, value in ipairs(poses) do
                local ratio=index/(#poses+1)
                warning(value,time,Event.sineBackProgressFunc(ratio))
            end
        end
        local function bigCycle(sign)
            local pos2={x=player.kinematicState.pos.x+math.pi/2*sign,y=10}
            lineWarning(boss.kinematicState.pos,pos2,90)
            wait(30)
            DanmakuFuncs.moveToInTime(boss,pos2,90,Event.sineOProgressFunc)
            wait(90)
            boss.kinematicState.dir=geo:to(boss.kinematicState.pos,{x=boss.kinematicState.pos.x,y=150})
            local laser2=spawnSweepLaser(300,-sign,sign) -- bullets go backwards
            laser2.any.dir=math.pi/3*sign
            wait(60)
            Event.EaseEvent{obj=laser2,easeObj=laser2.any,aims={dir=-laser2.any.dir},duration=270,progressFunc=Event.sineIProgressFunc}
            Event.LoopEvent{obj=laser2,period=1,times=270,executeFunc=function (self, index, total)
                local val=index/total
                local nval=(index+1)/total
                boss.kinematicState.pos.x=boss.kinematicState.pos.x-sign*math.pi*4*(math.smoothstep(nval)-math.smoothstep(val))
                boss.kinematicState.dir=geo:to(boss.kinematicState.pos,{x=boss.kinematicState.pos.x,y=150})
            end}
        end
        for i=1,4 do
            local sign=math.mod2Sign(i)
            -- move to player angle
            local pos={x=player.kinematicState.pos.x,y=140}
            lineWarning(boss.kinematicState.pos,pos,120)
            DanmakuFuncs.moveToInTime(boss,pos,120,Event.sineIOProgressFunc)
            wait(120)
            -- small cycle
            boss.kinematicState.dir=geo:to(boss.kinematicState.pos,{x=boss.kinematicState.pos.x,y=150})-math.pi*sign
            local laser=spawnSweepLaser(240,sign)
            wait(60)
            Event.EaseEvent{obj=laser,easeObj=laser.any,aims={dir=math.pi*2*sign},duration=180,progressFunc=Event.sineIProgressFunc}
            wait(90)
            -- big cycle
            bigCycle(sign)
            wait(240)
            -- reverse big cycle
            bigCycle(-sign)
            wait(420)
        end
    end
}