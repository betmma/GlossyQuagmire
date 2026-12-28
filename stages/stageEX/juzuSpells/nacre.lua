---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-nacre',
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
        local bulletUpdate={Action.FadeIn(15,true),Action.FadeOut(15,true)}
        local limitSize=2.5
        local function seedUpdate(self)
            local size=self.size
            local x,x2=self.kinematicState.pos.x,player.kinematicState.pos.x
            if math.abs(math.modClamp(x-x2,0,math.pi*2))<math.pi then -- inside player view
                self.size=size+1/180
                if self.size>limitSize then
                    self.size=self.size-limitSize
                    SFX:play('enemyShot3')
                    BulletSpawner{period=10,firstPeriod=1,lifeFrame=2,bulletNumber=9,bulletSprite=BulletSprites.scale.red,bulletSpeed=120,bulletLifeFrame=300,angle='player',bulletExtraUpdate=bulletUpdate,bulletEvents={function (cir,args,self)
                        cir.kinematicState.speed=cir.kinematicState.speed-8*args.index
                    end}}:bindState(self)
                end
                local t=1-math.smoothstep((self.size-limitSize+0.5)*2)*0.7
                self.spriteColor={1,t,t,1}
            end
        end
        wait(60)
        local x=player.kinematicState.pos.x
        for j=0,300,60 do
            local n1=math.max(math.ceil(j*math.pi*2/40),18)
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
                    Bullet{lifeFrame=9999,kinematicState={pos=pos,dir=0,speed=0},sprite=BulletSprites.bigRound.red,extraUpdate=seedUpdate,highlight=true,size=0.1}
                end}
            end
        end
    end
}