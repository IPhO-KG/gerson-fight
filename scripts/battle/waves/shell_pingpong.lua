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
PingEllipse = Class(Object)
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
    local k = 1 + 2.3 * p
    love.graphics.setLineWidth(math.max(1, 8 * (1 - p)))
    Draw.setColor(0.6, 0.6, 0.6, 1 - p * p)
    love.graphics.ellipse("line", 0, 0, self.rx * k, self.ry * k)
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)
end

function ShellPingPong:init()
    super.init(self)
    self.time = 13.83 + 0.15 -- рамка уходит в ~13.6 с записи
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
local FINAL = {10.70, 330, 90} -- последний отбив: панцирь медленно уходит вверх (1080p: 9.97 с 440,135 -> 10.70 с 330,90)
local WALL_TOP, WALL_BOT = -68, 57 -- отскоки в оригинале на y 172 и 297 при центре 240

-- Скорость панциря между отбивами (1080p: длина пути / время): 360/1.1, 345/1.1, 326/0.95, 347/0.8,
-- 351/0.8, 373/1.2, 399/1.4, 322/1.2 px/с. Вторая запись (09.51.02) с другим путём души: те же
-- времена отбивов (+4.35 с), но Герсон стоит в других местах (x 158..495) - то есть панцирь летит
-- с этой скоростью куда прицелен, а отбивающий появляется там, где панцирь окажется к сроку.
local SPEED = {327, 314, 343, 434, 438, 311, 285, 268}
local LINGER = 54 -- у отскока панцирь замирает: это "съедает" ~54 px пути (см. pingshell.lua)
local HALF = 71   -- половина рамки: стенки есть только над/под ней
local OUT = 95    -- отбивающий Герсон всегда снаружи рамки
local FAR = 180   -- и не дальше этого от центра (в записях отбивающие на x 158..505)

-- Полёт из (x,y) в душу (ax,ay): путь budget пикселей с отскоками от верха/низа рамки,
-- потом (если панцирь ещё не вылетел из рамки на нужную сторону) - до выхода из неё.
local function trace(x, y, ax, ay, budget, side, cx, top, bot)
    local sgn = side == "R" and 1 or -1
    local ux, uy = ax - x, ay - y
    local l = math.sqrt(ux * ux + uy * uy)
    if l < 1 then ux, uy, l = sgn, 0, 1 end
    ux, uy = ux / l, uy / l
    if ux * sgn < 0.35 then -- не даём уйти в вертикаль или назад
        ux = sgn * 0.35
        uy = (uy >= 0 and 1 or -1) * math.sqrt(1 - 0.35 ^ 2)
    end
    local pts = {}
    local function outside() return (x - cx) * sgn >= OUT end
    for _ = 1, 24 do
        local tw = math.huge
        if uy < 0 and y >= top then tw = (top - y) / uy end
        if uy > 0 and y <= bot then tw = (bot - y) / uy end
        if tw < math.huge and math.abs(x + ux * tw - cx) > HALF then tw = math.huge end -- мимо рамки
        local need
        if budget > 0 then
            need = budget
            local lim = ((cx + sgn * FAR) - x) / ux -- не улетать за край, где Герсону не встать
            if lim < need then need = math.max(lim, 0) end
        elseif not outside() then need = ((cx + sgn * OUT) - x) / ux
        else break end
        if tw > 0.01 and tw < need then
            x, y = x + ux * tw, y + uy * tw
            table.insert(pts, {x, y})
            uy = -uy
            budget = budget - tw - LINGER
        else
            x, y = x + ux * need, y + uy * need
            budget = 0
            if outside() then break end
        end
    end
    table.insert(pts, {x, y})
    return pts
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
            gerson:setAnimation("bat")
        end
    end)
    self.timer:after(T(1.4), function() GersonFX.hideGerson(self, gerson) end)

    local shell = self:spawnBullet("gerson/pingshell", BATS[1][2] + ox, START_Y + oy)
    shell.visible = false
    self.timer:after(T(BATS[1][1]), function() shell.visible = true end)

    for i, bat in ipairs(BATS) do
        self.timer:after(T(bat[1]), function()
            local acx, acy = Game.battle.arena:getCenter()
            local nxt = BATS[i + 1]
            if nxt then
                local soul = Game.battle.soul
                local sx, sy = soul and soul.x or acx, soul and soul.y or acy
                local dt = T(nxt[1]) - T(bat[1])
                local pts = trace(shell.x, shell.y, sx, sy, SPEED[i] * dt * diff, nxt[3], acx, acy + WALL_TOP, acy + WALL_BOT)
                shell:launchPath(pts, dt)
                local e = pts[#pts]
                self:showBatter(e[1], e[2], nxt[3], dt)
            else
                shell:launch(FINAL[2] + ox, FINAL[3] + oy, T(FINAL[1]) - T(bat[1]))
            end
        end)
    end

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
        for k, r in ipairs({{60, 18}, {115, 34}}) do
            self:spawnObject(PingEllipse(fx, 110 + oy, r[1], r[2], 0.36 + 0.04 * k))
        end
    end)
    self.timer:after(T(10.80), function()
        smasher:setSprite("enemies/gerson/smash")
        smasher:play(1 / 15, true)
        smasher.y = 150 + oy
        -- панцирь вбит вниз: 110 -> дно рамки за 0.26 с, с зелёным шлейфом
        shell.flying = false
        shell.star_timer = 1e9
        shell:setPosition(fx, 110 + oy)
        shell.dunk = true
        self.timer:tween(T(11.03) - T(10.80), shell, {y = bottom - 12}, "linear")
    end)
    self.timer:after(T(10.80), function()
        self.timer:during(T(11.03) - T(10.80), function()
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
        end, nil)
    end)
    self.timer:after(T(11.03), function()
        shell:remove()
        Assets.playSound("impact", 1)
        Game.battle:shakeCamera(5)
        -- серые звёзды-брызги у дна
        for i = -3, 3 do
            local st = Sprite("bullets/gerson/star", cx + i * 9, bottom - 8)
            st:setOrigin(0.5, 0.5)
            st:setScale(2)
            st:setColor(0.55, 0.55, 0.55)
            st.layer = BATTLE_LAYERS["above_bullets"]
            st.physics.speed_y = -1.5
            self:spawnObject(st)
            st:fadeOutAndRemove(0.3)
        end
    end)
    self.timer:after(T(11.10), function()
        smasher:remove()
        self:spawnObject(GersonFX.Ring(cx, bottom, 100, 0.4, {1, 1, 1}, 10))
        -- белые облака у дна по обе стороны (скриншот: светлые клубы, слева и справа)
        for _, dir in ipairs({-1, -1, -1, -1, 1, 1, 1, 1}) do
            local puff = Sprite("effects/gerson/smoke", cx + dir * MathUtils.random(20, 95), bottom - MathUtils.random(-6, 12))
            puff:setOrigin(0.5, 0.77) -- в кадре облако занимает только нижние строки 24-44
            puff:setScale(4 * dir, 4)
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
