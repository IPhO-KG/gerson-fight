-- Ход 14, финал. Восьмиугольник, густые панцири со всех сторон, молот-таймер.
-- После удара душа красная: серые полосы через арену (диагонали, вертикаль,
-- горизонталь), белый силуэт Герсона появляется за краем и проносится вдоль полосы.
-- В конце 8 клонов окружают арену кольцом, вспыхивают и сходятся в центр.
local Finale, super = Class(ShieldWave)

function Finale:init()
    super.init(self)
    self.time = 16
    self:octagonAt(0)
    self:stream(0, 6.6, {gap = 0.38, yellow = 0.3, shells = 0.6, dirs = {0, 1, 2, 3, 4, 5, 6, 7}})
    self.timer_time = 7.8
end

local ANGLES = {math.pi / 4, -math.pi / 4, math.pi / 2, 0, -math.pi / 4, math.pi / 2, math.pi / 4, 0}

-- Полоса и рывок вдоль неё. offset сдвигает полосу поперёк.
function Finale:band(angle, offset, warn_time)
    local cx, cy = Game.battle.arena:getCenter()
    local x = cx - math.sin(angle) * offset
    local y = cy + math.cos(angle) * offset
    self:spawnObjectTo(Game.battle.mask, GersonFX.Warn(x, y, 400, 58, angle, warn_time))

    -- Белый силуэт за краем, откуда начнётся рывок
    local sx, sy = x - math.cos(angle) * 170, y - math.sin(angle) * 170
    local d = GersonFX.Double("bullets/gerson/dash", sx, sy)
    d:setOrigin(0.5, 0.5)
    d:setScale(1.5)
    d.rotation = angle - math.pi / 2
    d:setWhite(true)
    d.alpha = 0
    self:spawnObject(d)
    self.timer:tween(0.15, d, {alpha = 1})

    self.timer:after(warn_time, function()
        d:remove()
        Assets.playSound("rudebuster_swing", 0.7)
        self:spawnBullet("gerson/dash", x, y, angle, 32)
    end)
end

-- Кольцо из 8 клонов вокруг арены. Это зрелище, а не удар: в оригинале оно
-- не ранит, после него Герсон просто встаёт с поднятым молотом.
function Finale:ring()
    local cx, cy = Game.battle.arena:getCenter()
    local doubles = {}
    for i = 0, 7 do
        local a = i * math.pi / 4
        local d = GersonFX.Double("bullets/gerson/clone_fall", cx + math.cos(a) * 160, cy + math.sin(a) * 160)
        d:setOrigin(0.5, 0.5)
        d.rotation = a + math.pi / 2 -- молотом к центру
        d.alpha = 0
        self:spawnObject(d)
        self.timer:tween(0.3, d, {alpha = 1})
        table.insert(doubles, d)
    end
    self.timer:after(0.8, function()
        for _, d in ipairs(doubles) do d:setWhite(true) end
        self:spawnObjectTo(Game.battle.mask, GersonFX.Warn(cx, cy, 200, 200, 0, 0.5))
    end)
    self.timer:after(1.3, function()
        Assets.playSound("impact", 1)
        Game.battle:shakeCamera(6)
        for _, d in ipairs(doubles) do
            self.timer:tween(0.15, d, {x = cx, y = cy}, "in-quad", function() d:fadeOutAndRemove(0.2) end)
        end
        self:spawnObject(GersonFX.Ring(cx, cy, 140, 0.5))
    end)
end

function Finale:afterSlam()
    self.timer:script(function(wait)
        wait(0.7)
        for i, angle in ipairs(ANGLES) do
            self:band(angle, (i % 2 == 0) and 30 or -30, 0.55)
            wait(0.6)
        end
        wait(0.3)
        self:ring()
        wait(2)
        -- Герсон возвращается и поднимает молот
        local gerson = self:getAttackers()[1]
        if gerson then
            GersonFX.restoreGerson(self, gerson)
            gerson:setAnimation("hammer_up")
        end
    end)
end

return Finale
