-- Основа атак с зелёной душой. Наследник в init() описывает узор:
--   self:arrow(t, dir, yellow, speed)  стрелка, которая долетит до души в момент t
--   self:shell(t, dir, sweep, speed)   крутящийся панцирь, долетит в момент t
--   self:stream(from, to, opts)        случайный поток стрелок/панцирей
--   self:octagonAt(t)                  с момента t рамка восьмиугольная (8 направлений)
--   self.timer_time = N                молот-таймер: через N секунд удар, душа становится
--                                      красной, дальше вызывается self:afterSlam()
-- dir: 0..7, по часовой от «справа» (0 справа, 2 снизу, 4 слева, 6 сверху, нечётные = диагонали).
-- Время задаётся моментом прилёта, поэтому узор всегда проходим при честных интервалах.
local ShieldWave, super = Class(Wave)

local ARROW_START, SHELL_START = 230, 240
local ARROW_HIT_DIST, SHELL_HIT_DIST = 41, 38

local function dirAngle(dir) return (dir % 8) * math.pi / 4 end

-- Молот-таймер: спускается сверху к арене и мигает красным/белым
local HammerTimer, timer_super = Class(Sprite)

-- Конечная точка берётся от верха арены каждый кадр: в начале атаки арена ещё раскрывается
function HammerTimer:init(x, y0, time)
    timer_super.init(self, "bullets/gerson/timer", x, y0)
    self:setOrigin(0.5, 0.5)
    self:setScale(2)
    self.rotation = math.pi / 2
    self:play(1 / 10, true)
    self.y0, self.time, self.t = y0, time, 0
    self.pulse = 0
    self.layer = BATTLE_LAYERS["above_bullets"]
end

function HammerTimer:update()
    self.t = self.t + DT
    local p = math.min(1, self.t / self.time)
    local arena = Game.battle.arena
    local y1 = arena and (arena:getTop() - 14) or self.y0
    self.y = self.y0 + (y1 - self.y0) * p
    -- Keep the warning continuous as it speeds up near contact.
    self.pulse = (self.pulse + DT * (2 + 3 * p)) % 1
    local light = 0.5 - 0.5 * math.cos(self.pulse * 2 * math.pi)
    self:setColor(1, 0.25 + 0.75 * light, 0.30 + 0.70 * light)
    timer_super.update(self)
end

function ShieldWave:init()
    super.init(self)
    self.green_soul = true -- encounter создаст GreenSoul (см. encounters/gerson.lua)
    self:setArenaSize(142, 142)
    self.time = 8
    self.events = {}
    self.octagon_from = nil
    self.timer_time = nil
end

function ShieldWave:getDifficulty()
    local attacker = self:getAttackers()[1]
    return attacker and attacker.difficulty or 1
end

function ShieldWave:arrow(t, dir, yellow, speed)
    table.insert(self.events, {t = t, kind = "arrow", dir = dir, yellow = yellow, speed = speed or 5})
end

function ShieldWave:shell(t, dir, sweep, speed)
    table.insert(self.events, {t = t, kind = "shell", dir = dir, sweep = sweep or 0, speed = speed or 3.2})
end

-- Несколько стрелок подряд с одной стороны («поезд»)
function ShieldWave:train(t, dir, count, gap, yellow, speed)
    for i = 0, count - 1 do self:arrow(t + i * gap, dir, yellow, speed) end
    return t + (count - 1) * gap
end

function ShieldWave:octagonAt(t)
    self.octagon_from = t
end

-- The opening is improvised in phrases. Times and directions refer to the
-- shield contact, including the opposite-side contact of a yellow arrow.
function ShieldWave:openingPattern(pace, yellow_chance, base_speed)
    self.opening_lead = 1.45
    local last_beat = 6.25
    self.time = self.opening_lead + last_beat + 0.55

    local function between(low, high)
        return low + (high - low) * love.math.random()
    end

    local t, phrase = 0, 1
    local direction = 2 * love.math.random(0, 3)
    local featured_yellow = love.math.random(2, 3)
    while t <= last_beat do
        local speed = base_speed + between(-0.25, 0.25)
        local count = phrase == 1 and 2 or love.math.random(1, 3)
        local switch_at_end = phrase > 1 and count > 1 and love.math.random() < 0.38
        local yellow = phrase > 1 and (phrase == featured_yellow or love.math.random() < yellow_chance)
        local yellow_beat = yellow and love.math.random(1, count)
        for i = 1, count do
            if i > 1 then
                if switch_at_end and i == count then
                    direction = (direction + 2 * love.math.random(1, 3)) % 8
                    t = t + between(0.40, 0.51) * pace
                else
                    t = t + between(0.24, 0.36) * pace
                end
            end
            if t > last_beat then break end
            local reverse = i == yellow_beat
            local side = reverse and (direction + 4) % 8 or direction
            self:arrow(t, side, reverse, speed)
        end
        t = t + between(0.58, 0.91) * pace
        direction = (direction + 2 * love.math.random(1, 3)) % 8
        phrase = phrase + 1
    end
