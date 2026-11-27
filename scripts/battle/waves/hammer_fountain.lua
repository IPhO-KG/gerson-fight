-- Each volley follows a hop and the release frame in Gerson's throw.
local HammerFountain, super = Class(Wave)

local HOP_TIME = 0.34
local RELEASE_TIME = 9 / 24
local GRAVITY = 0.30
local BEATS = {
    {t = 0.40, x = -14, y = 0,   lane = -30},
    {t = 1.98, x = -38, y = -9,  lane = 42},
    {t = 3.56, x = 5,   y = -23, lane = -34},
    {t = 5.14, x = -24, y = -8,  lane = 26},
    {t = 6.72, x = 13,  y = -14, lane = -44},
    {t = 8.30, x = -17, y = 0,   lane = 18},
}

function HammerFountain:init()
    super.init(self)
    self.time = 13
    -- Оригинал: тот же квадрат 142, повёрнутый ромбом, центр (238, 188) (первое видео 88 с)
    self:setArenaSize(142, 142)
    self:setArenaPosition(238, 188)
end

function HammerFountain:releaseVolley(gerson, lane, count, cx, cy)
    local sprite = gerson:getActiveSprite()
    local offset = sprite:getOffset()
    -- The hammerhead is left of Gerson on the release frame.
    local x, y = sprite:getRelativePos(offset[1] + 22, offset[2] + 17, Game.battle)
    Assets.playSound("heavyswing", 0.44)
    for i = 0, count - 1 do
        local spread = i / (count - 1)
        self.timer:after(i * 0.026, function()
            -- Different flight times fan the hammers out across the arena.
            local flight = 39 + 18 * spread
            local target_x = cx + lane + 140 * (spread - 0.5)
            local vx = (target_x - x) / flight
            local vy = (cy + 18 - y) / flight - 0.5 * GRAVITY * flight
            self:spawnBullet("gerson/minihammer", x, y, vx, vy, GRAVITY)
        end)
    end
end

function HammerFountain:playBeat(gerson, beat, count, cx, cy)
    local from_x, from_y = gerson.x, gerson.y
    local x = self.gerson_home[1] + beat.x
    local y = self.gerson_home[2] + beat.y
    gerson:setAnimation("jump")
    Assets.playSound("jump", 0.42)
    self.timer:during(HOP_TIME, function(remaining)
        local p = 1 - remaining / HOP_TIME
        gerson.x = from_x + (x - from_x) * p
        gerson.y = from_y + (y - from_y) * p - 23 * math.sin(math.pi * p)
    end, function()
        gerson.x, gerson.y = x, y
        gerson:setAnimation("throw", function() gerson:setAnimation("idle") end)
        self.timer:after(RELEASE_TIME, function()
            self:releaseVolley(gerson, beat.lane, count, cx, cy)
        end)
    end)
end

function HammerFountain:onStart()
    local gerson = self:getAttackers()[1]
    local cx, cy = Game.battle.arena:getCenter()
    GersonFX.spinArena(self, 0, math.pi / 4, 0.45)
    if not gerson then return end

    self.gerson_home = {gerson.x, gerson.y}
    local later = (gerson.turn or 0) > 8
    local difficulty = gerson.difficulty or 1
    local count = math.min(14, math.floor((later and 11 or 9) * difficulty + 0.5))
    for _, beat in ipairs(BEATS) do
        self.timer:after(beat.t, function() self:playBeat(gerson, beat, count, cx, cy) end)
    end

    for i = 1, later and 3 or 2 do
        local side = i % 2 == 1 and -1 or 1
        local start_x, end_x = cx + side * 82, cx - side * 18
        local start_y, end_y = -90, SCREEN_HEIGHT + 95
        local time = 9.91 + (i - 1) * 0.98
        self.timer:after(time - 0.48, function()
            gerson:setAnimation("hammer_up")
            local x = start_x + (end_x - start_x) * (cy - start_y) / (end_y - start_y)
            local slope = MathUtils.angle(start_x, start_y, end_x, end_y) - math.pi / 2
            self:spawnObject(GersonFX.Warn(x, cy, 46, 200, slope, 0.48))
        end)
        self.timer:after(time, function()
            gerson:setAnimation("swing", function() gerson:setAnimation("idle") end)
            Assets.playSound("heavyswing", 0.8)
            self:spawnBullet("gerson/bighammer", start_x, start_y, end_x, end_y, 1.7)
        end)
    end
end

function HammerFountain:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return HammerFountain
