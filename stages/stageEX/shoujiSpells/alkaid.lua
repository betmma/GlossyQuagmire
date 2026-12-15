---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-alkaid',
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
        local border=player.border
        ---@cast border XYBorder
        local sentry=DanmakuFuncs.sentry()
        Event{obj=sentry,action=function ()
            for i=1,10 do
                wait(300)
                SFX:play('enemyCharge')
                wait(60)
                SFX:play('enemyPowerfulShot')
            end
        end}
        local speedMult=DSWITCH{0.9,1}
        local bulletUpdate={Action.FadeIn(90,true),Action.ZoomIn(60,2),Action.FadeOut(20,true),function(self)
            local x,y=self.kinematicState.pos.x,self.kinematicState.pos.y
            local dx=self.any.dx*(1-math.exp(-sentry.frame/100))
            self.kinematicState.dir=self.kinematicState.dir+dx
            x=math.modClamp(x+dx,border.minx+math.pi*2,math.pi*2)
            y=y+(1-math.exp(-sentry.frame/300))*math.sin(sentry.frame/30+self.any.phase)
            y=math.lerp(y,self.any.y0,0.005)
            self.kinematicState.pos.x=x
            self.kinematicState.pos.y=y
            if sentry.frame%360==0 then
                Event.EaseEvent{obj=self,easeObj=self.kinematicState.pos,aims={y=280-self.kinematicState.pos.y},duration=120,progressFunc=Event.sineIOProgressFunc}
                Event.EaseEvent{obj=self,easeObj=self.any,aims={y0=280-self.any.y0},duration=120,progressFunc=Event.sineIOProgressFunc}
            end
        end}
        local n=16
        for i=1,n do
            local x=border.minx+math.pi*4/n*i
            for j=-3,14 do
                local y=math.lerp(0,300,(j-0.5)/10)
                local pos={x=x,y=y}
                local bullet=Bullet{kinematicState={pos=pos,dir=geo:to(pos,{x=x,y=y+5}),speed=0},lifeFrame=1800,sprite=BulletSprites.stone[j>5.5 and 'white' or 'black'],extraUpdate=bulletUpdate,spriteExtraDirection=math.pi/4,invincible=true}
                bullet.any={dx=(j>5.5 and math.pi/180 or -math.pi/240)*speedMult,phase=math.pi*8/n*i,y0=y}
            end
        end
    end
}