---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-mizar',
    bonusScore=30000,
    time=1800,
    hp=2600,
    condition={players={REIMU=true}},
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(600,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local border=player.border
        ---@cast border XYBorder
        local sentry=DanmakuFuncs.sentry()
        sentry:bindState(boss)
        local bulletUpdate={Action.FadeIn(10,true),Action.FadeOut(10,true)}
        local pointUpdate={Action.FadeIn(20,true),Action.ZoomIn(20),Action.FadeOut(20,true),function(self)
            self.kinematicState.pos=geo:rThetaGo(self.any.core.kinematicState.pos,self.any.r,self.any.angle+self.any.omega*self.frame)
            if self.frame%1==0 then
                Bullet{kinematicState={pos=copyTable(self.kinematicState.pos),dir=0,speed=0},lifeFrame=120,sprite=BulletSprites.coin[self.any.color],highlight=true,extraUpdate=bulletUpdate}
            end
            if sentry.removed then
                self:remove()
            end
        end}
        local colors={'red','yellow','blue'}
        local lastMode=math.random(1,#colors)
        local function spawnGear(reverse,num)
            local mode=(lastMode-1+math.random(1,#colors-1))%#colors+1
            local color=colors[mode]
            lastMode=mode
            local sign=reverse and -1 or 1
            local coreSpeed=math.pi/150*math.eval(1,0.05)
            local core=Bullet{kinematicState={pos={x=reverse and border.maxx or border.minx,y=150},dir=0,speed=0},sprite=BulletSprites.lotus[color],size=2,spriteTransparency=0.3,spriteRotationSpeed=0.1*sign,safe=true,invincible=true,highlight=true,lifeFrame=750,extraUpdate={Action.ZoomIn(20),Action.ZoomOut(20),function (self)
                self.kinematicState.pos.x=self.kinematicState.pos.x+coreSpeed*sign
                self.kinematicState.dir=geo:to(self.kinematicState.pos,{x=self.kinematicState.pos.x+0.1*sign,y=self.kinematicState.pos.y})
                if self.kinematicState.pos.x<border.minx-math.pi/4 then
                    self:remove()
                end
            end}}
            local angle0=math.eval(0,9)
            local sign2=math.randomSign()
            for i=1,num do
                local r,angle,omega
                if mode==1 then
                    r,angle,omega=150,angle0+math.pi*2/num*i,math.pi/40*sign*sign2
                elseif mode==2 then
                    r,angle,omega=150/num*i,angle0,math.pi/40*sign*sign2
                elseif mode==3 then
                    r,angle,omega=150/num*i,angle0,math.pi/60*math.mod2Sign(i)
                end
                local point=Bullet{lifeFrame=core.lifeFrame,extraUpdate=pointUpdate,sprite=BulletSprites.coin[color],spriteRotationSpeed=0.1*sign}
                point.any={core=core,r=r,angle=angle,omega=omega,color=color}
            end
        end
        Event{obj=sentry,action=function ()
            wait(60)
            for i=1,20 do
                SFX:play('enemyPowerfulShot')
                spawnGear(-1--[[i%2==0]],math.ceil(i/2)+2)
                wait(300)
            end
        end}
    end
}