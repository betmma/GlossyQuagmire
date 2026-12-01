BackgroundPattern=require"backgroundPattern"
-- ENHL have same order of stages so combine them
local normalStageOrder={'stage1','stage2','stage3','stage4','stage5','stage6'}
G={
    ---@class G.CONSTANTS
    ---@field DRAW fun(self, uiToDrawBatch?: STATE)
    ---@field FOREGROUND_SHADERS {RECTANGLE: love.Shader, CIRCLE: love.Shader, TWO_CIRCLES: love.Shader, RING: love.Shader, HELICOID: love.Shader}
    ---@field USE_FOREGROUND_SHADER fun(key: string, args: table)
    ---@field DIFFICULTIES DIFFICULTY[]
    ---@field DIFFICULTIES_DATA table<DIFFICULTY, {value: string, shortForm: string, color: rgbaColor}>
    ---@field REGULAR_DIFFICULTIES DIFFICULTY[]
    ---@field EXTRA_DIFFICULTIES DIFFICULTY[]
    ---@field STAGE_KEYS StageKey[]
    ---@field STAGE_SHORT_FORMS table<StageKey, string>
    ---@field PLAYERS PLAYER[]
    ---@field PLAYERS_DATA table<PLAYER, {value: string, color: rgbaColor}>
    ---@field SHOT_TYPES SHOT_TYPE[]
    ---@field SHOT_TYPE_TO_PLAYER table<SHOT_TYPE, PLAYER>
    ---@field PLAYER_TO_SHOT_TYPES table<PLAYER, SHOT_TYPE[]>
    ---@field STAGE_TO_DIFFICULTIES table<StageKey, DIFFICULTY[]>
    CONSTANTS={
        DRAW=function(self,uiToDrawBatch)
            local colorRef={love.graphics.getColor()}
            Asset.foregroundBatch:setColor(colorRef[1],colorRef[2],colorRef[3],self.foregroundTransparency)
            Asset.foregroundBatch:add(Asset.backgroundQuad,0,0,0,1,1,0,0)
            if G.foregroundShaderData.shader~=G.CONSTANTS.FOREGROUND_SHADERS.TWO_CIRCLES then
                Asset.titleBatch:setColor(1,1,1,1)
                Asset.titleBatch:add(Asset.title,500,375,0,0.375,0.375,0,0)
            end
            GameObject:drawAll() -- adding sprite into corresponding batch.
            local ui=uiToDrawBatch and self.UIDEF[uiToDrawBatch] or self.currentUI
            if ui.base then
                ui.base:drawHierarchy() -- UI elements that need batches. currently only UI.Image.
            end
            Asset:flushBatches()
            Asset:drawBatches()
            love.graphics.setShader()
        end,
        FOREGROUND_SHADERS={
            -- xywh: vec4
            RECTANGLE=love.graphics.newShader('shaders/foreground/rectangle.glsl'),
            -- centerXY: vec2, radius: number
            CIRCLE=love.graphics.newShader('shaders/foreground/circle.glsl'),
            -- centerXY: vec2, radius: number, centerXY2: vec2, radius2: number
            TWO_CIRCLES=love.graphics.newShader('shaders/foreground/twoCircles.glsl'),
            -- centerXY: vec2, radius: number, innerRadius: number
            RING=love.graphics.newShader('shaders/foreground/ring.glsl'),
            -- centerXY: vec2, radius: number, angle1: number, angle2: number
            HELICOID=love.graphics.newShader('shaders/foreground/helicoid.glsl'),
        },
        USE_FOREGROUND_SHADER=function(key,args)
            G.foregroundShaderData={shader=G.CONSTANTS.FOREGROUND_SHADERS[key],args=args}
            love.graphics.setShader(G.CONSTANTS.FOREGROUND_SHADERS[key])
            for k,v in pairs(args) do
                G.CONSTANTS.FOREGROUND_SHADERS[key]:send(k,v)
            end
        end,

        ---@alias DIFFICULTY 'EASY'|'NORMAL'|'HARD'|'LUNATIC'|'EXTRA'|'OVERDRIVE'
        ---@type DIFFICULTY[]
        DIFFICULTIES={
            'EASY',
            'NORMAL',
            'HARD',
            'LUNATIC',
            -- 'OVERDRIVE', -- this is just for fun, not an official difficulty. DSWITCH can guess the value for overdrive. it's quite good, few impossible or broken danmaku and palpable difficulty increase.
            'EXTRA',
        },
        ---@type {DIFFICULTY: {value: string, shortForm: string, color:rgbaColor}}
        DIFFICULTIES_DATA={
            EASY={value='EASY',shortForm='E',color={0,0.7,0,1}},
            NORMAL={value='NORMAL',shortForm='N',color={0.5,0.5,1,1}},
            HARD={value='HARD',shortForm='H',color={0.25,0.25,1,1}},
            LUNATIC={value='LUNATIC',shortForm='L',color={0.9,0,0.9,1}},
            OVERDRIVE={value='OVERDRIVE',shortForm='Od',color={0.9,0,0,1}},
            EXTRA={value='EXTRA',shortForm='Ex',color={1,0.1,0.1,1}},
        },
        REGULAR_DIFFICULTIES={ -- shown in game start menu
            'EASY',
            'NORMAL',
            'HARD',
            'LUNATIC',
            -- 'OVERDRIVE'
        },
        EXTRA_DIFFICULTIES={
            'EXTRA',
        },
        ---@alias StageKey 'stage1'|'stage2'|'stage3'|'stage4'|'stage5'|'stage6'|'stageEX'
        STAGE_KEYS={'stage1','stage2','stage3','stage4','stage5','stage6','stageEX'},
        STAGE_SHORT_FORMS={stage1='1',stage2='2',stage3='3',stage4='4',stage5='5',stage6='6',stageEX='EX',},
        ---@type table<DIFFICULTY, StageKey[]> what stages and in which order for a difficulty
        DIFFICULTIES_TO_STAGES={
            EASY=normalStageOrder,
            NORMAL=normalStageOrder,
            HARD=normalStageOrder,
            LUNATIC=normalStageOrder,
            EXTRA={'stageEX'},
        },
        ---@type table<DIFFICULTY, integer> how many continues for each difficulty. only for full game mode.
        DIFFICULTIES_TO_CONTINUES={
            EASY=5,
            NORMAL=5,
            HARD=5,
            LUNATIC=5,
            EXTRA=0,
        },
        ---@alias PLAYER 'REIMU'|'MARISA'|'KOTOBA'
        PLAYERS={'REIMU','MARISA','KOTOBA'},
        PLAYERS_DATA={
            REIMU={value='REIMU',color={1,0.2,0.2,1}},
            MARISA={value='MARISA',color={1,1,0.5,1}},
            KOTOBA={value='KOTOBA',color={1,0.5,1,1}},
        },
        ---@alias SHOT_TYPE 'REIMUA'|'REIMUB'|'MARISAA'|'MARISAB'|'KOTOBAA'|'KOTOBAB'
        ---@type SHOT_TYPE[]
        SHOT_TYPES={'REIMUA','REIMUB','MARISAA','MARISAB','KOTOBAA','KOTOBAB'},
        ---@type table<SHOT_TYPE, PLAYER>
        SHOT_TYPE_TO_PLAYER={
            REIMUA='REIMU',
            REIMUB='REIMU',
            MARISAA='MARISA',
            MARISAB='MARISA',
            KOTOBAA='KOTOBA',
            KOTOBAB='KOTOBA',
        },
        ---@enum GAME_TYPE
        GAME_TYPES={
            FULL_GAME='FULL_GAME',
            STAGE_PRACTICE='STAGE_PRACTICE',
            SPELL_PRACTICE='SPELL_PRACTICE'
        },
        ---@type table<GAME_TYPE,{lives:integer,bombs:integer}>
        START_LIVES_AND_BOMBS={
            FULL_GAME={lives=2,bombs=3},
            STAGE_PRACTICE={lives=8,bombs=8},
            SPELL_PRACTICE={lives=0,bombs=0}
        },
        ---@type table<StageKey,integer>
        PRACTICE_START_POWER={
            stage1=0,stage2=200,stage3=400,stage4=400,stage5=400,stage6=400,stageEX=400
        },
        ---@type integer
        START_PIV=1000,
        ---@type table<StageKey, string>
        STAGE_TO_DEFAULT_GEOMETRY_NAME={
            stage1='Hyperbolic',stage2='MovingHyperbolic',stage3='Euclidean',stage4='Euclidean',stage5='Cylinder',stage6='Spherical',stageEX='Helicoid'
        },
    },
}
---@type table<StageKey, DIFFICULTY[]>
G.CONSTANTS.STAGE_TO_DIFFICULTIES={}
for i, difficulty in ipairs(G.CONSTANTS.DIFFICULTIES) do
    local stages=G.CONSTANTS.DIFFICULTIES_TO_STAGES[difficulty]
    if not stages then
        G.CONSTANTS.DIFFICULTIES_TO_STAGES[difficulty]=normalStageOrder
        stages=normalStageOrder
    end
    for _, stage in ipairs(stages) do
        if not G.CONSTANTS.STAGE_TO_DIFFICULTIES[stage] then
            G.CONSTANTS.STAGE_TO_DIFFICULTIES[stage] = {}
        end
        table.insert(G.CONSTANTS.STAGE_TO_DIFFICULTIES[stage], difficulty)
    end
    G.CONSTANTS.DIFFICULTIES_TO_CONTINUES[difficulty]=G.CONSTANTS.DIFFICULTIES_TO_CONTINUES[difficulty] or G.CONSTANTS.DIFFICULTIES_TO_CONTINUES.EASY
