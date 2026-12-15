---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-merak',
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
        sentry.frame=50
        local bulletUpdate={Action.FadeIn(20,true),Action.ZoomIn(60,1,2),Action.FadeOut(20,true),function(self)
            local t=sentry.frame%300
            local t2=self.frame
            if t2<t then
                return -- prevent new bullets starting at middle
            end
            if t==0 then
                self.any.speedRef=self.kinematicState.speed
                self.any.dirRef=self.kinematicState.dir
                self.any.posRef=copyTable(self.kinematicState.pos)
            end
            if t<60 then
                self.kinematicState.speed=self.kinematicState.speed*0.9
                self.spriteColor[2]=math.lerp(self.spriteColor[2],0.6,0.1)
                self.spriteColor[3]=math.lerp(self.spriteColor[3],0.6,0.1)
            elseif t>=60 and t<180 then
                self.kinematicState.speed=math.sin((t-60)/120*math.pi)*200
                local to=geo:to(self.kinematicState.pos,self.any.posRef)
                self.kinematicState.dir=math.lerp(math.modClamp(self.kinematicState.dir+math.eval(0,1),to),to,0.2)
            end
            if t>=180 and t<210 then
                self.spriteColor[2]=math.lerp(self.spriteColor[2],0.9,0.2)
                self.spriteColor[3]=math.lerp(self.spriteColor[3],0.9,0.2)
            end
            if t==180 then
                self.kinematicState.speed=self.any.speedRef
                self.kinematicState.dir=self.any.dirRef
            end
        end}
        local n=math.random(4,8)
        local bulletSpawner2=BulletSpawner{lifeFrame=4000,period=100,firstPeriod=60,bulletNumber=80,angle='player',bulletSprite=BulletSprites.bigRound.white,bulletLifeFrame=600,bulletSpeed=90,bulletExtraUpdate=bulletUpdate,bulletEvents={function (cir,args,self)
            if args.index==1 then
                n=math.random(4,8)
            end
            local index=args.index
            index=(index/self.bulletNumber-0.5)*2+0.2
            cir.kinematicState.speed=cir.kinematicState.speed-math.abs((index*n)%1-0.5)*70
            cir.kinematicState.pos={x=player.kinematicState.pos.x+index*math.pi*2,y=300}
            cir.kinematicState.dir=geo:to(cir.kinematicState.pos,{x=cir.kinematicState.pos.x,y=cir.kinematicState.pos.y-20})
            cir.spriteColor={1,1,1,1}
            cir.any={}
        end}}
        bulletSpawner2:bindState(boss)
        wait(300-sentry.frame)
        for i=1,10 do
            if DIFF()<=G.EXTRA then
                bulletSpawner2.bulletNumber=0
            end
            SFX:play('enemyCharge')
            wait(60)
            for j=1,10 do
                SFX:play('enemyShot2')
                wait(12)
                if DIFF()<=G.EXTRA and j==5 then
                    bulletSpawner2.bulletNumber=80
                end
            end
            SFX:play('enemyPowerfulShot')
            wait(120)
        end
    end
}