-- Атака 7 (Deltarune Wiki). Скопировано покадрово с записи 1080p (Gerson_The_Hammer_of_Justice,
-- 206.43-220.27 с; координаты в пикселях игры 640x480, душа в центре 320,240).
-- Герсон бьёт панцирь молотом из точки в точку; панцирь летит по прямой с постоянной
-- скоростью и отскакивает от верхней (y 172) и нижней (y 297) стенки рамки, если до неё
-- долетает. Наклоны до и после отскока зеркальны (2.35-3.45 с: -0.59 / +0.67, точка 365,172).
-- Каждые ~4 кадра за панцирем остаётся звезда (шаг ~47 px), она висит ~1 с.
-- Направление каждого отбива - в душу (см. BATS ниже). Финал: последний отбив отправляет панцирь вверх (345,108 к 10.6 с), Герсон над рамкой,
-- в 10.8 кольца, пикирует в низ рамки (удар 11.15 с): белое кольцо, дым по бокам,
-- фонтан звёзд вверх (11.4) и их падение (11.8-13.4). Конец хода 13.83 с.
local ShellPingPong, super = Class(Wave)

-- Серый эллипс вокруг вбиваемого панциря (1080p 10.77-11.03 с): расходится и истончается
local PingEllipse = Class(Object)
function PingEllipse:init(x, y, rx, ry, life)
    Object.init(self, x, y)
    self.rx, self.ry, self.life, self.t = rx, ry, life, 0
    self.layer = BATTLE_LAYERS["above_bullets"]
end
function PingEllipse:update()
    self.t = self.t + DT
    if self.t >= self.life then self:remove() end
    Object.update(self)
end
function PingEllipse:draw()
    local p = self.t / self.life
    local k = 1 + 0.8 * p
    love.graphics.setLineWidth(math.max(1, 8 * (1 - p)))
    Draw.setColor(0.6, 0.6, 0.6, 1 - p * p)
    love.graphics.ellipse("line", 0, 0, self.rx * k, self.ry * k)
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)
end

function ShellPingPong:init()
    super.init(self)
    self.time = -1 -- Ends after the last impact and the falling stars.
    self:setArenaSize(142, 142)
end

-- Отбивы: {время, x Герсона-отбивающего, сторона}. Время и сторона в оригинале всегда одни и те же,
-- а НАПРАВЛЕНИЕ - в душу: каждый отбив целится туда, где душа в этот момент
-- (1080p, 206.43 с: отбив 1.25 из 520,182 при душе 320,239 -> наклон -0.285, полёт -0.293;
-- 2.35 из 175,283 при душе 345,179 -> -0.61, полёт -0.58; 5.20 из 505,170 при душе 289,259 -> -0.41, полёт -0.44.
-- Видео 1 (61.17 с) с другой траекторией души даёт другие места Герсона при тех же временах).
-- Поэтому y отбивающего Герсона = где панцирь окажется по прямой с отскоками от верха/низа рамки.
local BATS = {
    {1.25, 520, "R"}, {2.35, 175, "L"}, {3.45, 470, "R"}, {4.40, 165, "L"}, {5.20, 505, "R"},
    {6.00, 185, "L"}, {7.20, 470, "R"}, {8.60, 220, "L"}, {9.80, 460, "R"},
}
local START_Y = 182          -- первый удар: сам Герсон справа
local FINAL = {10.74, 320, 110} -- последний отбив: панцирь медленно уходит вверх (1080p: 9.97 с 440,135 -> 10.70 с 330,90)
local WALL_TOP, WALL_BOT = -68, 57 -- отскоки в оригинале на y 172 и 297 при центре 240

-- Free flight stays brisk even when an off-centre aim brings the next batter closer.
-- The quicker middle pair and the slower lob before the dunk are distinct beats.
local SPEED = {330, 330, 345, 430, 435, 345, 335, 330}
local HALF, OUT, FAR = 71, 95, 190

