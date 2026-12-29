---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-gem',
    bonusScore=50000,
    time=2400,
    hp=2400,
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(780,15)
        local geo=G.runInfo.geometry
        ---@cast geo Helicoid
        local player=G.runInfo.player
        local border=player.border
        ---@cast border XYBorder
        local sentry=DanmakuFuncs.sentry()
        Event{obj=sentry,action=function ()
            wait(120)
            for i=1,9999 do
                local p=geo:rThetaGo(player.kinematicState.pos,200,player.viewDirection-math.pi/2)
                p.y=math.clamp(p.y,border.miny,border.maxy)
                local p2=boss.kinematicState.pos
                local r,to=geo:rThetaTo(p2,p)
                boss.kinematicState.pos=geo:rThetaGo(p2,math.min(r*0.01,2),to)
                wait()
            end
        end}
        local function warning(pos,time,size)
            Bullet{kinematicState={pos=pos,speed=0,dir=0},sprite=BulletSprites.lightRound.red,lifeFrame=time,invincible=true,highlight=true,safe=true,spriteColor={1,0.5,1,0.5},extraUpdate={Action.ZoomIn(20),Action.ZoomOut(20)},size=size}
        end
        local nextSprites={BulletSprites.rain.purple,BulletSprites.darkdot.purple}
        local thresholds={3,1}
        local bulletUpdate
        local flag
        local finalBulletsUpdate={Action.ZoomIn(15),Action.ZoomOut(15),function (self)
            self.kinematicState.pos.x=self.kinematicState.pos.x+self.any.sign*math.smoothstep(self.frame/180)*0.015
        end}
        local function seedUpdate(self)
            local size=self.size
            local x,x2=self.kinematicState.pos.x,player.kinematicState.pos.x
            local index=self.any.index
            if self.frame>15 and math.abs(math.modClamp(x-x2,0,math.pi*2))<math.pi and index<=#thresholds and not self.flag then -- inside player view
                self.size=size-1/60
                local limitSize=thresholds[index]
                if self.size<limitSize then
                    SFX:play('enemyShot3')
                    BulletSpawner{period=10,firstPeriod=1,lifeFrame=2,bulletNumber=index+1,bulletSprite=nextSprites[index],highlight=true,bulletSpeed=40,bulletLifeFrame=300,angle='0+99',bulletExtraUpdate=bulletUpdate,bulletSize=limitSize,bulletEvents={function (cir,args,self)
                        cir.kinematicState.speed=cir.kinematicState.speed+math.eval(0,20)
                        cir.kinematicState.speed=cir.kinematicState.speed/index
                        cir.any={index=index+1}
                    end}}:bindState(self)
                    self.lifeFrame=self.frame+15
                    self.flag=true
                end
                local t=math.smoothstep((self.size-limitSize)*4)*0.7+0.3
                self.spriteColor={1,t,t,1}
            end
            self.kinematicState.speed=self.kinematicState.speed*0.97
            if flag and not self.flag then
                BulletSpawner{period=10,firstPeriod=1,lifeFrame=2,bulletNumber=2,bulletSprite=self.sprite,bulletSpeed=0,highlight=true,bulletLifeFrame=400,angle=0,range=0,useRelativeAngle=true,bulletSize=self.size,bulletExtraUpdate=finalBulletsUpdate,bulletEvents={function (cir,args,self)
                    cir.any={sign=math.mod2Sign(args.index)}
                end}}:bindState(self)
                self.lifeFrame=self.frame+15
                self.flag=true
            end
        end
        bulletUpdate={Action.ZoomIn(15),Action.ZoomOut(15),seedUpdate}
        wait(60)
        for k=1,4 do
            local x=player.kinematicState.pos.x
            for j=0,300,60 do
                local n1=math.max(math.ceil(j*math.pi*2/60),6)
                for i=1,n1 do
                    j=j+math.mod2Sign(math.ceil((i-n1/2)/2))*10
                    local i2=(i-0.5)/n1-0.5
                    local pos={x=x+i2*math.pi*4,y=j}
                    local waitTime=geo:distance(player.kinematicState.pos,pos)/10
                    Event{obj=sentry,action=function ()
                        wait(waitTime)
                        warning(pos,120,2)
                        wait(110)
                        SFX:play('enemyShot2')
                        Bullet{lifeFrame=900,kinematicState={pos=pos,dir=math.eval(0,99),speed=0},sprite=BulletSprites.stone.purple,extraUpdate=bulletUpdate,highlight=true,size=5}.any={index=1}
                    end}
                end
            end
            wait(480)
            SFX:play('enemyCharge')
            wait(60)
            SFX:play('enemyPowerfulShot')
            flag=true
            wait(2)
            flag=false
            wait(178)
        end
    end
}