end
---@type table<PLAYER, SHOT_TYPE[]>
G.CONSTANTS.PLAYER_TO_SHOT_TYPES={}
for i, shotType in ipairs(G.CONSTANTS.SHOT_TYPES) do
    local player=G.CONSTANTS.SHOT_TYPE_TO_PLAYER[shotType]
    if not G.CONSTANTS.PLAYER_TO_SHOT_TYPES[player] then
        G.CONSTANTS.PLAYER_TO_SHOT_TYPES[player] = {}
    end
    table.insert(G.CONSTANTS.PLAYER_TO_SHOT_TYPES[player], shotType)
end
local geometries=require"geometries.geometryBase"
---@class UIState
---@field init? fun(self: G)
---@field enter? fun(self: G, args: any)
---@field update? fun(self: G, dt: number)
---@field draw? fun(self: G)
---@field drawText? fun(self: G)
---@field base? UIBase -- UI object hierarchy
---@field inited? boolean
---@field reloaded? boolean
---@field TRANSITION? boolean
---@field any table

---@class G
---@field [DIFFICULTY] integer -- only used for danmaku scripts to compare difficulty. like DIFF()>=G.HARD
---@field runInfo runInfo
---@field CONSTANTS G.CONSTANTS
---@field backgroundPattern any -- BackgroundPattern object
---@field STATE STATE -- Current state key
---@field UIDEF table<string, UIState> -- State definitions
---@field currentUI UIState -- Shortcut to UIDEF[STATE]
---@field save Save
---@field language string
---@field frame integer
---@field replay table|nil
---@field foregroundShaderData {shader: love.Shader, args: table}
---@field transitionData table<string, table<string, table>>
---@field sceneTempObjs any[]
G={
    backgroundPattern=BackgroundPattern.MainMenuTesselation(),
    switchState=function(self,state,overrideTransition)
        if state==nil then
            error("Switch state to nil. Probably misspelled or forgot to add to G.STATES")
        end
        if not self.UIDEF[state] then
            error("State "..state.." not defined")
        end
        if self.UIDEF[state].TRANSITION then
            error("Illegal to switch to a transition state directly")
        end

        local lastState=self.STATE
        EventManager.post(EventManager.EVENTS.SWITCH_STATE,self.STATE,state)

        -- check if there is transition data between current state and the state to switch to
        local transitionData=self.transitionData[lastState]
        if overrideTransition~=nil then
            if next(overrideTransition) then
                transitionData={[state]=overrideTransition}
            else
                transitionData=nil
            end
        end
        if transitionData and transitionData[state] then
            local args=copyTable(transitionData[state])
            local transitionState=args.transitionState or self.STATES.TRANSITION_SLIDE
            args.nextState=state
            args.lastState=lastState
            if transitionState==self.STATES.TRANSITION_SLIDE then
                args.slideRatio=args.slideRatio or 0.15
                args.duration=args.duration or 300
            elseif transitionState==self.STATES.TRANSITION_IMAGE then
                args.thershold=args.thershold or 0.5
                args.duration=args.duration or 60
            elseif transitionState==self.STATES.TRANSITION_FADE then
                for i,key in ipairs({'from','to'}) do
                    args[key]=args[key] or {}
                    args[key].progressFunc=args[key].progressFunc or function(x)return x end
                    args[key].duration=args[key].duration or 0
                    args[key].target=args[key].target or 'fade'
                    args[key].doUpdate=args[key].doUpdate~=false
                end
            end
            self.STATE=transitionState
            self.currentUI=self.UIDEF[self.STATE]
            self.currentUI.enter(self,args)
            return
        end

        self.STATE=state
        self.currentUI=self.UIDEF[self.STATE]
        if self.UIDEF[state].enter then
            self.UIDEF[state].enter(self,lastState)
        end
    end,
    replaceBackgroundPatternIfNot=function(self,patternClass)
        if getmetatable(self.backgroundPattern)~=patternClass then
            self.backgroundPattern:remove()
            self.backgroundPattern=patternClass()
        end
    end,
    CONSTANTS=G.CONSTANTS,
    ---@enum STATE
    STATES={
        MAIN_MENU='MAIN_MENU',
        CHOOSE_DIFFICULTY='CHOOSE_DIFFICULTY',
        CHOOSE_PLAYER='CHOOSE_PLAYER',
        PRACTICE='PRACTICE',
        SPELL_PRACTICE='SPELL_PRACTICE',
        PLAYER_DATA='PLAYER_DATA',
        MUSIC_ROOM='MUSIC_ROOM',
        CREDITS='CREDITS',
        -- NICKNAMES='NICKNAMES',
        OPTIONS='OPTIONS',
        IN_GAME='IN_GAME',
        PAUSE='PAUSE',
        GAME_END='GAME_END',
        SAVE_SCORE_ENTER_NAME='SAVE_SCORE_ENTER_NAME',
        SAVE_SCORE='SAVE_SCORE',
        RUN_STATISTICS='RUN_STATISTICS',
        SAVE_REPLAY='SAVE_REPLAY',
        SAVE_REPLAY_ENTER_NAME='SAVE_REPLAY_ENTER_NAME',
        LOAD_REPLAY='LOAD_REPLAY',
        -- ENDING='ENDING', -- ending screen after beating the game
        TRANSITION_SLIDE='TRANSITION_SLIDE', -- a state that slides the screen. Draw both last state and next state, while update is only called for next state
        TRANSITION_IMAGE='TRANSITION_IMAGE', -- an image that covers the screen and fades
        TRANSITION_FADE='TRANSITION_FADE', -- fade out/in certain ui object 
    },
    STATE=...,
    transitionData={ -- transitionData[STATE1][STATE2] is the transition data from STATE1 to STATE2. like, if transitionData[MAIN_MENU][CHOOSE_LEVELS].slideDirection='up', then when switching from MAIN_MENU to CHOOSE_LEVELS, the texts of both states will slide up.
        MAIN_MENU={
            CHOOSE_DIFFICULTY={
                slideDirection='up',
            },
            SPELL_PRACTICE={
                slideDirection='left',
            },
            PLAYER_DATA={
                slideDirection='down'
            },
            LOAD_REPLAY={
                slideDirection='left'
            },
            CREDITS={
                slideDirection='right',
            },
            OPTIONS={
                slideDirection='right'
            },
            MUSIC_ROOM={
                slideDirection='down'
            },
            NICKNAMES={
                slideDirection='up'
            },
        },
        PLAYER_DATA={
            MAIN_MENU={
                slideDirection='up',
            }
        },
        CREDITS={
            MAIN_MENU={
                slideDirection='left',
            }
        },
        OPTIONS={
            MAIN_MENU={
                slideDirection='left'
            }
        },
        MUSIC_ROOM={
            MAIN_MENU={
                slideDirection='up'
            }
        },
        NICKNAMES={
            MAIN_MENU={
                slideDirection='down'
            },
            ENDING={
                transitionState='TRANSITION_IMAGE'
            }
        },
        GAME_END={
            ENDING={
                transitionState='TRANSITION_IMAGE'
            },
            CHOOSE_PLAYER={
                transitionState='TRANSITION_IMAGE',
            },
            PRACTICE={
                transitionState='TRANSITION_IMAGE',
            },
            SPELL_PRACTICE={
                transitionState='TRANSITION_IMAGE',
            },
            LOAD_REPLAY={
                transitionState='TRANSITION_IMAGE',
            },
            RUN_STATISTICS={
                transitionState='TRANSITION_FADE',
                from={duration=10},
                to={duration=10}
            },
            SAVE_REPLAY={
                transitionState='TRANSITION_FADE',
                from={duration=10},
                to={duration=10}
            },
        },
        SAVE_SCORE_ENTER_NAME={
            SAVE_SCORE={
                transitionState='TRANSITION_FADE',
                from={duration=10},
                to={duration=10}
            }
        },
        SAVE_SCORE={
            GAME_END={
                transitionState='TRANSITION_FADE',
                from={duration=10},
                to={duration=10}
            }
        },
        RUN_STATISTICS={
            GAME_END={
                transitionState='TRANSITION_FADE',
                from={duration=10},
                to={duration=10}
            },
        },
        SAVE_REPLAY={
            GAME_END={
                transitionState='TRANSITION_FADE',
                from={duration=10},
                to={duration=10}
            },
            SAVE_REPLAY_ENTER_NAME={
                transitionState='TRANSITION_FADE',
                from={duration=10},
                to={duration=10,target='fadeWithoutReplayLine'}
            },
        },
        SAVE_REPLAY_ENTER_NAME={
            SAVE_REPLAY={
                transitionState='TRANSITION_FADE',
                from={duration=10},
                to={duration=10}
            },
        },
        ENDING={
            MAIN_MENU={
                transitionState='TRANSITION_IMAGE'
            }
        },
        CHOOSE_DIFFICULTY={
            MAIN_MENU={
                slideDirection='down'
            },
            CHOOSE_PLAYER={
                slideDirection='up'
            },
        },
        CHOOSE_PLAYER={
            CHOOSE_DIFFICULTY={
                slideDirection='down'
            },
            PRACTICE={
                slideDirection='up',
            },
            IN_GAME={
                transitionState='TRANSITION_IMAGE',
            }
        },
        PRACTICE={
            CHOOSE_PLAYER={
                slideDirection='down',
            },
            IN_GAME={
                transitionState='TRANSITION_IMAGE',
            },
        },
        SPELL_PRACTICE={
            MAIN_MENU={
                slideDirection='right',
            },
            IN_GAME={
                transitionState='TRANSITION_IMAGE',
            }
        },
        PAUSE={
            CHOOSE_PLAYER={
                transitionState='TRANSITION_IMAGE',
            },
            PRACTICE={
                transitionState='TRANSITION_IMAGE',
            },
            SPELL_PRACTICE={
                transitionState='TRANSITION_IMAGE',
            },
            LOAD_REPLAY={
                transitionState='TRANSITION_IMAGE',
            },
            IN_GAME={
                transitionState='TRANSITION_FADE',
                from={duration=30,target='fade',doUpdate=true},
                to={}
            }
        },
        LOAD_REPLAY={
            MAIN_MENU={
                slideDirection='right'
            },
            IN_GAME={
                transitionState='TRANSITION_IMAGE',
            }
        },
        IN_GAME={
            -- for restart to have transition effect (pause-restart switches to IN_GAME then call G:restart that switches to IN_GAME again)
            IN_GAME={
                transitionState='TRANSITION_IMAGE',
            },
            PAUSE={
                transitionState='TRANSITION_FADE',
                from={doUpdate=false},
                to={duration=10,progressFunc=Event.sineOProgressFunc,target='fade'}
            },
            GAME_END={
                transitionState='TRANSITION_FADE',
                from={},
                to={duration=10,progressFunc=Event.sineOProgressFunc,target='fadeAll'}
            },
            SAVE_SCORE_ENTER_NAME={
                transitionState='TRANSITION_FADE',
                from={},
                to={duration=10,progressFunc=Event.sineOProgressFunc,target='fade'}
            }
        }
    },
    geometries=geometries,
    ---@alias decimal2Places integer using integer to represent decimal with 2 places, to avoid precision issues. used for power. for example, 1.23 will be represented as 123.
    ---@alias runInfo {gameType:GAME_TYPE, seed:integer, difficulty: DIFFICULTY, playerType: PLAYER, shotType: SHOT_TYPE, hiScore:number, score: number, PIV:integer, lives: integer, bombs: integer, power:decimal2Places, grazes: integer, geometry: GeometryBase, player:Player, exitToState: STATE|nil, replay:replayBase|nil, pendingReplay:replayBase|nil, startStageKey: StageKey, remainingContinues: integer, continued:boolean, nullified:boolean}
    ---@type runInfo
    runInfo={ -- things that can be changed and accessed during the run should be put there
        gameType=G.CONSTANTS.GAME_TYPES.FULL_GAME,
        seed=0,
        difficulty=G.CONSTANTS.REGULAR_DIFFICULTIES[1],
        playerType=G.CONSTANTS.PLAYERS[1],
        shotType=G.CONSTANTS.PLAYER_TO_SHOT_TYPES[G.CONSTANTS.PLAYERS[1]][1],
        hiScore=0,
        score=0,
        PIV=1000,
        lives=2,
        bombs=3,
        power=0,
        grazes=0,
        geometry=geometries.Hyperbolic,
        player={},
        exitToState=nil, -- defaults to G.STATES.CHOOSE_PLAYER
        replay=nil,
        pendingReplay=nil,
        startStageKey=normalStageOrder[1],
        remainingContinues=0,
        continued=false,
        nullified=false -- last spell effect
    },
    ---called before entering a run. like, from full game (choosePlayer state), stage practice (not implemented yet), spell practice and their replays. it only handles things that persist between stages. things that only matter in a single stage should be initialized in StageManager:load.
    ---@param self G
    ---@param gameType GAME_TYPE
    ---@param difficulty DIFFICULTY
    ---@param shotType SHOT_TYPE
    ---@param exitToState STATE
    ---@param replay? replayBase
    ---@param startStageKey? StageKey
    resetRunInfo=function(self,gameType,difficulty,shotType,exitToState,replay,startStageKey)
        self.runInfo.gameType=gameType
        self.runInfo.difficulty=difficulty
        self.runInfo.shotType=shotType
        self.runInfo.playerType=G.CONSTANTS.SHOT_TYPE_TO_PLAYER[shotType]
        self.runInfo.exitToState=exitToState
        self.runInfo.startStageKey=startStageKey or G.CONSTANTS.DIFFICULTIES_TO_STAGES[difficulty][1]
        local startResources=G.CONSTANTS.START_LIVES_AND_BOMBS[gameType]
        self.runInfo.lives=startResources.lives
        self.runInfo.bombs=startResources.bombs
        self.runInfo.power=0 -- only when making new stages where it directly jumps to later stage would this be non 0 for testing. should be changed back to 0 after its finished
        self.runInfo.score=0
        self.runInfo.PIV=G.CONSTANTS.START_PIV
        self.runInfo.grazes=0
        self.runInfo.replay=replay
        self.runInfo.remainingContinues=0
        if gameType==G.CONSTANTS.GAME_TYPES.FULL_GAME then
            self.runInfo.remainingContinues=G.CONSTANTS.DIFFICULTIES_TO_CONTINUES[difficulty]
        end
        self.runInfo.continued=false
        self.runInfo.nullified=false
    end,
    ---@param self G
    restart=function(self)
        self:resetRunInfo(self.runInfo.gameType, self.runInfo.difficulty, self.runInfo.shotType, self.runInfo.exitToState, self.runInfo.replay, self.runInfo.startStageKey)
        self:switchState(self.STATES.IN_GAME,{
            transitionState=G.STATES.TRANSITION_IMAGE,
            onHalfway=function()
                if self.runInfo.gameType==G.CONSTANTS.GAME_TYPES.FULL_GAME then
                    StageManager:load(self.runInfo.startStageKey,nil,nil,'nextStage')
                else
                    local args=StageManager.args
                    StageManager:load(args.stageKey,args.skipToSegmentKey,args.onlyRunOneSegment,'end',args.segmentFuncArgs)
                end
            end})
    end,
    getHighScoreTableAndKey=function(self)
        local highScoreTable={}
        local key=G.runInfo.shotType
        if G.runInfo.gameType==G.CONSTANTS.GAME_TYPES.SPELL_PRACTICE then -- do not have saved highscore for spell practice
            highScoreTable[key]=0
        elseif G.runInfo.gameType==G.CONSTANTS.GAME_TYPES.FULL_GAME then
            highScoreTable=G.save.highScores[G.runInfo.gameType][G.runInfo.difficulty]
        elseif G.runInfo.gameType==G.CONSTANTS.GAME_TYPES.STAGE_PRACTICE then
            highScoreTable=G.save.highScores[G.runInfo.gameType][StageManager.args.stageKey][G.runInfo.difficulty]
        end
        return highScoreTable, key
    end,
    foregroundShaderData={shader=G.CONSTANTS.FOREGROUND_SHADERS.CIRCLE,args={}}, -- is auto updated in G.CONSTANTS.USE_FOREGROUND_SHADER. change it does nothing, only for reference for in game HUD to adjust position
    frame=0,

    currentUI={},
    UIDEF={
    }
}

