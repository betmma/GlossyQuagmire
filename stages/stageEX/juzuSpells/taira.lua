---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-taira',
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
        local function warning(pos,time,size)
            Bullet{kinematicState={pos=pos,speed=0,dir=0},sprite=BulletSprites.round.magenta,lifeFrame=time,invincible=true,highlight=true,safe=true,spriteColor={1,0.5,1,0.5},extraUpdate={Action.FadeIn(10,false),Action.FadeOut(30,false)},size=size*4}
        end
        local function lineWarning(pos1,pos2,time)
            local poses=DanmakuFuncs.midPoints(pos1,pos2,30,99)
            for index, value in ipairs(poses) do
                local ratio=index/(#poses+1)
                warning(value,time,Event.sineBackProgressFunc(ratio))
            end
        end
        local bulletExtraUpdate={Action.ZoomIn(15,1,2),Action.FadeOut(20,true),function (self)
            local y=self.kinematicState.pos.y
            local max=y>280
            if max and not self.any.max then
                self.any.max=true
                self.kinematicState.dir=geo:to(self.kinematicState.pos,player.kinematicState.pos)
                self.kinematicState.speed=self.kinematicState.speed*0.3
                self:changeSprite(BulletSprites.knife.purple)
            end
        end}
        local function cycle(sign)
            local x=player.kinematicState.pos.x-math.pi*sign
            local up=-math.pi/2+player.viewDirection
            up=math.modClamp(up,player.kinematicState.pos.x+math.pi/2*sign)
            local pos2={x=up,y=240}
            lineWarning(boss.kinematicState.pos,pos2,120)
            wait(30)
            DanmakuFuncs.moveToInTime(boss,pos2,120,Event.sineOProgressFunc)
            SFX:play('enemyCharge')
            -- warning bullet
            for i=1,16 do
                local xi=x+i*math.pi/4
                local pos={x=xi,y=0}
                local dir=geo:to(pos,{x=pos.x,y=10})
                Bullet{kinematicState={pos=pos,dir=dir,speed=200},lifeFrame=120,sprite=BulletSprites.bill.magenta,extraUpdate={Action.ZoomIn(15,2,4),Action.FadeOut(20,false),Action.Trail(60,6)},safe=true,spriteTransparency=0.5,spriteColor={1,0.5,0.5,1}}
            end
            wait(70)
            SFX:play('enemyPowerfulShot')
            Event.LoopEvent{obj=sentry,period=8,times=50,executeFunc=function (self, index, total)
                SFX:play('enemyShot')
                for i=1,16 do
                    local xi=x+index/total*math.pi*sign+i*math.pi/4
                    -- xi=math.modClamp(xi,player.kinematicState.pos.x)
                    local pos={x=xi,y=0}
                    local dir=geo:to(pos,{x=pos.x,y=10})
                    Bullet{kinematicState={pos=pos,dir=dir,speed=300},lifeFrame=600,sprite=BulletSprites.bill.magenta,extraUpdate=bulletExtraUpdate}.any={}
                end
            end}
            wait(50)
            Event.LoopEvent{obj=sentry,period=1,times=350,executeFunc=function (self, index, total)
                local x=player.kinematicState.pos.x
                local x2=boss.kinematicState.pos.x
                x=math.modClamp(x,x2,math.pi*2)
                boss.kinematicState.pos.x=math.lerp(x2,x,0.03)
                boss.kinematicState.pos.x=boss.kinematicState.pos.x+sign*math.pi/total
            end}
        end
        -- local separate=0
        -- local spawner2=BulletSpawner{lifeFrame=9999,period=5000,firstPeriod=60,bulletSprite=BulletSprites.billDark.purple,bulletNumber=2,angle='player',range=0,bulletLifeFrame=180,bulletSpeed=360,bulletExtraUpdate={Action.ZoomIn(10,1,2),Action.FadeOut(20,true)},bulletEvents={function (cir,args,self)
        --     local sign=args.index/self.bulletNumber<=0.5 and -1 or 1
        --     local pos,dir=geo:rThetaGo(cir.kinematicState.pos,separate,cir.kinematicState.dir+math.pi/2*sign)
        --     cir.kinematicState.pos=pos
        --     cir.kinematicState.dir=dir-sign*math.pi/2
        -- end}}
        -- spawner2:bindState(boss)
        -- Event.LoopEvent{obj=spawner2,period=1,executeFunc=function ()
        --     local t=spawner2.frame/120
        --     separate=100*math.abs(t%1-0.5)+50
        -- end}
        for i=1,6 do
            local sign=math.mod2Sign(i)
            cycle(sign)
            wait(500)
        end
    end
}