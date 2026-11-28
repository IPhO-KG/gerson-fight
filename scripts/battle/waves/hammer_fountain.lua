-- Gerson juggles small hammers through his jumps, then drops the heavy ones.
local HammerFountain, super = Class(Wave)

local GRAVITY = 0.30
-- Landing points relative to the idle position. Gerson throws even in mid-air.
local HOPS = {
    {t = 0.65, time = 0.58, x = -76, y = 0, height = 34},
    {t = 2.55, time = 0.92, x = -18, y = 12, height = 84},
    {t = 3.69, time = 0.96, x = -110, y = -3, height = 94},
    {t = 4.84, time = 0.98, x = -25, y = 0, height = 102},
    {t = 6.02, time = 0.78, x = -112, y = 4, height = 55},
    {t = 10.23, time = 0.93, x = -62, y = 0, height = 96},
}

function HammerFountain:init()
    super.init(self)
    self.time = 13
    -- Оригинал: тот же квадрат 142, повёрнутый ромбом, центр (238, 188) (первое видео 88 с)
    self:setArenaSize(142, 142)
    self:setArenaPosition(238, 188)
end

function HammerFountain:releaseVolley(gerson, lane, count, cx, cy)
    local x, y = gerson.sprite:getRelativePos(22, 12, Game.battle)
    Assets.playSound("heavyswing", 0.24)
    for i = 1, count do
        local spread = (i - 1) / (count - 1)
        local flight = 42 + 13 * spread
        local vx = (cx + lane + 86 * (spread - 0.5) - x) / flight
        local vy = (cy + 10 - y) / flight - 0.5 * GRAVITY * flight
        self:spawnBullet("gerson/minihammer", x, y, vx, vy, GRAVITY)
    end
end

function HammerFountain:hop(gerson, hop)
    local from_x, from_y = gerson.x, gerson.y
    local x = self.gerson_home[1] + hop.x
    local y = self.gerson_home[2] + hop.y
    self.timer:during(hop.time, function(remaining)
        local p = 1 - remaining / hop.time
        gerson.x = from_x + (x - from_x) * p
        gerson.y = from_y + (y - from_y) * p - 4 * hop.height * p * (1 - p)
    end, function() gerson:setPosition(x, y) end)
end

function HammerFountain:onStart()
    local gerson = self:getAttackers()[1]
    local cx, cy = Game.battle.arena:getCenter()
    GersonFX.spinArena(self, 0, math.pi / 4, 0.45)
    if not gerson then return end

    self.gerson_home = {gerson.x, gerson.y}
    gerson:setAnimation("hammer_up")
    self.timer:after(0.30, function() gerson:setAnimation("spin") end)
    self.timer:after(0.65, function() gerson:setAnimation("jump") end)
    -- Each short swing sends a cluster up and left. Keep the tossing pose
    -- throughout the jumps so the hammers emerge from his moving hand.
    local later = (gerson.turn or 0) > 8
    local count = math.min(5, math.floor((later and 4 or 3) * (gerson.difficulty or 1)))
    self.timer:after(1.23, function() gerson:setAnimation("juggle") end)
    for _, hop in ipairs(HOPS) do
        self.timer:after(hop.t, function() self:hop(gerson, hop) end)
    end
    for beat = 0, 26 do
        self.timer:after(1.23 + 0.20 + beat / 3, function()
            local lane = 40 * math.sin(beat * 0.85)
            self:releaseVolley(gerson, lane, count, cx, cy)
        end)
    end
    for _, t in ipairs({6.95, 8.50, 10.12}) do
        self.timer:after(t, function() gerson:flash(nil, 0, 0, nil, {0.32, 1, 0.25}) end)
    end

    for i = 1, later and 3 or 2 do
        local side = i % 2 == 1 and -1 or 1
        local x = cx + side * 48
        local start_y, end_y = -90, SCREEN_HEIGHT + 95
        local time = 10.76 + (i - 1) * 0.70
        self.timer:after(time - 0.48, function()
            gerson:setAnimation("hammer_up")
            self:spawnObject(GersonFX.Warn(x, cy, 46, 200, 0, 0.48))
        end)
        self.timer:after(time, function()
            gerson:setAnimation("swing", function() gerson:setAnimation("idle") end)
            Assets.playSound("heavyswing", 0.8)
            self:spawnBullet("gerson/bighammer", x, start_y, x, end_y, 1.08)
        end)
    end

    self.timer:after(self.time - 0.4, function()
        gerson:setAnimation("spin")
        self.timer:tween(0.35, gerson, {x = self.gerson_home[1], y = self.gerson_home[2]}, "out-quad")
    end)
end

function HammerFountain:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return HammerFountain