for i,difficulty in ipairs(G.CONSTANTS.REGULAR_DIFFICULTIES) do
    G[difficulty]=i
end

for i,difficulty in ipairs(G.CONSTANTS.EXTRA_DIFFICULTIES) do
    G[difficulty]=i
end

StageManager=require"stages.stageManager"

local SaveManager=require"saveManager"
G.saveData=function(self)
    SaveManager:saveData(self)
end
---@alias spellcardHistoryKey 'ingame'|'practice'
-- an example of its structure
---@class Save
---@field options {master_volume: integer, music_volume: integer, sfx_volume: integer, language: string, resolution: {width: integer, height: integer}, reduceVisualQuality: boolean}
---@field defaultName string
---@field playTimeTable {playTimeOverall: number, playTimeInLevel: number}
---@field spellcardHistory table<string, table<DIFFICULTY, {unlocked:boolean, [SHOT_TYPE]: table<spellcardHistoryKey, {cleared: boolean, passes: integer, tries: integer}>}>>>
---@field highScores {FULL_GAME: table<DIFFICULTY, table<SHOT_TYPE, integer>>, STAGE_PRACTICE: table<StageKey,table<DIFFICULTY, table<SHOT_TYPE, integer>>>}
---@field scoreLines table<SHOT_TYPE,table<DIFFICULTY,table<ALLAndStages,ScoreLine[]>>>
---@field reachedSegments table<StageKey, table<SegmentKey, boolean>>
---@field extraUnlock {[string]: boolean} -- secret level unlocks, format not decided
---@field musicUnlock {[string]: boolean}
---@field nicknameUnlock {[string]: boolean}
---@field statistics {[string]: number}
---@type Save
G.save={
    options={master_volume=100,},
    defaultName='',-- the default name when saving replay
    playTimeTable={
        playTimeOverall=0,
        playTimeInLevel=0,
    },
    spellcardHistory={},
    highScores={
        FULL_GAME={},
        STAGE_PRACTICE={}
    },
    scoreLines={},
    reachedSegments={},
    extraUnlock={
    }, -- secret level unlocks, format not decided
    musicUnlock={},
    nicknameUnlock={},
    statistics={},
}
G.loadData=function(self)
	SaveManager:loadData(self)
    SFX:setVolume(self.save.options.master_volume*self.save.options.sfx_volume/10000)
    BGM:setVolume(self.save.options.master_volume*self.save.options.music_volume/10000)
    self:saveData()
