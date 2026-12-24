---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-extraction',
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
        local chainUpdate={Action.ZoomIn(10,0.5,1),Action.ZoomOut(10),function (self)
            if self.frame>=self.any.startSlow and self.frame<self.any.startSlow+self.any.slowTime then
                self.kinematicState.speed=self.kinematicState.speed-self.any.a
            end
            if self.frame>=self.any.reverse and self.frame<self.any.reverse+self.any.slowTime then
                self.kinematicState.speed=self.kinematicState.speed-self.any.a
            end
            self.any.dist=self.any.dist+self.kinematicState.speed/60
            self.safe=self.any.dist<0
            self.spriteTransparency=math.smoothstep(self.any.dist/10+0.5)
        end}
        local lotusUpdate={Action.ZoomIn(30,0.8),Action.FadeIn(30,false),Action.FadeOut(10,false),function (self)
            if self.frame==120 then
                -- chain from boss to self
                -- not const speed chain: spawn all chain from boss to behind, and chain become visible when past boss
                Event{obj=self,action=function ()
                    local distance,to=geo:rThetaTo(boss.kinematicState.pos,self.kinematicState.pos)
                    local speed=math.max(240,distance/1.5)
                    -- max speed then slow down for slowTime
                    local slowTime=60
                    local startSlow=(distance-speed*slowTime/60/2)/speed*60
                    if startSlow<0 then
                        startSlow=0
                        speed=(distance*2/60/(speed/slowTime))^0.5*speed
                    end
                    local waitTime=60
                    local lifeFrame=waitTime+math.ceil(distance/speed*60)*2+slowTime*2 -- since overshoot bullets becomes invisible this can be bigger than real
                    for dist=0,distance,20 do
                        local pos,dir=geo:rThetaGo(boss.kinematicState.pos,-dist,to)
                        local chain=Bullet{kinematicState={pos=pos,dir=dir,speed=speed},lifeFrame=lifeFrame,sprite=BulletSprites.largeMagatama.red,extraUpdate=chainUpdate,safe=true,spriteTransparency=0,highlight=true}
                        chain.any={dist=-dist,startSlow=startSlow,slowTime=slowTime,reverse=startSlow+slowTime+waitTime,a=speed/slowTime}
                    end
                    wait(startSlow+slowTime+waitTime)
                    SFX:play('enemyShot4')
                    Effect.Larger{kinematicState={pos=copyTable(self.kinematicState.pos),dir=0,speed=0},sprite=BulletSprites.shockwave.red,size=0,growSpeed=0.1,animationFrame=30,spriteTransparency=0.8}
                    local giant=Bullet{highlight=true,kinematicState={pos=copyTable(self.kinematicState.pos),dir=geo:to(self.kinematicState.pos,player.kinematicState.pos)+math.eval(0,0.05),speed=0},sprite=BulletSprites.giant.white,lifeFrame=600,extraUpdate={Action.FadeIn(10,true),Action.ZoomOut(20),function (self)
                        self.kinematicState.speed=self.kinematicState.speed+0.5
                    end}}
                    local light=Bullet{highlight=true,kinematicState={pos=copyTable(self.kinematicState.pos),dir=geo:to(self.kinematicState.pos,boss.kinematicState.pos),speed=0},size=1.1,sprite=BulletSprites.lightRound.white,lifeFrame=startSlow+slowTime,extraUpdate={Action.FadeIn(10,true),Action.ZoomOut(20),function (self)
                        if self.frame<slowTime then
                            self.kinematicState.speed=self.kinematicState.speed+speed/slowTime
                            local v=self.frame/slowTime*0.5
                            self.spriteColor={1,1-v,1-v,1}
                        end
                    end}}
                    BulletSpawner{lifeFrame=9999,period=2,bulletNumber=2,useRelativeAngle=true,bulletSprite=BulletSprites.scale.red,angle=0,bulletExtraUpdate={Action.FadeIn(15,true),Action.ZoomOut(15)},bulletEvents={function (cir,args,self)
                        if self.spawnTimes%6<3 then
                            cir.lifeFrame=30
                        end
                        if math.floor(self.spawnTimes/6)%2==1 then
                            cir:changeSpriteColor('orange')
                        end
                    end},bulletSpeed=math.eval(100,50),bulletLifeFrame=300}:bindState(light)
                    self.lifeFrame=self.frame+10
                end}
            end
        end}
        for i=1,6 do
            -- spawn some lotus
            local x=player.kinematicState.pos.x
            local n=12
            Event{obj=sentry,action=function ()
                for j=1,n do
                    local val=(j-0.5)/n-0.5
                    val=val*math.mod2Sign(i)
                    local xj=x+val*math.pi*2
                    local yj=math.eval(0.5,0.5)^0.5*240
                    local lotus=Bullet{highlight=true,kinematicState={pos={x=xj,y=yj},dir=0,speed=0},sprite=BulletSprites.lotus.gray,lifeFrame=600,extraUpdate=lotusUpdate,safe=true,invincible=true,spriteRotationSpeed=math.pi/6}
                    wait(3)
                end
            end}
            local pos={x=x+math.pi/2*math.mod2Sign(i),y=100}
            DanmakuFuncs.moveToInTime(boss,pos,120,Event.sineIOProgressFunc)
            wait(120)
            SFX:play('enemyPowerfulShot')
            wait(300)
        end
    end
}