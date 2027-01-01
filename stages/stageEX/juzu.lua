local boss=BossManager.BossSegment{
    bossName='juzu',
    key='EX-boss',
    -- BGM='level7b',
    getBossSpawnPos=function(self)
        local geo=G.runInfo.geometry
        local player=G.runInfo.player
        return {x=player.kinematicState.pos.x+math.pi,y=geo:init().pos.y}
    end,
    init=function ()
        G.geometries.Helicoid.period=math.pi*4
        local player=G.runInfo.player
        local border=player.border
        ---@cast border XYBorder
        border.minx=-99999
        border.maxx=99999
    end,
    rounds={
        BossManager.BossRound{phases={
            require"stages.stageEX.juzuSpells.rope",
            require"stages.stageEX.juzuSpells.graph",
            require"stages.stageEX.juzuSpells.river",
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.juzuSpells.nacre",
            require"stages.stageEX.juzuSpells.luster",
            require"stages.stageEX.juzuSpells.gem",
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.juzuSpells.extraction",
            require"stages.stageEX.juzuSpells.decomposition",
            require"stages.stageEX.juzuSpells.recursion",
        }},
        BossManager.BossRound{phases={
            require"stages.stageEX.juzuSpells.lovi",
            require"stages.stageEX.juzuSpells.manji",
            require"stages.stageEX.juzuSpells.taira",
        }},
    }
}
return boss