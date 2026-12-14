local midboss=BossManager.BossSegment{
    spellBackground=BackgroundPattern.ShoujiSpell,
    bossName='shouji',
    key='EX-mid',
    getBossSpawnPos=function(self)
        local geo=G.runInfo.geometry
        local player=G.runInfo.player
        local border=player.border
        ---@cast border XYBorder
        return {x=border.minx+math.pi,y=geo:init().pos.y}
    end,
    bossSpawnCallback=function (self, boss)
        boss.extraHitRadius=64
        boss.extraUpdate[#boss.extraUpdate+1] = function (self)
            self.kinematicState.pos.x=self.kinematicState.pos.x+math.pi/338.8
        end
    end,
    rounds={
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.dubhe"
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.phecda"
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.tianren"
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.megrez"
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.tianying"
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.merak"
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.alkaid"
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.mizar"
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.shoujiSpells.alioth"
        }},
    }
}
return midboss