local function trace(x, y, ax, ay, budget, side, cx, top, bottom)
    local dir = side == "R" and 1 or -1
    local slope = (ay - y) / math.max(1, (ax - x) * dir)
    slope = MathUtils.clamp(slope, -2.5, 2.5)
    local stretch = math.sqrt(1 + slope * slope)
    local from_center = (x - cx) * dir
    local reach = MathUtils.clamp(budget / stretch, OUT - from_center, FAR - from_center)
    local points, distance = {}, 0
    while reach > 0 do
        local step = reach
        local wall = slope < 0 and top or bottom
        local hit = slope ~= 0 and (wall - y) / slope or math.huge
        local reflects = hit > 0.0001 and hit < reach and math.abs(x + dir * hit - cx) <= HALF
        if reflects then step = hit end
        -- Once outside the box, keep the next batter on the stage.
        if not reflects and slope ~= 0 then
            local edge = slope < 0 and 65 or 306
            local to_edge = (edge - y) / slope
            step = math.min(step, math.max(OUT - (x - cx) * dir, to_edge, 0))
        end
        x, y = x + dir * step, y + slope * step
        points[#points + 1] = {x, y}
        distance = distance + step * stretch
        if not reflects then break end
        slope, reach = -slope, reach - step
    end
    return points, distance
end

-- Двойник Герсона: вихрь за 0.22 с до удара, замах с полумесяцем, вихрь прочь
function ShellPingPong:showBatter(sx, sy, side, at)
    local facing = side == "R" and 1 or -1
    -- Положение Герсона относительно панциря в момент удара (кадры 1.20, 3.30, 4.30, 9.70 с):
    -- справа тело на ~85 px правее, слева на ~130 px левее; ноги на ~55 px ниже панциря.
    local d = GersonFX.Double("enemies/gerson/spin", sx + (side == "R" and 85 or -130), sy + 55, 1 / 20)
    d.scale_x = 2 * facing
    d.alpha = 0
    -- оригинал (2.1-2.6 с): вихрь, Герсон стоит, удар с полумесяцем, поза после удара, вихрь прочь
    self.timer:after(math.max(0, at - 0.25), function()
        self:spawnObject(d)
        self.timer:tween(0.08, d, {alpha = 1})
    end)
    self.timer:after(math.max(0, at - 0.14), function()
        d:setSprite("enemies/gerson/bat")
        d:play(1 / 20, false)
    end)
    self.timer:after(at, function()
        Assets.playSound("bump", 0.7)
        local cres = Sprite("bullets/gerson/crescent", sx + 30 * facing, sy)
        cres:setOrigin(0.5, 0.5)
        cres:setScale(2 * facing, 2)
        cres.layer = BATTLE_LAYERS["above_bullets"]
        self:spawnObject(cres)
        cres:fadeOutAndRemove(0.25)
    end)
    self.timer:after(at + 0.25, function()
        d:setSprite("enemies/gerson/spin")
        d:play(1 / 20, true)
        d:fadeOutAndRemove(0.15)
    end)
end

function ShellPingPong:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1
    local cx, cy = Game.battle.arena:getCenter()
    local ox, oy = cx - 320, cy - 240
    local lead = -0.49 -- сдвиг старта волны Kristal относительно появления рамки (сверено по кадрам)

    GersonFX.spinArena(self, -math.pi / 2, 0, 0.3)

    local function T(t) return math.max(0, (t + lead) / diff) end

    -- Начало: Герсон вспыхивает (0.6-1.0 с), замахивается на месте и уходит вихрем
    self.timer:after(T(0.6), function()
        if gerson then
            gerson:flash(nil, 0, 0, nil, {0.32, 1, 0.25})
            gerson:setAnimation("bat")
        end
    end)
    self.timer:after(T(1.4), function() GersonFX.hideGerson(self, gerson) end)

    local shell = self:spawnBullet("gerson/pingshell", BATS[1][2] + ox, START_Y + oy + MathUtils.random(-10, 10))
    shell.visible = false
    local function strike(i)
        local bat, next_bat = BATS[i], BATS[i + 1]
        if not next_bat then
            self:startDunk(shell, cx, cy, diff)
            return
        end
        local soul = Game.battle.soul
        local speed = SPEED[i] * diff
        local budget = SPEED[i] * (next_bat[1] - bat[1])
        local path, distance = trace(shell.x, shell.y, soul and soul.x or cx, soul and soul.y or cy,
            budget, next_bat[3], cx, cy + WALL_TOP, cy + WALL_BOT)
        local dest = path[#path]
        self:showBatter(dest[1], dest[2], next_bat[3], distance / speed)
        shell:launch(path, speed, function() strike(i + 1) end)
    end
    -- The actual landing time depends on where the player aimed each return.
    self.timer:after(T(BATS[1][1]), function()
        shell.visible = true
        Assets.playSound("bump", 0.7)
        strike(1)
    end)
end

function ShellPingPong:startDunk(shell, cx, cy, diff)
    local ox, oy = cx - 320, cy - 240
    local last_hit = BATS[#BATS][1]
    local function T(t) return (t - last_hit) / diff end
    local dx, dy = FINAL[2] + ox - shell.x, FINAL[3] + oy - shell.y
    shell:launch({{FINAL[2] + ox, FINAL[3] + oy}}, math.max(1, math.sqrt(dx * dx + dy * dy) / T(FINAL[1])))
    self.timer:after(T(13.98), function() self:setFinished() end)

    -- Финал по кадрам 1080p (206.43 + 9.90...11.17 с, 15 кадров/с):
    -- 9.90 Герсон прыгает из-за верха рамки (кадры leap из листа спрайтов), к 10.6 уходит за верх экрана;
    -- 10.77 падает обратно вертикально (slam -> smash), вокруг панциря у (320,110) два серых эллипса,
    -- они расходятся до ~260 px; панцирь вбит вниз с зелёным шлейфом: 10.83 y 180, 10.90 y 230,
    -- 10.97 y 285, 11.03 дно рамки -> серые звёзды; 11.10 белое кольцо R~75 у дна и белые облака, Герсон исчез.
    local bottom = cy + 71
    local fx = 320 + ox
    local leaper = GersonFX.Double("enemies/gerson/leap", fx, 165 + 30 + oy, 1 / 15, false) -- +30: под ногами в кадрах пустые строки
    leaper.alpha = 0
    self.timer:after(T(9.88), function()
        self:spawnObject(leaper)
        leaper.alpha = 1
        Assets.playSound("jump", 0.8)
        -- ноги по кадрам 1080p: 9.90 165, 10.03 155, 10.17 120, 10.30 100, 10.43 60, 10.57 35, 10.70 25
        self.timer:tween(T(10.72) - T(9.88), leaper, {y = 25 + 30 + oy}, "in-out-quad")
    end)
    self.timer:after(T(10.74), function() leaper:remove() end)

    local smasher = GersonFX.Double("enemies/gerson/slam_1", fx, 110 + oy)
    self.timer:after(T(10.74), function()
        self:spawnObject(smasher)
        Assets.playSound("rudebuster_swing", 0.7)
        for k, r in ipairs({{52, 16}, {82, 25}}) do
            self:spawnObject(PingEllipse(fx, 110 + oy, r[1], r[2], 0.36 + 0.04 * k))
        end
    end)
    self.timer:after(T(10.80), function()
        smasher:setSprite("enemies/gerson/smash")
        smasher:play(1 / 15, true)
        smasher.y = 150 + oy
        -- панцирь вбит вниз: 110 -> дно рамки за 0.26 с, с зелёным шлейфом
        shell.path = nil
        shell:setPosition(fx, 110 + oy)
        shell.dunk = true
        self.timer:tween(T(11.03) - T(10.80), shell, {y = bottom - 12}, "linear")
    end)
    self.timer:after(T(10.80), function()
        self.timer:every(1 / (30 * diff), function()
            if shell.dunk and not shell:isRemoved() then
                local ghost = Sprite(shell.sprite.texture, shell.x, shell.y)
                ghost:setOrigin(0.5, 0.5)
                ghost:setScale(shell.scale_x, shell.scale_y)
                ghost:setColor(0.2, 1, 0.2)
                ghost.alpha = 0.7
                ghost.layer = shell.layer - 1
                self:spawnObject(ghost)
                ghost:fadeOutAndRemove(0.15)
            end
        end, 7)
    end)
    self.timer:after(T(11.03), function()
        shell:remove()
        Assets.playSound("impact", 1)
        Game.battle:shakeCamera(5)
        -- серые звёзды-брызги у дна
        for i = -3, 3 do
            local st = Sprite("bullets/gerson/star", cx + i * 9, bottom - 8)
            st:setOrigin(0.5, 0.5)
            st:setScale(1)
            st:setColor(0.55, 0.55, 0.55)
            st.layer = BATTLE_LAYERS["above_bullets"]
            st.physics.speed_y = -1.5
            self:spawnObject(st)
            st:fadeOutAndRemove(0.3)
        end
    end)
    self.timer:after(T(11.10), function()
        smasher:remove()
        self:spawnObject(GersonFX.Ring(cx, bottom, 81, 0.32, {1, 1, 1}, 7))
        -- белые облака у дна по обе стороны (скриншот: светлые клубы, слева и справа)
        for _, dir in ipairs({-1, -1, -1, -1, 1, 1, 1, 1}) do
            local puff = Sprite("effects/gerson/smoke", cx + dir * MathUtils.random(20, 95), bottom - MathUtils.random(-6, 12))
            puff:setOrigin(0.5, 0.77) -- в кадре облако занимает только нижние строки 24-44
            puff:setScale(2.6 * dir, 2.6)
            local c = MathUtils.random(0.8, 1)
            puff:setColor(c, c, c)
            puff:play(0.12, false, function() puff:remove() end)
            puff.physics.speed_x = 1.8 * dir
            puff.layer = BATTLE_LAYERS["above_bullets"]
            self:spawnObject(puff)
        end
    end)
    self.timer:after(T(11.12), function()
        for _ = 1, 34 do
            -- взлетают почти до верха экрана (вершина ~12.2 с), к 12.4 разлетаются на x 120-560
            local star = self:spawnBullet("gerson/star", cx + MathUtils.random(-20, 20), bottom - 20,
                MathUtils.random(-6, 6), MathUtils.random(-16, -10), 3)
            star.physics.gravity = 0.55
        end
    end)
end

function ShellPingPong:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return ShellPingPong
