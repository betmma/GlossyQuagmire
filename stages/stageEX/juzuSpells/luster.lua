---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-luster',
    bonusScore=50000,
    time=2400,
    hp=2400,
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(450,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local border=player.border
        ---@cast border XYBorder
        local sentry=DanmakuFuncs.sentry()
        local function warning(pos,time,size)
            Bullet{kinematicState={pos=pos,speed=0,dir=0},sprite=BulletSprites.lightRound.yellow,lifeFrame=time,invincible=true,highlight=true,safe=true,spriteColor={1,0.5,1,0.5},extraUpdate={Action.ZoomIn(20),Action.ZoomOut(20)},size=size}
        end
        local lightUpdate={Action.ZoomIn(10),Action.ZoomOut(20),function (self)
            if self.frame>60 and self.frame<180 then
                self.size=self.size-1/120
            end
            self.kinematicState.speed=self.kinematicState.speed+0.3
        end}
        local function spawn(sign)
            SFX:play('enemyCharge')
            local x=player.kinematicState.pos.x
            for j=0,280,40 do
                local n1=math.ceil(j*math.pi*2/40)+6
                for i=1,n1 do
                    j=j+math.mod2Sign(math.ceil((i-n1/2)/2))*10
                    local i2=(i-0.5)/n1-0.5
                    local pos={x=x+i2*math.pi*2,y=j}
                    local waitTime=geo:distance(player.kinematicState.pos,pos)/10
                    Event{obj=sentry,action=function ()
                        wait(waitTime)
                        warning(pos,180,2)
                        wait(170)
                        SFX:play('enemyShot2')
                        local r,g,b=math.hsvToRgb(i2,0.6,1)
                        Bullet{kinematicState={pos=pos,speed=0,dir=geo:to(pos,{x=pos.x+sign*math.mod2Sign(i)*math.pi*3*(1+j/280),y=20})},sprite=BulletSprites.lightRound.white,lifeFrame=720,highlight=true,spriteColor={r,g,b,1},extraUpdate=lightUpdate,size=2}
                    end}
                end
            end
        end
        Event{obj=sentry,action=function ()
            DanmakuFuncs.moveToInTime(boss,{x=boss.kinematicState.pos.x,y=60},120,Event.sineIOProgressFunc)
            for i=1,9999 do
                local p=player.kinematicState.pos.x
                boss.kinematicState.pos.x=math.lerp(math.modClamp(boss.kinematicState.pos.x,p,math.pi*2),p,0.01)
                wait()
            end
        end}
        for i=1,8 do
            spawn(math.mod2Sign(i))
            wait(300)
        end
    end
}