end

-- Случайный поток. opts:
--   gap       базовый интервал между прилётами
--   dirs      разрешённые направления (по умолчанию 4 стороны)
--   yellow    доля жёлтых стрелок
--   shells    доля панцирей
--   trains    доля «поездов» из 3 стрелок
--   speed     скорость стрелок
function ShieldWave:stream(from, to, opts)
    opts = opts or {}
    local dirs = opts.dirs or {0, 2, 4, 6}
    local t, last = from, nil
    while t <= to do
        local dir
        repeat dir = TableUtils.pick(dirs) until dir ~= last or #dirs == 1 or love.math.random() < 0.25
        local r = love.math.random()
        if r < (opts.shells or 0) then
            self:shell(t, dir, (love.math.random() < 0.5 and -1 or 1) * MathUtils.random(0.8, 1.8))
            t = t + (opts.gap or 0.45) * 1.2
        elseif r < (opts.shells or 0) + (opts.trains or 0) then
            t = self:train(t, dir, 3, 0.16, love.math.random() < (opts.yellow or 0), opts.speed)
            t = t + (opts.gap or 0.45) * 1.3
        else
            self:arrow(t, dir, love.math.random() < (opts.yellow or 0), opts.speed)
            -- Разворот на 180° требует чуть больше времени
            local opposite = last and (math.abs(dir - last) == 4)
            t = t + (opts.gap or 0.45) * (opposite and 1.25 or 1)
        end
        last = dir
    end
end

function ShieldWave:fire(event)
    if not Game.battle.soul or self.slammed then return end
    local angle = dirAngle(event.dir)
    if event.kind == "arrow" then
        self:spawnBullet("gerson/incoming", angle, event.speed, event.yellow)
    else
        self:spawnBullet("gerson/greenshell", angle, event.speed, event.sweep)
    end
end

function ShieldWave:onStart()
    local diff = self:getDifficulty()
    -- Keep shield changes readable even when Endless accelerates the opener.
    if self.opening_lead then diff = math.min(diff, 1.4) end
    local soul = Game.battle.soul
    if soul and soul.setOctagon then soul:setOctagon(self.octagon_from == 0) end

    GersonFX.spinArena(self, -math.pi / 2, 0, 0.3)

    for _, event in ipairs(self.events) do
        local speed = event.speed * diff
        event.speed = speed
        local travel
        if event.kind == "arrow" then
            travel = (ARROW_START - ARROW_HIT_DIST) / (speed * 30) + (event.yellow and 0.35 or 0)
        else
            travel = (SHELL_START - SHELL_HIT_DIST) / (speed * 30)
        end
        local arrive = (self.opening_lead or 0.6) + event.t / diff
        self.timer:after(math.max(0, arrive - travel), function() self:fire(event) end)
    end

    if self.octagon_from and self.octagon_from > 0 then
        self.timer:after(0.6 + self.octagon_from / diff, function()
            local s = Game.battle.soul
            if s and s.setOctagon then
                s:setOctagon(true)
                Assets.playSound("bell", 0.5)
            end
        end)
    end

    if self.timer_time then
        local arena = Game.battle.arena
        local cx = arena:getCenter()
        local gerson = self:getAttackers()[1]
        if gerson then gerson:setAnimation("hammer_up") end
        self.hammer_timer = HammerTimer(cx, -20, self.timer_time)
        self:spawnObject(self.hammer_timer)
        self.timer:after(self.timer_time, function() self:slam() end)
    end
end

-- Удар молота-таймера: вспышка, кольцо, белый Герсон падает в арену, душа становится красной
function ShieldWave:slam()
    self.slammed = true
    local soul = Game.battle.soul
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()

    for _, bullet in ipairs(Game.stage:getObjects(Bullet)) do
        if bullet.is_green then bullet:remove() end
    end
    if self.hammer_timer then self.hammer_timer:remove() end

    Assets.playSound("impact", 1)
    Game.battle:shakeCamera(6)
    self:spawnObject(GersonFX.Ring(soul and soul.x or cx, soul and soul.y or cy, 95, 0.45))

    local drop = GersonFX.Double("bullets/gerson/clone_fall", cx, arena:getTop() - 120, 1 / 15)
    drop:setWhite(true)
    self:spawnObject(drop)
    self.timer:tween(0.18, drop, {y = arena:getBottom()}, "in-quad", function()
        GersonFX.impact(self, cx, arena:getBottom())
        drop:fadeOutAndRemove(0.25)
    end)

    if soul then
        local red = Soul(soul.x, soul.y)
        red.speed = 5
        Game.battle:swapSoul(red)
    end

    GersonFX.hideGerson(self, self:getAttackers()[1])
    self:afterSlam()
end

-- Наследник переопределяет, чтобы продолжить атаку красной душой
function ShieldWave:afterSlam() end

function ShieldWave:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return ShieldWave
