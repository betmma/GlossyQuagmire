---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-alioth',
    bonusScore=30000,
    time=1800,
    hp=1600,
    condition={players={MARISA=true}},
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(600,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local border=player.border
        ---@cast border XYBorder
        local sentry=DanmakuFuncs.sentry()
        sentry.frame=50
        local hakkes={
            {1,1,1,1,0,0,0,0},
            {0,0,1,1,1,1,0,0},
            {0,1,0,1,1,0,1,0}
        }
        local bulletUpdate={Action.FadeIn(20,true),Action.ZoomIn(20),Action.FadeOut(20,true),function(self)
            if self.any.ratio>0.8 and self.frame==self.lifeFrame-20 and not self.flag then
                self.flag=true
                self.kinematicState.dir=math.eval(self.kinematicState.dir,2)
                self.lifeFrame=self.frame+300
                self.kinematicState.speed=120
            end
            local x,y=self.kinematicState.pos.x,self.kinematicState.pos.y
            x=math.modClamp(x,border.minx+math.pi*2,math.pi*2)
            local dy=0
            local t=self.any.t
            if self.frame<120 then
                dy=(120-self.frame)/120*1.5
            elseif self.frame>t and not self.flag then
                dy=(self.frame-t)/60
            end
            dy=dy*self.any.ratio
            y=y-dy
            self.kinematicState.pos.x=x
            self.kinematicState.pos.y=y
        end}
        local function spawn()
            local angle=player.viewDirection+math.random(1,8)*math.pi/4
            for i=1,3 do
                SFX:play('enemyShot2')
                local t=120+60*(i-1)--+(j*n+k)/4
                Event{obj=sentry,action=function ()
                    wait(t)
                    SFX:play('enemyShot3')
                end}
                for j=1,16 do
                    local anglej=angle+math.pi/4*j
                    local n=20
                    j=(j-1)%8+1
                    local bit=hakkes[i][j]
                    for k=1,n do
                        if bit==0 and math.abs((k-0.5)/n-0.5)<0.15 then
                            goto continue
                        end
                        local anglek=anglej+math.pi/4/n*k
                        local r,angle2=math.polygonize(8,anglek,1,anglej)
                        local pos={x=angle2,y=r*340+(i-1)*10}
                        local dir=geo:to(pos,{x=angle2,y=r*300})
                        local bullet=Bullet{kinematicState={pos=pos,dir=dir,speed=0},sprite=BulletSprites.bill[i%2==1 and 'yellow' or 'orange'],size=2,lifeFrame=t+200,extraUpdate=bulletUpdate}
                        bullet.any={t=t,ratio=r}
                        ::continue::
                    end
                end
                wait(60)
            end
        end
        for i=1,8 do
            spawn()
            wait(360)
        end
    end
}