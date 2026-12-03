-- Two sizes of spinning hammers fan out over the diamond before the overhead throw.
local HammerFountain, super = Class(Wave)
local GRAVITY = 0.52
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
    self.time = -1
    -- Оригинал: тот же квадрат 142, повёрнутый ромбом, центр (238, 188) (первое видео 88 с)
    self:setArenaSize(142, 142)
    self:setArenaPosition(238, 188)
end

function HammerFountain:releaseVolley(gerson, beat, count, scale)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    -- Замер по оригиналу (видео 16.38.57, линия центра ромба y=188, шаг 0.1 с): молотки
    -- пересекают её тесными кучками по 2-3 в пределах 10-20 px ([106,111,116], [141,145,152],
    -- [264,268,275] ...), а кучки от броска к броску падают в очень разных местах, x 80-420,
    -- то есть часто мимо ромба (135-345). Поэтому связка - одна кучка, а место скачет.
    local apex = 27 + 10 * math.sin(beat * 0.72)
    local drift = 12 + 165 * math.sin(beat * 2.1)
    local spread = 20
    Assets.playSound("heavyswing", 0.24)
    for i = 1, count do
        local lane = count == 1 and 0 or (i - 1) / (count - 1) - 0.5
        local release = (i - 1) / 38
        self.timer:after(release, function()
            -- Sample the hand on each release, including during a jump.
            local x, y = gerson.sprite:getRelativePos(22, 12, Game.battle)
            local peak = math.min(y - 18, apex + 6 * lane)
            local vy = -math.sqrt(2 * GRAVITY * (y - peak))
            local flight = (-vy + math.sqrt(vy * vy + 2 * GRAVITY * (cy + 12 - y))) / GRAVITY
            local vx = (cx + drift + spread * lane + MathUtils.random(-4, 4) - x) / flight
            self:spawnBullet("gerson/minihammer", x, y, vx, vy, GRAVITY, scale)
        end)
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
    GersonFX.spinArena(self, 0, math.pi / 4, 0.45)
    if not gerson then self:setFinished() return end

    self.gerson_home = {gerson.x, gerson.y}
    gerson:setAnimation("hammer_up")
    self.timer:after(0.30, function() gerson:setAnimation("spin") end)
    self.timer:after(0.65, function() gerson:setAnimation("jump") end)
    local later = (gerson.turn or 0) > 8
    local count = later and 3 or 2
    self.timer:after(1.23, function() gerson:setAnimation("juggle") end)
    for _, hop in ipairs(HOPS) do
        self.timer:after(hop.t, function() self:hop(gerson, hop) end)
    end
    local at, beat = 1.43, 0
    while at < 9.72 do
        local current = beat
        local large = at >= 7.9
        local volley_count = large and count - 1 or count
        self.timer:after(at, function()
            -- в записи мелкие молотки ~18 px (масштаб ~1), крупные ~26 px
            self:releaseVolley(gerson, current, volley_count, large and 1.5 or 1.0)
        end)
        at = at + (large and 0.56 or 0.48) + MathUtils.random(-0.03, 0.03)
        if beat % 4 == 3 then at = at + 0.22 end
        beat = beat + 1
    end
    for _, t in ipairs({6.95, 8.50, 10.12}) do
        self.timer:after(t, function() gerson:flash(nil, 0, 0, nil, {0.32, 1, 0.25}) end)
    end
    self.timer:after(10.18, function() gerson:setAnimation("throw") end)
    self.timer:after(10.47, function()
        local x, y = gerson.sprite:getRelativePos(22, 12, Game.battle)
        local cx, cy = Game.battle.arena:getCenter()
        self:spawnBullet("gerson/finalhammer", x, y, cx, cy)
        Assets.playSound("heavyswing", 0.9, 0.75)
    end)
    self.timer:after(11.16, function() gerson:setAnimation("buster_twirl") end)
    self.timer:after(12.35, function()
        gerson:setAnimation("spin")
        self.timer:tween(0.35, gerson, {x = self.gerson_home[1], y = self.gerson_home[2]}, "out-quad")
    end)
    self.timer:after(13.65, function() self:setFinished() end)
end

function HammerFountain:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return HammerFountain
