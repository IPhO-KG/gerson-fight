-- Атака 7 (Deltarune Wiki). Скопировано покадрово с записи 1080p (Gerson_The_Hammer_of_Justice,
-- 206.43-220.27 с; координаты в пикселях игры 640x480, душа в центре 320,240).
-- Герсон бьёт панцирь молотом из точки в точку; панцирь летит по прямой с постоянной
-- скоростью и отскакивает от верхней (y 172) и нижней (y 297) стенки рамки, если до неё
-- долетает. Наклоны до и после отскока зеркальны (2.35-3.45 с: -0.59 / +0.67, точка 365,172).
-- Каждые ~4 кадра за панцирем остаётся звезда (шаг ~47 px), она висит ~1 с.
-- Финал: последний отбив отправляет панцирь вверх (345,108 к 10.6 с), Герсон над рамкой,
-- в 10.8 кольца, пикирует в низ рамки (удар 11.15 с): белое кольцо, дым по бокам,
-- фонтан звёзд вверх (11.4) и их падение (11.8-13.4). Конец хода 13.83 с.
local ShellPingPong, super = Class(Wave)

function ShellPingPong:init()
    super.init(self)
    self.time = 13.83 + 0.15 -- рамка уходит в ~13.6 с записи
    self:setArenaSize(142, 142)
end

-- Путь панциря: {время, x, y, кто бьёт ("R"/"L") или nil для отскока от стенки}
local PATH = {
    {1.25, 520, 182, "R"},
    {2.35, 175, 283, "L"},
    {nil, 365, 172},
    {3.45, 470, 240, "R"},
    {nil, 332, 297},
    {4.40, 165, 237, "L"},
    {5.20, 505, 170, "R"},
    {6.00, 185, 312, "L"},
    {nil, 338, 172},
    {7.20, 470, 272, "R"},
    {nil, 395, 172},
    {nil, 300, 297},
    {8.60, 220, 212, "L"},
    {nil, 330, 297},
    {9.80, 460, 168, "R"},
    {10.60, 345, 108},
}

-- Время для точек отскока: по доле длины пути между соседними отбивами
local function timedPath()
    local out = {}
    local i = 1
    while i <= #PATH do
        local p = PATH[i]
        table.insert(out, {p[1], p[2], p[3], p[4]})
        i = i + 1
    end
    local k = 1
    while k < #out do
        local j = k + 1
        while out[j][1] == nil do j = j + 1 end
        local total, lens = 0, {}
        for m = k, j - 1 do
            local l = math.sqrt((out[m + 1][2] - out[m][2]) ^ 2 + (out[m + 1][3] - out[m][3]) ^ 2)
            table.insert(lens, l); total = total + l
        end
        local acc = 0
        for m = k + 1, j - 1 do
            acc = acc + lens[m - k]
            out[m][1] = out[k][1] + (out[j][1] - out[k][1]) * acc / total
        end
        k = j
    end
    return out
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

    local path = timedPath()
    local function T(t) return math.max(0, (t + lead) / diff) end

    -- Начало: Герсон вспыхивает (0.6-1.0 с), замахивается на месте и уходит вихрем
    self.timer:after(T(0.6), function()
        if gerson then
            gerson:setAnimation("bat")
        end
    end)
    self.timer:after(T(1.4), function() GersonFX.hideGerson(self, gerson) end)

    local shell = self:spawnBullet("gerson/pingshell", path[1][2] + ox, path[1][3] + oy)
    shell.visible = false
    self.timer:after(T(path[1][1]), function() shell.visible = true end)

    for i, p in ipairs(path) do
        if p[4] and i > 1 then self:showBatter(p[2] + ox, p[3] + oy, p[4], T(p[1])) end
        local nxt = path[i + 1]
        if nxt then
            self.timer:after(T(p[1]), function()
                shell:launch(nxt[2] + ox, nxt[3] + oy, T(nxt[1]) - T(p[1]))
            end)
        end
    end

    -- Финал (низ рамки берём в момент удара: в начале волны рамка ещё растёт)
    local bottom = cy + 71
    local diver = GersonFX.Double("enemies/gerson/hammer_up", 320 + ox, 150 + oy, 1 / 12)
    diver.alpha = 0
    self.timer:after(T(10.0), function()
        self:spawnObject(diver)
        diver:setWhite(true)
        self.timer:tween(0.1, diver, {alpha = 1})
        Assets.playSound("jump", 0.8)
    end)
    self.timer:after(T(10.3), function() diver:setWhite(false) end)
    self.timer:after(T(10.6), function()
        shell:remove()
        diver:setSprite("enemies/gerson/spin"); diver:play(1 / 20, true)
    end)
    self.timer:after(T(10.72), function()
        self:spawnObject(GersonFX.Ring(320 + ox, 150 + oy, 60, 0.3, {0.6, 0.6, 0.6}))
        diver:setSprite("enemies/gerson/dash"); diver:play(1 / 15, true)
        diver.rotation = math.pi / 2
        self.timer:tween(T(11.0) - T(10.72), diver, {y = bottom + 10}, "in-quad")
    end)
    self.timer:after(T(11.0), function()
        diver:remove()
        Assets.playSound("impact", 1)
        Game.battle:shakeCamera(5)
        self:spawnObject(GersonFX.Ring(cx, bottom - 6, 50, 0.35, {1, 1, 1}))
        -- серые клубы дыма у низа рамки расходятся в стороны (11.2-11.9 с)
        for _, dir in ipairs({-1, -1, -1, 1, 1, 1}) do
            local puff = Sprite("effects/gerson/smoke", cx + dir * MathUtils.random(40, 110), bottom - MathUtils.random(0, 20))
            puff:setOrigin(0.5, 0.5)
            puff:setScale(3 * dir, 3)
            puff:setColor(0.55, 0.55, 0.55)
            puff:play(0.12, false, function() puff:remove() end)
            puff.physics.speed_x = 2.2 * dir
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
