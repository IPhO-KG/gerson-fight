-- «Фонтан молотов» по записи оригинала (видео 16.38.57, 30 к/с; привязка к 1080p:
-- рамка до переворота (320.5, 190.5), ромб после (240, 188.5)).
-- Время волны w = время ролика - 1.68 (рамка появилась на 1.0 с, таймер волны идёт после её появления).
--   1.3  Герсон поднимает молот        -> w 0.05
--   1.8  вихрь                          -> w 0.55
--   2.07 присед с молотом (swing_1)     -> w 0.82
--   2.37 удар полумесяцем (swing_2): рамку отбрасывает влево с поворотом и шлейфом -> w 1.12
--   2.47-2.83 после удара (bat_1)       -> w 1.22
--   2.85 ... 11.2 броски связок по ~0.33 с; связка 4-5 молотков уходит вверх-влево
--        (3.0->3.3 с: x 433->392, y 80->12, т.е. vx ~-140 px/с, апекс у верха экрана),
--        потом сыплется на ромб почти отвесно (4.3->4.5 с: vy ~550 px/с)
--   прыжки (по розовой ленте Герсона): 4.27, 5.5, 6.55, 7.6 - высота 110-150 px, места то
--        левее и ниже, то правее и выше; 11.6 - большой прыжок с зависанием в верхней точке
--   12.58 бросок ОДНОГО огромного молота; 12.86-13.18 свист падения (3.5 -> 1.5 кГц);
--        13.38 удар о рамку, молот медленно проходит ромб и уходит вниз (13.95)
--   14.55 Герсон уходит вихрем, 14.85 рамка исчезает
local HammerFountain, super = Class(Wave)

local GRAVITY = 0.85        -- px/кадр^2 при 30 к/с (~760 px/с^2)
local W0 = -1.68            -- сдвиг: время ролика -> время волны (подогнано по кадрам переворота)
local DIAMOND = {240, 188}  -- центр ромба (1080p)

-- Прыжки по кадрам (центр тела Герсона от его места, шаг 0.3 с): на земле он то левее
-- (-75), то правее (+50) и заметно ниже дома (+15..+45), в верхней точке на 60-100 px выше
local HOPS = {
    {t = 4.27, time = 0.75, x = -30, y = 15, height = 95},
    {t = 5.10, time = 0.25, x = -75, y = 20, height = 20},
    {t = 5.50, time = 0.85, x = 30, y = 30, height = 105},
    {t = 6.55, time = 0.85, x = -30, y = 40, height = 105},
    {t = 7.60, time = 1.00, x = 35, y = 45, height = 85},
    {t = 8.40, time = 0.30, x = 50, y = 45, height = 25},
    {t = 9.90, time = 0.30, x = 0, y = 40, height = 25},
    {t = 10.85, time = 0.30, x = 40, y = 45, height = 25},
}

function HammerFountain:init()
    super.init(self)
    self.time = -1
    self:setArenaSize(142, 142)
    -- до удара рамка стоит справа от ромба на той же высоте (1080p: 320.5,190.5 -> 240,188.5)
    self:setArenaPosition(320, 190)
end

local function T(video_t) return video_t + W0 end

-- Связка: молотки вылетают пачкой из руки, у каждого своя скорость - в полёте пачка
-- раскрывается веером и накрывает ромб по всей ширине
function HammerFountain:releaseVolley(gerson, count, scale)
    local x, y = gerson.sprite:getRelativePos(22, 12, Game.battle)
    Assets.playSound("gerson_hammer_throw", 0.55, MathUtils.random(0.92, 1.08))
    for i = 1, count do
        local lane = count > 1 and (i - 1) / (count - 1) - 0.5 or 0
        -- апекс: у верха экрана (в записи y ~10-30), чуть разный у каждого
        local peak = MathUtils.clamp(18 + MathUtils.random(-14, 14), -20, y - 30)
        local vy = -math.sqrt(2 * GRAVITY * (y - peak))
                -- вершина дуги у левого верха (в записи поток доходит до x ~150-250 у верха экрана),
        -- падают от правого края ромба до Сьюзи: vx -9..-4 px/кадр
        local vx = -6.5 + 5 * lane + MathUtils.random(-0.5, 0.5)
        self.timer:after((i - 1) / 60, function()
            local hx, hy = gerson.sprite:getRelativePos(22, 12, Game.battle)
            self:spawnBullet("gerson/minihammer", hx + MathUtils.random(-5, 5), hy + MathUtils.random(-5, 5), vx, vy, GRAVITY, scale)
        end)
    end
