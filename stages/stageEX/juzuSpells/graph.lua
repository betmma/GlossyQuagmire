---@return SpellcardPhase
return BossManager.SpellcardPhase{
    key='juzu-graph',
    bonusScore=50000,
    time=2400,
    hp=2400,
    dropItems={powerSmall=25,point=25},
    func=function(self, boss)
        boss:addHPProtection(420,10)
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
        local function prune_by_depth(cycle, children, max_depth)
            local function drop_subtree(u)
                local ch = children[u]
                if ch then
                    for k = 1, #ch do
                        drop_subtree(ch[k])
                    end
                    children[u] = nil
                end
            end

            local function prune_node(u, depth)
                local ch = children[u]
                if depth >= max_depth then
                    for k = 1, #ch do
                        drop_subtree(ch[k])
                    end
                    children[u] = {}
                    return
                end
                for k = 1, #ch do
                    prune_node(ch[k], depth + 1)
                end
            end

            for k = 1, #cycle do
                prune_node(cycle[k], 0)
            end
        end
        local function generateGraph()
            local n=700
            local min_cycle = 8
            local max_cycle = 14
            local min_size = 150
            local max_size = 250
            local max_depth=10

            while true do
                -- 1. Random function f: {1..n} -> {1..n}
                local f = {}
                for i = 1, n do
                    f[i] = math.random(1, n)
                end

                -- 2. Find all cycles
                local state = {}       -- 0 = unvisited, 1 = visiting, 2 = done
                local pos_in_path = {} -- index of node in current path
                for i = 1, n do
                    state[i] = 0
                end

                local cycles = {}
                local cycle_set = {}

                for i = 1, n do
                    if state[i] == 0 then
                        local path = {}
                        local curr = i
                        while state[curr] == 0 do
                            state[curr] = 1
                            path[#path + 1] = curr
                            pos_in_path[curr] = #path
                            curr = f[curr]
                        end

                        if state[curr] == 1 then
                            local cyc = {}
                            for k = pos_in_path[curr], #path do
                                local node = path[k]
                                cyc[#cyc + 1] = node
                                cycle_set[node] = true
                            end
                            cycles[#cycles + 1] = cyc
                        end

                        for k = 1, #path do
                            state[path[k]] = 2
                            pos_in_path[path[k]] = nil
                        end
                    end
                end

                -- 3. Build reverse tree edges (all non-cycle nodes point into their target)
                local children = {}
                for i = 1, n do
                    children[i] = {}
                end
                for u = 1, n do
                    if not cycle_set[u] then
                        local target = f[u]
                        children[target][#children[target] + 1] = u
                    end
                end

                -- 4. Pick the largest connected component
                local function count_nodes(u, depth)
                    if depth >= max_depth then
                        return 1
                    end
                    local total = 1
                    local ch = children[u]
                    for k = 1, #ch do
                        total = total + count_nodes(ch[k], depth + 1)
                    end
                    return total
                end

                local best_cycle = nil
                local best_size = -1
                for k = 1, #cycles do
                    local cyc = cycles[k]
                    local sz = 0
                    for j = 1, #cyc do
                        sz = sz + count_nodes(cyc[j],0)
                    end
                    if sz > best_size then
                        best_size = sz
                        best_cycle = cyc
                    end
                end

                if best_cycle and #best_cycle >= min_cycle and #best_cycle <= max_cycle and best_size >= min_size and best_size<=max_size then
                    prune_by_depth(best_cycle, children, max_depth)
                    return best_cycle, children
                end
            end
        end
        -- Computes polar layout { r, theta, depth, parent } for every node in the component.
        local function compute_layout(cycle, children, r0)
            local dr = 28

            local weights = {}
            local function get_weight(u)
                local ch = children[u]
                if #ch == 0 then
                    weights[u] = 1
                else
                    local w = 0
                    for k = 1, #ch do
                        w = w + get_weight(ch[k])
                    end
                    weights[u] = w
                end
                return weights[u]
            end

            local total_w = 0
            for k = 1, #cycle do
                total_w = total_w + get_weight(cycle[k])
            end

            local coords = {} -- coords[node] = { r = ..., theta = ..., depth = ..., parent = ... }

            local function assign(u, parent, depth, theta_a, theta_b)
                local theta = 0.5 * (theta_a + theta_b)
                local r = r0 + depth * dr
                coords[u] = {
                    r = r,
                    theta = theta,
                    depth = depth,
                    parent = parent,
                }

                local ch = children[u]
                if #ch > 0 then
                    local cur = theta_a
                    local span = theta_b - theta_a
                    local uw = weights[u]
                    for k = 1, #ch do
                        local v = ch[k]
                        local sub_span = span * (weights[v] / uw)
                        assign(v, u, depth + 1, cur, cur + sub_span)
                        cur = cur + sub_span
                    end
                end
            end

            local cur_theta = 0
            local two_pi = 3 * math.pi
            for k = 1, #cycle do
                local c = cycle[k]
                local span = two_pi * (weights[c] / total_w)
                assign(c, nil, 0, cur_theta, cur_theta + span)
                cur_theta = cur_theta + span
            end

            return coords
        end

        local bulletUpdate2
        local bulletUpdate={Action.ZoomIn(30),Action.FadeIn(60,false,0.5),Action.ZoomOut(20),function (self)
            if self.frame==60+math.ceil(self.kinematicState.pos.y/4) then
                self.spriteTransparency=1
                self.size=2
                self.safe=false
                SFX:play('enemyShot')
            end
            if self.frame>60 and self.frame<240 then
                self.size=self.size*0.95+0.05
            end
            if not self.flag then
                self.kinematicState.pos.x=self.kinematicState.pos.x+self.any.sentry.any.omega
                if self.sprite==BulletSprites.stone.yellow and self.frame==180 then
                    self.spriteColor={1,1,1,1}
                    Event.EaseEvent{obj=self,easeObj=self.spriteColor,aims={[2]=0.5,[3]=0.5},duration=60,progressFunc=Event.sineOProgressFunc,afterFunc=function ()
                        self.flag=self.frame
                    end}
                end
            end
            if self.flag and self.frame==self.flag+1 then
                self.kinematicState.dir=geo:to(self.kinematicState.pos,player.kinematicState.pos)
                self.kinematicState.speed=30
                self.extraUpdate=bulletUpdate2
            end
            if self.flag then
                self.kinematicState.speed=self.kinematicState.speed+2
            end
        end}
        bulletUpdate2=copyTable(bulletUpdate)
        table.insert(bulletUpdate2,function (self)
            if self.kinematicState.pos.y>300 then
                self:remove()
            end
        end)
        table.insert(bulletUpdate2,Action.Trail(10,5))
        for i=1,8 do
            local cycle,children=generateGraph()
            local r0=i%2*14
            local coords = compute_layout(cycle, children,r0)
            local sentryi=DanmakuFuncs.sentry()
            sentryi.any={omega=0}
            local sign=math.mod2Sign(i)
            local life=600
            local x0=player.kinematicState.pos.x-math.pi*1.5
            for _, c in ipairs(cycle) do
                local x, y = coords[c].theta,coords[c].r
                Bullet{kinematicState={pos={x=x+x0,y=y},dir=0,speed=0},sprite=BulletSprites.bigRound.yellow,highlight=true,extraUpdate=bulletUpdate,lifeFrame=life,safe=true}.any={sentry=sentryi}
            end
            ---y=r0 circle
            local n=45
            for j=1,n do
                Bullet{kinematicState={pos={x=j/n*math.pi*3+x0,y=r0},dir=0,speed=0},sprite=BulletSprites.round.yellow,highlight=true,extraUpdate=bulletUpdate,lifeFrame=life,safe=true,size=0.7}.any={sentry=sentryi}
            end
            for u, c in pairs(coords) do
                local pos={x=c.theta+x0,y=c.r}
                local childrenu=children[u]
                if #childrenu>1 then
                    local angleMin=coords[childrenu[1]].theta
                    local angleMax=coords[childrenu[#childrenu]].theta
                    -- horizontal line connecting children.
                    local angleDiff=math.abs(angleMax-angleMin)
                    local n=math.ceil(angleDiff*(pos.y+50)/10)
                    for j=0,n do
                        Bullet{kinematicState={pos={x=math.lerp(angleMin,angleMax,j/n)+x0,y=c.r+14},dir=0,speed=0},sprite=BulletSprites.round.yellow,highlight=true,extraUpdate=bulletUpdate,lifeFrame=life,safe=true,size=0.7}.any={sentry=sentryi}
                    end
                end
                if c.parent then
                    Bullet{kinematicState={pos=pos,dir=0,speed=0},sprite=BulletSprites.stone.yellow,highlight=true,extraUpdate=bulletUpdate,lifeFrame=life,spriteRotationSpeed=0.1*sign,safe=true}.any={sentry=sentryi}
                end
                if #childrenu>0 then 
                    Bullet{kinematicState={pos={x=pos.x,y=pos.y+14},dir=0,speed=0},sprite=BulletSprites.round.yellow,highlight=true,extraUpdate=bulletUpdate,lifeFrame=life,safe=true,size=0.7}.any={sentry=sentryi} -- downward
                end
            end
            wait(180)
            SFX:play('enemyCharge')
            Event.EaseEvent{obj=sentryi,easeObj=sentryi.any,aims={omega=math.pi/180*sign},duration=180,progressFunc=Event.sineIProgressFunc}
            wait(60)
            SFX:play('enemyPowerfulShot')
            wait(120)
        end
    end
}
