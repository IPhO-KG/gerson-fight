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

-- Зелёная волна из шевронов «<<<<<», которая в начале боя делает душу зелёной.
-- Второе видео, 124.2-124.7 с: вылетает от Герсона и за ~0.5 с проходит через арену влево.
local Chevrons, chev_super = Class(Object)

function Chevrons:init(x, y, speed)
    chev_super.init(self, x, y)
    self.speed = speed
    self.layer = BATTLE_LAYERS["above_bullets"]
end

function Chevrons:update()
    self.x = self.x - self.speed * DTMULT
    local soul = Game.battle.soul
    if soul and soul.awaken and self.x <= soul.x then soul:awaken() end
    if self.x < -140 then self:remove() end
    chev_super.update(self)
end

function Chevrons:draw()
    -- 5 шевронов: передний ярко-зелёный, задние темнее
    local h, w, step = 70, 40, 20 -- высотой с рамку, как в 124.3 с
    for i = 4, 0, -1 do
        local k = 1 - i * 0.18
        Draw.setColor(0.1 * k, 1 * k, 0.1 * k, 1)
        local x = i * step
        love.graphics.polygon("fill", x, 0, x + w, -h, x + w + 16, -h, x + 16, 0, x + w + 16, h, x + w, h)
    end
    Draw.setColor(1, 1, 1, 1)
    chev_super.draw(self)
end

function ShieldWave:init()
    super.init(self)
    self.green_soul = true -- encounter создаст GreenSoul (см. encounters/gerson.lua)
    self:setArenaSize(142, 142)
    self.time = 8
    self.events = {}
    self.octagon_from = nil
    self.timer_time = nil
    -- Сдвиг событий от начала атаки. Переснятые с видео атаки считают время от появления рамки (0).
    self.lead = 0.6
end

-- Красная только стрелка, которая ударит следующей (см. bullets/gerson/incoming.lua)
function ShieldWave:update()
    super.update(self)
    local best
    for _, b in ipairs(self.bullets) do
        if b.is_arrow and b.parent and (not best or b.time_left < best.time_left) then best = b end
    end
    for _, b in ipairs(self.bullets) do
        if b.is_arrow then b:setNext(b == best) end
    end
end

function ShieldWave:getDifficulty()
    local attacker = self:getAttackers()[1]
    return attacker and attacker.difficulty or 1
end

-- Старая форма (для ещё не переснятых атак): скорость в px/кадр, жёлтый флаг больше не нужен
function ShieldWave:arrow(t, dir, yellow, speed)
    table.insert(self.events, {t = t, kind = "arrow", dir = dir, speed = speed or 5})
end

-- Как в оригинале: стрелка приходит в момент t, летит flight секунд от края экрана
function ShieldWave:arrowF(t, dir, flight)
    table.insert(self.events, {t = t, kind = "arrow", dir = dir, flight = flight})
end

-- Расстояние от души до края экрана по оси (с видео: по горизонтали 240 px видео = 320
-- игровых, по вертикали 180 = 240, по диагонали ~300)
function ShieldWave:spawnDistance(dir)
    if dir % 2 == 1 then return 300 end
    return (dir % 4 == 0) and 320 or 240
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
        self:spawnBullet("gerson/incoming", angle, event.flight_left, event.start)
    else
        self:spawnBullet("gerson/greenshell", angle, event.speed, event.sweep)
    end
end

-- Первая зелёная атака обычного боя (второе видео, 123.4-124.7 с): сердце ещё красное,
-- Герсон белеет и подпрыгивает, взмахивает молотом (белый полумесяц), от него
-- через арену проходит зелёная волна, и душа становится зелёной. В бою без урона
-- (первое видео) этого вступления уже нет, поэтому только для NORMAL и только один раз.
function ShieldWave:needsIntro()
    -- Обычный бой: Mod.run == nil. Флаг живёт в encounter, то есть один раз за бой.
    local enc = Game.battle and Game.battle.encounter
    return not Mod.run and enc and not enc.green_intro_done
end

function ShieldWave:playIntro(soul)
    Game.battle.encounter.green_intro_done = true
    soul:setDormant(true)
    local gerson = self:getAttackers()[1]
    if not gerson then soul:setDormant(false) return 0 end
    local gx, gy = gerson.x, gerson.y
    self.timer:script(function(wait)
        wait(0.25)
        local white = gerson:addFX(ColorMaskFX({1, 1, 1}, 1))
        Assets.playSound("jump", 0.6)
        self.timer:tween(0.15, gerson, {y = gy - 24}, "out-quad")
        wait(0.2)
        self.timer:tween(0.15, gerson, {y = gy}, "in-quad")
        wait(0.15)
        gerson:removeFX(white)
        gerson:setAnimation("swing")
        Assets.playSound("swing", 0.8)
        local cres = Sprite("bullets/gerson/crescent", gx - 30, gy - 40)
        cres:setOrigin(0.5, 0.5)
        cres:setScale(2)
        cres.layer = BATTLE_LAYERS["above_bullets"]
        self:spawnObject(cres)
        cres:fadeOutAndRemove(0.3)
        wait(0.1)
        local _, cy = Game.battle.arena:getCenter()
        self:spawnObject(Chevrons(gx - 40, cy, 16))
        wait(0.6)
        gerson:setAnimation("idle")
    end)
    return 1.3
end

function ShieldWave:onStart()
    local diff = self:getDifficulty()
    -- Keep shield changes readable even when Endless accelerates the opener.
    local soul = Game.battle.soul
    if soul and soul.setOctagon then soul:setOctagon(self.octagon_from == 0) end

    GersonFX.spinArena(self, -math.pi / 2, 0, 0.3)

    -- Все события сдвигаются на длину вступления
    local intro = 0
    if soul and soul.setDormant and self:needsIntro() then
        intro = self:playIntro(soul)
        self.time = self.time + intro
    end

    for _, event in ipairs(self.events) do
        local speed = (event.speed or 0) * diff
        event.speed = speed
        local travel
        local arrive = self.lead + intro + event.t / diff
        if event.kind == "arrow" then
            local full = self:spawnDistance(event.dir)
            local hit = 50
            travel = event.flight and (event.flight / diff) or ((full - hit) / (speed * 30))
            -- Если стрелка должна вылететь раньше начала атаки, она стартует ближе
            local spawn_at = arrive - travel
            if spawn_at < 0 then
                event.start = hit + (full - hit) * (arrive / travel)
                event.flight_left = arrive
                spawn_at = 0
            else
                event.start = full
                event.flight_left = travel
            end
            self.timer:after(spawn_at, function() self:fire(event) end)
        else
            travel = (SHELL_START - SHELL_HIT_DIST) / (speed * 30)
            self.timer:after(math.max(0, arrive - travel), function() self:fire(event) end)
        end
    end

    if self.octagon_from and self.octagon_from > 0 then
        self.timer:after(self.lead + intro + self.octagon_from / diff, function()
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
        self.hammer_timer = HammerTimer(cx, -20, self.timer_time + intro)
        self:spawnObject(self.hammer_timer)
        self.timer:after(self.timer_time + intro, function() self:slam() end)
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
