---@type {size:number,strokes:{points:{[1]:number,[2]:number}[],width:number[]}[][]}[] strokes of 臨兵鬥者皆陣列前行
local data=require"stages.stageEX.shoujiSpells.megrezData"
---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='shouji-megrez',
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
        local sentry=DanmakuFuncs.sentry()
        sentry:bindState(boss)
        local bulletUpdate={Action.ZoomIn(20),Action.FadeIn(20,true),Action.ZoomOut(20),function (self)
            if self.any.sentry.any.changeColorFlag then
                self.spriteColor[2]=self.spriteColor[2]*0.97
                self.spriteColor[3]=self.spriteColor[3]*0.97
            end
            if self.any.sentry.any.flag and not self.flag then
                self.flag=true
                self.kinematicState.speed=120
                self.spriteColor[2]=1
                self.spriteColor[3]=1
            end
            if self.flag then
                self.size=math.lerp(self.size,1,0.005)
            end
            if self.kinematicState.pos.y>300 then
                self:remove()
            end
        end}
        local function evalBezier(seg, t)
            local u = 1 - t
            local uu, tt = u * u, t * t
            local uuu, ttt = uu * u, tt * t
            local points=seg.points
            local p0, p1, p2, p3 = points[1], points[2], points[3], points[4]
            -- Position
            local x = uuu*p0[1] + 3*uu*t*p1[1] + 3*u*tt*p2[1] + ttt*p3[1]
            local y = uuu*p0[2] + 3*uu*t*p1[2] + 3*u*tt*p2[2] + ttt*p3[2]
            -- Tangent direction (derivative)
            local dx = 3*uu*(p1[1]-p0[1]) + 6*u*t*(p2[1]-p1[1]) + 3*tt*(p3[1]-p2[1])
            local dy = 3*uu*(p1[2]-p0[2]) + 6*u*t*(p2[2]-p1[2]) + 3*tt*(p3[2]-p2[2])
            -- Brush width at t
            local w = seg.width
            local width = uuu*w[1] + 3*uu*t*w[2] + 3*u*tt*w[3] + ttt*w[4]
            return x, y, dx, dy, width
        end
        local waitFramePerCurve=3
        local function writeCharacter(pos,index)
            local warningBullet=Bullet{kinematicState={pos=copyTable(pos),dir=0,speed=0},lifeFrame=60,sprite=BulletSprites.giant.orange,spriteColor={1,0.3,0.3,0.4},safe=true,extraUpdate={Action.ZoomIn(15),Action.ZoomOut(15)},size=3,highlight=true}
            SFX:play('enemyCharge')
            wait(60)
            local characterSentry=DanmakuFuncs.sentry()
            characterSentry.any={flag=false}
            Event{obj=characterSentry,action=function ()
                wait(180)
                SFX:play('enemyCharge')
                characterSentry.any.changeColorFlag=true
                wait(60)
                characterSentry.any.flag=true
                characterSentry.any.changeColorFlag=false
                SFX:play('enemyPowerfulShot')
            end}
            local dir0=geo:to(pos,{x=pos.x+0.1,y=pos.y})-math.pi/2-pos.x+player.viewDirection -- characters faces up on the screen
            local characterData=data[index]
            -- simple timing, each cubic curve takes fixed frames
            local size=characterData.size*1.5
            local strokes=characterData.strokes
            for i,stroke in ipairs(strokes) do
                for j,curve in ipairs(stroke) do
                    SFX:play('enemyShot2')
                    local distance=math.distance(curve.points[1][1],curve.points[1][2],curve.points[4][1],curve.points[4][2])
                    local number=math.clamp(math.ceil(distance*20),2,20)
                    for k=0,number-1 do
                        if sentry.removed then
                            return
                        end
                        local x,y,dx,dy,width=evalBezier(curve,k/number)
                        -- calculate global pos
                        local r,angle=math.xy2rTheta(x,y)
                        local dangle=math.atan2(dy,dx)+dir0
                        local posk=geo:rThetaGo(pos,r*size,dir0+angle)
                        local bullet=Bullet{kinematicState={pos=posk,dir=dangle,speed=0},sprite=BulletSprites.round.green,highlight=true,lifeFrame=450,extraUpdate=bulletUpdate,size=width*size/10,spriteColor={1,1,1,1}}
                        bullet.any={sentry=characterSentry}
                        local waitFrame=math.ceil((k+1)/number*waitFramePerCurve)-math.ceil(k/number*waitFramePerCurve)
                        if waitFrame>0 then
                            wait(waitFrame)
                        end
                    end
                end
            end
        end
        for i=1,6 do
            for j=1,9 do
                local ratio=(j-5+2)/9 -- +2 considers rotating, precise -pi to +pi will cause earliest character to not visible later
                Event{obj=sentry,action=function ()
                    writeCharacter({x=player.kinematicState.pos.x+ratio*math.pi*2,y=180},j)
                end}
            end
            wait(300)
        end
    end
}