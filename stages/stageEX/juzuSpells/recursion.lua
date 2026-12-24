---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-recursion',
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
        local unitTime=10
        local unitSpeed=180
        local flag=false
        local times=0
        local function bounce(self)
            local y
            local pos,dir=self.kinematicState.pos,self.kinematicState.dir
            if pos.y<border.miny then
                y=border.miny
            end
            if pos.y>border.maxy then
                y=border.maxy
            end
            if not y then
                return
            end
            local plusx=geo:to(pos,{x=pos.x+0.1,y=pos.y})
            pos.y=y*2-pos.y
            self.kinematicState.dir=plusx*2-dir
        end
        local shellUpdate={Action.FadeIn(3,true),Action.FadeOut(3,true),bounce}
        --- a bullet spawns darkRim, shrinks and increases speed. the speed decreases so certain frames later it returns to darkRim, then it expands
        local bulletUpdate={Action.ZoomIn(30),Action.FadeIn(30,true),Action.FadeOut(10,true),bounce,function (self)
            if flag then
                Event{obj=self,action=function ()
                    for i=1,times do
                        SFX:play('enemyShot4')
                        local shell=Bullet{highlight=true,kinematicState=copyTable(self.kinematicState),sprite=BulletSprites.roundDark.magenta,lifeFrame=(times+1-i)*unitTime*2,extraUpdate=shellUpdate,size=self.size,spriteColor={1,0,1,1}}
                        self.kinematicState.speed=self.kinematicState.speed+unitSpeed
                        self.size=self.size*0.9
                        for t=1,unitTime do
                            self.kinematicState.speed=self.kinematicState.speed-unitSpeed/unitTime
                            wait()
                        end
                    end
                    for i=1,times do
                        for t=1,unitTime do
                            wait()
                            self.kinematicState.speed=self.kinematicState.speed-unitSpeed/unitTime
                        end
                        self.kinematicState.speed=self.kinematicState.speed+unitSpeed
                        self.size=self.size/0.9
                    end
                end}
            end
        end}
        wait(60)
        local spawner=BulletSpawner{period=120,firstPeriod=1,lifeFrame=9999,bulletNumber=12,bulletSprite=BulletSprites.round.magenta,bulletSpeed=100,bulletExtraUpdate=bulletUpdate,bulletLifeFrame=960,angle=math.eval(0,9),bulletSize=2,bulletEvents={function (cir,args,self)
            if args.index==1 then
                Event{obj=sentry,action=function ()
                    SFX:play('enemyCharge')
                    wait(60)
                    SFX:play('enemyPowerfulShot')
                    flag=true
                    wait()
                    flag=false
                    times=math.min(10,times+2)
                    unitTime=math.floor(math.min(10,60/times))
                    unitSpeed=3600/unitTime
                end}
                self.angle=self.angle+math.pi/self.bulletNumber*math.eval(1,0.5)
            end
            local distance=geo:distance(boss.kinematicState.pos,player.kinematicState.pos)
            cir.kinematicState.speed=math.max(100,distance/4)
            -- local v=args.index/self.bulletNumber
            -- cir.any={times=math.min(10,self.spawnTimes)}
        end},highlight=true}
        spawner:bindState(boss)
        -- for i=1,6 do
        --     local angle0=player.kinematicState.pos.x+math.random(0,1)*math.pi
        --     local n=50
        --     local posp=copyTable(player.kinematicState.pos)
        --     local phase=math.eval(0,math.pi)
        --     local diff=math.randomSign()*math.random(2,4)*math.pi
        --     for j=1,n do
        --         local pos,dir=geo:rThetaGo(posp,250,angle0+math.pi*2/n*j*math.mod2Sign(i)*sign)
        --         -- if player.border:isInside(pos) then
        --             local heart=Bullet{highlight=true,kinematicState={pos=pos,dir=dir+math.pi,speed=0},sprite=BulletSprites.heart.yellow,lifeFrame=600,extraUpdate=bulletUpdate}
        --             heart.any={t=math.ceil(120+90*math.sin(phase+diff*j/n))}
        --             SFX:play('enemyShot')
        --         -- end
        --         wait(1)
        --     end
        --     wait(300)
        -- end
    end
}