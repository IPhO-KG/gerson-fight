local ShellsTimer, super = Class(ShieldWave)

function ShellsTimer:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = -1
    self:octagonAt(0)
    self:shellB(1.30, 6, 0.55, 1.25, 215) -- U, второй удар через 1.25 с, вершина 215
    self:shellB(1.77, 4, 0.75, 1.26, 208) -- L, второй удар через 1.26 с, вершина 208
    self:shellB(2.23, 2, 0.55, 1.24, 207) -- D, второй удар через 1.24 с, вершина 207
    self.timer_time = 3.75
    self.keep_gerson = false -- Leave the idle position before the overhead strikes.
    self.timer_spec = {from = love.math.random() < 0.5 and "left" or "right", appear = 0.35}
end

-- One landing lane per beat, in fractions of the usable arena width.
local LANES = {0, -1, 1, -0.5, 1, -1, 0.5}

function ShellsTimer:afterSlam()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local width = arena.width * 0.38
    local reach = (arena.width - width) / 2
    local beat = 0.62
    for i, lane in ipairs(LANES) do
        local x = cx + lane * reach
        self.timer:after(0.48 + (i - 1) * beat, function()
            self:warnStrike(x, cy, math.pi / 2, width, 0.28,
                arena.height / 2 + 24, arena.height / 2 - 18)
        end)
    end

    -- Two overhead silhouettes suggest another dive. Both vanish before
    -- the real attacker appears to the right of the lower half.
    local feint = 0.48 + #LANES * beat + 0.12
    self.timer:after(feint, function()
        for _, side in ipairs({-1, 1}) do
            local double = GersonFX.Double("bullets/gerson/clone_fall",
                cx + side * reach, arena:getTop() - 4, 1 / 15)
            self:spawnObject(double)
            self.timer:after(0.28, function() double:setWhite(true) end)
            self.timer:after(0.42, function() double:fadeOutAndRemove(0.10) end)
        end
    end)
    self.timer:after(feint + 0.54, function()
        self:warnStrike(cx, cy + arena.height / 4, math.pi, arena.height / 2,
            0.30, arena.width / 2 + 24, arena.width / 2)
    end)
    self.timer:after(feint + 1.65, function() self:setFinished() end)
end

return ShellsTimer
