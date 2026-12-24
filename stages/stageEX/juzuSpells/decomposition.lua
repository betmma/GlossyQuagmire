---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-decomposition',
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
        local heartUpdate={Action.ZoomIn(30),Action.FadeIn(30,true),Action.FadeOut(10,true),function (self)
            self.kinematicState.speed=self.kinematicState.speed+0.5
            if self.frame==self.any.t then
                SFX:play('enemyShot4')
                Effect.Larger{kinematicState={pos=copyTable(self.kinematicState.pos),dir=0,speed=0},sprite=BulletSprites.shockwave.yellow,size=0,growSpeed=0.05,animationFrame=20,spriteTransparency=0.8}
                local pos1,dir1=geo:rThetaGo(self.kinematicState.pos,5,self.kinematicState.dir)
                local stone=Bullet{highlight=true,kinematicState={pos=pos1,dir=dir1,speed=self.kinematicState.speed},sprite=BulletSprites.stone.yellow,lifeFrame=600,extraUpdate={Action.FadeIn(10,true),Action.ZoomOut(20),function (self)
                    -- self.kinematicState.speed=self.kinematicState.speed+0.5
                end}}
                for i=-1,1,2 do
                    local posi,diri=geo:rThetaGo(self.kinematicState.pos,9,self.kinematicState.dir+math.pi+math.pi/3*i)
                    local round=Bullet{highlight=true,kinematicState={pos=posi,dir=diri+math.pi/2*i,speed=self.kinematicState.speed},sprite=BulletSprites.round.yellow,lifeFrame=600,size=1.2,extraUpdate={Action.FadeIn(10,true),Action.ZoomOut(20),function (self)
                    self.kinematicState.speed=self.kinematicState.speed-0.5
                end}}
                end
                self.lifeFrame=self.frame+10
            end
        end}
        wait(60)
        local sign=math.randomSign()
        for i=1,6 do
            local angle0=player.kinematicState.pos.x+math.random(0,1)*math.pi
            local n=50
            local posp=copyTable(player.kinematicState.pos)
            local phase=math.eval(0,math.pi)
            local diff=math.randomSign()*math.random(2,4)*math.pi
            for j=1,n do
                local pos,dir=geo:rThetaGo(posp,250,angle0+math.pi*2/n*j*math.mod2Sign(i)*sign)
                -- if player.border:isInside(pos) then
                    local heart=Bullet{highlight=true,kinematicState={pos=pos,dir=dir+math.pi,speed=0},sprite=BulletSprites.heart.yellow,lifeFrame=600,extraUpdate=heartUpdate}
                    heart.any={t=math.ceil(120+90*math.sin(phase+diff*j/n))}
                    SFX:play('enemyShot')
                -- end
                wait(1)
            end
            wait(300)
        end
    end
}