end

function HammerFountain:hop(gerson, hop, home)
    local from_x, from_y = gerson.x, gerson.y
    local x, y = home[1] + hop.x, home[2] + hop.y
    gerson:setAnimation("jump")
    Assets.playSound("jump", 0.6)
    self.timer:during(hop.time, function(remaining)
        local p = 1 - remaining / hop.time
        gerson.x = from_x + (x - from_x) * p
        gerson.y = from_y + (y - from_y) * p - 4 * hop.height * p * (1 - p)
    end, function()
        gerson:setPosition(x, y)
        gerson:setAnimation("juggle")
    end)
end

-- Переворот рамки ударом: поворот 0 -> -135° (выглядит как ромб) за 0.45 с, сдвиг в ромб,
-- 4 зелёные копии рамки тянутся следом (кадры 2.40-2.70 с)
function HammerFountain:flipArena()
    local arena = Game.battle.arena
    local soul = Game.battle.soul
    local x0, y0 = arena:getCenter()
    local tx, ty = DIAMOND[1], DIAMOND[2]
    local time = 0.45 -- 2.37 -> ~2.8 с
    local w, h = arena.width, arena.height
    local sx, sy = soul and soul.x - x0 or 0, soul and soul.y - y0 or 0
    -- 2.40-2.55 с: широкий шумовой удар до ~7 кГц
    Assets.playSound("heavyswing", 1)
    Assets.playSound("impact", 0.6)
    self.timer:during(time, function(remaining)
        local p = 1 - remaining / time
        -- кадры 2.40/2.50/2.60/2.80: поворот -20°/-90°/-120°/-135° (out-cubic), а сдвиг
        -- влево почти весь за первые 0.13 с
        local e = 1 - (1 - p) ^ 3
        local m = math.min(1, p / 0.3)
        m = 1 - (1 - m) ^ 2
        local rot = -3 * math.pi / 4 * e
        local cx, cy = x0 + (tx - x0) * m, y0 + (ty - y0) * m
        arena:setPosition(cx, cy)
        arena.rotation = rot
        if soul then -- душа едет вместе с рамкой (в записи сердце остаётся в своей точке рамки)
            local c, s = math.cos(rot), math.sin(rot)
            local px, py = cx + sx * c - sy * s, cy + sx * s + sy * c
            if soul.setExactPosition then soul:setExactPosition(px, py) else soul:setPosition(px, py) end
        end
        self:spawnObject(GersonFX.ArenaGhost(cx, cy, w, h, rot)) -- в записи 4-5 копий тянутся следом
    end, function()
        arena:setPosition(tx, ty)
        arena.rotation = -3 * math.pi / 4
    end)
end

-- Один огромный молот в конце (кадры 12.6-13.95 с, позиции относительно ромба)
function HammerFountain:giantHammer()
    local cx, cy = DIAMOND[1], DIAMOND[2]
    self.timer:after(T(12.55), function() self:spawnGiant(cx, cy) end)
end