end
G:loadData()


G.language=G.save.options.language--'zh_cn'--'en_us'--

G.reloadUI=function(self)
    EventManager.post(EventManager.EVENTS.RELOAD_UI)
    for state,stateDef in pairs(self.UIDEF) do
        stateDef.inited=false
        stateDef.reloaded=true
        if stateDef.base then
            for i=#stateDef.base.children,1,-1 do
                stateDef.base.children[i]:remove()
            end
        end
    end
    makeDynamicUIObjs() -- these UI objects are not defined in any state and wont be reloaded by the loop above, so need to call this function again to reload them.
end

local function loadState(uppercaseName)
    local camelName=uppercaseName:lower():gsub("_(%w)", string.upper)
    local stateChunk=love.filesystem.load('states/'..camelName..'.lua')
    if not stateChunk then
        error('State '..uppercaseName..' ('..camelName..') not found')
    end
    return stateChunk(G)
end

for stateName,state in pairs(G.STATES) do
    local def=loadState(state)
    local update=def.update or function(...) end
    local function updateWrap(self,...)
        if not self.currentUI.inited then
            if self.currentUI.init then
                self.currentUI.init(self)
            end
            self.currentUI.inited=true
        end
        if self.currentUI.base then -- note that base.updateHierarchy and drawTextHierarchy should not be added to wrap, since some states may need different order
            self.currentUI.base.focused=true
        end
        update(self,...)
    end
    def.update=updateWrap
    if def.base then -- let base fade out when unfocused (during transition. there is code in transitionSlide to call updateHierarchy of lastState's base.) i didnt make all states' base be child of some root since it would update all bases every frame.
        def.base:addLerpConditionUpdate()
    end
    G.UIDEF[state]=def
end

G:switchState(G.STATES.MAIN_MENU)

--- it's common to ask if current state is IN_GAME or related to it like PAUSE where IN_GAME's content is also drawn. so have a function for the single source of truth. Asset.mainEffects (like die effect) uses includeGameEnd=false and spell background uses includeGameEnd=true
---@param includeGameEnd? boolean
G.inGameLike=function(includeGameEnd)
    local state=G.STATE
    local activate=state==G.STATES.IN_GAME or state==G.STATES.PAUSE
    if state==G.STATES.TRANSITION_FADE then
        local args=G.UIDEF.TRANSITION_FADE.transitionArgs
        local lastState=args.lastState
        if lastState==G.STATES.IN_GAME or lastState==G.STATES.PAUSE or (includeGameEnd and lastState==G.STATES.GAME_END) then
            activate=true
        end
    end
    if includeGameEnd then
        if state==G.STATES.GAME_END or state==G.STATES.SAVE_REPLAY_ENTER_NAME or state==G.STATES.SAVE_REPLAY or state==G.STATES.TRANSITION_FADE then
            activate=true
        end
    end
    return activate
end

-- when player loses or stage ends, previously directly switch to GAME_END state. but could possibly go to SAVE_SCORE_ENTER_NAME first, or later to ENDING screen first. so let them call G.toGameEnd and switch to different states instead. also some logic in gameEnd needs to be moved here
G.toGameEnd=function()
    -- save current bgm so if continues later can resume
    local gameEndAny=G.UIDEF.GAME_END.any
    if G.runInfo.gameType==G.CONSTANTS.GAME_TYPES.FULL_GAME and G.runInfo.replay==nil then
        gameEndAny.previousBGM=BGM.currentAudio
        gameEndAny.previousBGMTime=BGM.data[gameEndAny.previousBGM]:tell("seconds")
        BGM:play('score')
    else
        gameEndAny.previousBGM=nil
    end
    -- set pendingReplay
    if not G.runInfo.replay then
        G.runInfo.pendingReplay=ReplayManager:getPendingReplay(G.save.defaultName)
        -- check possible switch to SAVE_SCORE_ENTER_NAME
        if PlayerScoreManager.pendingScoreLine then
            local result=PlayerScoreManager:getScoreLineRank(PlayerScoreManager.pendingScoreLine)
            if result[1].rank<=PlayerScoreManager.MAX then
                -- remove items with rank>MAX
                for i=2,#result do
                    if result[i].rank>PlayerScoreManager.MAX then
                        result[i]=nil
                    end
                end
                G.UIDEF.SAVE_SCORE_ENTER_NAME.any.result=result
                G.UIDEF.SAVE_SCORE_ENTER_NAME.any.chosen=1
                G:switchState(G.STATES.SAVE_SCORE_ENTER_NAME)
                return
            end
        end
    end
    G:switchState(G.STATES.GAME_END)
end

G.update=function(self,dt)
    self.runInfo.geometry:enterPhase('update')
    if DEV_MODE then
        if isPressed('f9') then
            SKIP_MODE=not SKIP_MODE
        end
        if self.frame%60==0 then
            if R_THETA_GO_WRONG_COUNT_LAST==R_THETA_GO_WRONG_COUNT then -- the counter didn't increase for a second. consider it's normal now
                R_THETA_GO_WRONG_COUNT=0
            end
            R_THETA_GO_WRONG_COUNT_LAST=R_THETA_GO_WRONG_COUNT
        end
    end
    self.frame=self.frame+1
    self.currentUI=self.UIDEF[self.STATE]
    BGM:update()
    NoticeManager:update()
    if G.STATE~=G.STATES.IN_GAME then -- for events to work in menus
        Event.UIEvent:updateAll(dt)
    end
    -- replay speed control
    if G.runInfo.replay and G.STATE==G.STATES.IN_GAME then
        if love.keyboard.isDown('lalt') then -- +2x
            self.currentUI.update(self,dt)
            self.currentUI.update(self,dt)
        end
        if love.keyboard.isDown('lctrl') then -- +1x
            self.currentUI.update(self,dt)
        end
        if not love.keyboard.isDown('lshift') or self.frame%2==0 then -- -0.5x
            self.currentUI.update(self,dt)
        end
    else
        self.currentUI.update(self,dt)
    end

    -- playtime calculation
    if self.STATE==self.STATES.IN_GAME then
        self.save.playTimeTable.playTimeInLevel=self.save.playTimeTable.playTimeInLevel+dt
    end
    self.save.playTimeTable.playTimeOverall=self.save.playTimeTable.playTimeOverall+dt

    UI.Base:cleanObjects() -- to remove removed elements in class.objects
end
G.draw=function(self)
    self.runInfo.geometry:enterPhase('draw')
    Asset:clearBatches()
    shove.beginLayer('main')
    self.currentUI=self.UIDEF[self.STATE]
    self:_drawBatches()

    -- if Player.objects[1] and not Player.objects[1].removed then
    --     Player.objects[1]:invertShaderEffect()
    -- else
    --     Player:invertShaderEffect()
    -- end
    love.graphics.setShader()
    shove.endLayer()
    shove.beginLayer('text')
    self:drawText()
    SetFont(12)
    love.graphics.print("FPS: "..love.timer.getFPS(), 0, 0)
    if DEV_MODE and not love.keyboard.isDown('f5') then
        love.graphics.print('Events: '..#Event.objects,0,13)
        love.graphics.print('Bullets: '..#Bullet.objects,0,26)
        if SKIP_MODE then
            love.graphics.print("SKIP MODE ON", 0, 39)
        end
        if R_THETA_GO_WRONG_COUNT>60 then
            -- love.graphics.print("R_THETA_GO_WRONG_COUNT: "..R_THETA_GO_WRONG_COUNT..". It's very likely that r and theta are flipped.", 0, 52)
        end
    end
    shove.endLayer()
end
G.drawText=function(self)
    if DEV_MODE and love.keyboard.isDown('f5') then
        return
    end
    self.currentUI.drawText(self)
    NoticeManager:drawText()
end
G._drawBatches=function(self)
    self.backgroundPattern:draw()
    BossManager.drawSpellBackground()
    self.currentUI.draw(self)
end
-- remove all objects in the scene
G.removeAll=function(self)
    Asset:clearBatches()
    GameObject:removeAll()
    for i,obj in pairs(self.sceneTempObjs) do
        if not obj.removed then
            obj:remove()
        end
    end
    self.sceneTempObjs={}
end
