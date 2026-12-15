---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-phecda',
    bonusScore=30000,
    time=1800,
    hp=1600,
    condition={players={MARISA=true}},
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(450,10)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local sentry=DanmakuFuncs.sentry()
        boss.kinematicState.dir=geo:to(boss.kinematicState.pos,{x=boss.kinematicState.pos.x+0.03,y=boss.kinematicState.pos.y})
        Event.LoopEvent{period=1,obj=sentry,executeFunc=function (self, index, total)
            boss.kinematicState.dir=geo:to(boss.kinematicState.pos,{x=boss.kinematicState.pos.x+0.03,y=boss.kinematicState.pos.y})
        end}
        local bulletExtraUpdate={Action.ZoomIn(20,1,3,true),Action.FadeIn(10,true),Action.ZoomOut(10),function (self)
            if self.frame>20 then
                self.kinematicState.speed=self.kinematicState.speed+1
            end
            self.kinematicState.dir=self.kinematicState.dir+math.eval(0,0.001)
        end}
        local function spawnLaser(dir)
            local prepTime=80
            SFX:play('enemyShot')
            local laser=GeoLaser{rayAngle=0.03,meshBudget={step=50,num=20,capNum=2},lifeFrame=120,sprite=BulletSprites.laser.cyan,invincible=true,extraUpdate={GeoLaser.presetActions.laserZoomIn(20),GeoLaser.presetActions.laserPrep(prepTime,0.5),GeoLaser.presetActions.laserZoomOut(20),function (self)
                self.kinematicState.pos=boss.kinematicState.pos
                self.kinematicState.dir=boss.kinematicState.dir+dir
                if sentry.removed and not self.flag then
                    self.lifeFrame=self.frame+20
                    self.flag=true
                end
                if self.frame==prepTime then
                    SFX:play('enemyPowerfulShot')
                end
                if self.frame==prepTime+10 then
                    -- spawn bullets along laser until reaches edge
                    local step=20
                    Event{obj=sentry,action=function ()
                        local pos1,dir1=copyTable(self.kinematicState.pos),self.kinematicState.dir
                        local count=1
                        while player.border:isInside(pos1) do
                            SFX:play('enemyShot2')
                            Bullet{kinematicState={pos=pos1,dir=geo:to(pos1,player.kinematicState.pos),speed=0},sprite=BulletSprites.crystal.green,lifeFrame=300,highlight=true,extraUpdate=bulletExtraUpdate}--dir1+math.pi+math.mod2Sign(count)*0.1
                            wait(1)
                            pos1,dir1=geo:rThetaGo(pos1,step,dir1)
                            count=count+1
                        end
                    end}
                end
            end}}
        end
        local function spawnBatchLaser(mode)
            local dir=-boss.kinematicState.dir
            if mode==0 then
                local angle0=math.eval(0,9)
                for i=1,18 do
                    spawnLaser(angle0+i*math.pi/9+dir)
                    wait(5)
                end
            elseif mode==1 then
                local angle0=geo:to(boss.kinematicState.pos,player.kinematicState.pos)
                for i=1,18 do
                    spawnLaser(angle0+math.mod2Sign(i)*(math.floor(i/2)+math.ceil(i/4-1)*3)*math.pi/48+dir)
                    wait(5)
                end
            elseif mode==2 then
                local angle0=geo:to(boss.kinematicState.pos,player.kinematicState.pos)
                angle0=angle0+math.eval(0,0.2)
                for i=20,5,-1 do
                    spawnLaser(angle0+math.mod2Sign(i)*math.ceil(i/2)*math.pi/36+dir)
                    wait(5)
                end
            end
        end
        local mode=math.random(0,2)
        wait(60)
        for i=1,6 do
            spawnBatchLaser(mode)
            mode=(mode+math.random(1,2))%3
            wait(180)
        end
    end
}