function HammerFountain:spawnGiant(cx, cy)
    local big = self:spawnBullet("gerson/minihammer", cx + 1, cy - 173, 0, 0, 0, 6)
    big.collider.radius = 5 -- в координатах спрайта: x6 = 30 px
    big.destroy_on_hit = false
    big.analytic = false
    big.spin = 0
    big.rotation = -0.6
    big.layer = BATTLE_LAYERS["above_arena"]
    -- путь: верх (12.6) -> над рамкой (13.2) -> вход в ромб, удар (13.38) ->
    -- медленно сквозь ромб (13.35-13.8) -> вниз прочь (13.95)
    local path = {
        {12.60, cx + 1, cy - 173, -0.6},
        {13.10, cx - 6, cy - 90, 0.2},
        {13.30, cx - 15, cy + 5, 0.75},
        {13.80, cx - 30, cy + 60, 0.85},
        {14.05, cx - 40, cy + 200, 0.9},
    }
    for i = 2, #path do
        local a, b = path[i - 1], path[i]
        self.timer:after(a[1] - 12.55, function()
            self.timer:tween(b[1] - a[1], big, {x = b[2], y = b[3], rotation = b[4]}, i == 2 and "in-quad" or "linear")
        end)
    end
    self.timer:after(12.86 - 12.55, function() Assets.playSound("gerson_hammer_fall", 0.9) end)
    self.timer:after(13.38 - 12.55, function()
        Assets.playSound("impact", 1)
        Game.battle:shakeCamera(4)
    end)
    self.timer:after(14.1 - 12.55, function() big:remove() end)
end

function HammerFountain:onStart()
    local gerson = self:getAttackers()[1]
    if not gerson then self:setFinished() return end
    local home = {gerson.x, gerson.y}
    self.gerson_home = home

    gerson:setAnimation("hammer_up")
    self.timer:after(T(1.80), function() gerson:setAnimation("spin") end)
    -- swing_1 (присед) 2.07-2.37, swing_2 (полумесяц) с 2.37
    self.timer:after(T(2.07), function() gerson:setAnimation("swing_hit") end)
    self.timer:after(T(2.37), function() self:flipArena() end)
    self.timer:after(T(2.47), function() gerson:setAnimation("bat_after") end) -- bat_1: после удара
    self.timer:after(T(2.83), function() gerson:setAnimation("juggle") end)

    local later = (gerson.turn or 0) > 8
    local count = MathUtils.clamp(math.floor((later and 7 or 6) * (gerson.difficulty or 1)), 5, 8) -- в кадре ~40 молотков в воздухе
    -- броски: 2.85 ... 11.2 с, шаг ~0.33 с; с ~9.5 с молотки крупнее
    local at = 2.85
    while at < 11.2 do
        local scale = at >= 9.65 and 1.6 or 1.2
        self.timer:after(T(at), function() self:releaseVolley(gerson, count, scale) end)
        at = at + 0.33
    end
    for _, hop in ipairs(HOPS) do
        self.timer:after(T(hop.t), function() self:hop(gerson, hop, home) end)
    end
    -- большой прыжок 11.6: подъём 0.2 с, зависание до 12.07, спуск к 12.55 (-14, -26 от дома)
    self.timer:after(T(11.6), function()
        gerson:setAnimation("jump")
        Assets.playSound("jump", 0.7)
        local fx, fy = gerson.x, gerson.y
        self.timer:tween(0.2, gerson, {y = fy - 110}, "out-quad")
        self.timer:after(0.47, function()
            self.timer:tween(0.48, gerson, {x = home[1] - 20, y = home[2] + 10}, "in-quad")
        end)
    end)
    self.timer:after(T(11.66), function() gerson:flash(nil, 0, 0, nil, {0.32, 1, 0.25}) end)
    self.timer:after(T(12.2), function() gerson:flash(nil, 0, 0, nil, {0.32, 1, 0.25}) end)
    self.timer:after(T(12.58), function()
        gerson:setAnimation("throw")
        Assets.playSound("gerson_hammer_throw", 1, 0.8)
    end)
    self:giantHammer()
    self.timer:after(T(13.1), function() gerson:setAnimation("hammer_up") end)
    self.timer:after(T(14.55), function()
        gerson:setAnimation("spin")
        self.timer:tween(0.3, gerson, {x = home[1], y = home[2]}, "out-quad")
    end)
    self.timer:after(T(14.85), function() self:setFinished() end)
end

function HammerFountain:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return HammerFountain
