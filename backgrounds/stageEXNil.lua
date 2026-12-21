local WalkerShader=...
local stageShader=ShaderScan:load_shader('shaders/backgrounds/stageEXNil.glsl')
local StageEXNil=WalkerShader:extend()

function StageEXNil:new()
    StageEXNil.super.new(self)
    self.shader=stageShader
    self.cam_translation={0,0,1.7}
    -- Even at a diagonal, keep the camera inside the 0.24-radius bore.
    self.camMoveRange={0.16,0.16}
    self.cam_yaw=math.pi
    self.camMoveSpeed=0.23
    self.reverseX=false
    self.cameraSpeed=1.35
    self.period=27
    self.lightColor={0.68,0.68,0.68}
    self.darkColor={0.43,0.43,0.43}

    self.paramSendFunction=function(self,shader)
        local center=G.runInfo.geometry.viewConfig.screenCenter
        local pos=self.cam_translation
        local t=self.frame/600
        -- Frame the close pearl beside the helicoid's center mask. Widen the
        -- view as it recedes so several lensed images fit inside the playfield.
        shader:send('screenCenter',{center.x,center.y})
        shader:send('focalLength',0.185)
        shader:send('period',self.period)
        shader:send('translation',pos)
        shader:send('pitch',self.cam_pitch+0.26*math.sin(t))
        shader:send('yaw',self.cam_yaw+0.26*math.cos(t*1.17))
        shader:send('roll',self.cam_roll+G.runInfo.player.viewDirection)
    end
end

function StageEXNil:update(dt)
    StageEXNil.super.update(self,dt)
    -- Translation along the Nil axis repeats exactly after one pearl spacing.
    self.cam_translation[3]=(self.cam_translation[3]+self.cameraSpeed*dt)%self.period
end

return StageEXNil
