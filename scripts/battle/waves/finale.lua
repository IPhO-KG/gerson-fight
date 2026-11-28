-- Ход 14, финал. Восьмиугольник, густые панцири со всех сторон, молот-таймер.
-- После удара душа красная: серые полосы через арену (диагонали, вертикаль,
-- горизонталь), белый силуэт Герсона появляется за краем и проносится вдоль полосы.
-- В конце 8 клонов окружают арену кольцом, вспыхивают и сходятся в центр.
local Finale, super = Class(ShieldWave)

function Finale:init()
    super.init(self)
    self.time = -1
    self:octagonAt(0)
    self:stream(0, 6.6, {gap = 0.38, yellow = 0.3, shells = 0.6, dirs = {0, 1, 2, 3, 4, 5, 6, 7}})
    self.timer_time = 7.8
    self.timer_spec = {from = "left", appear = 0.35}
end

-- Seconds after the side impact, direction (in eighth turns), lane offset.
-- The first pass visits each side; the last few warnings overlap in pairs.
local STRIKES = {
    {0.42, 3, 0}, {0.93, 2, -18}, {1.46, 1, 22}, {1.96, 0, 4},
    {2.46, 7, 12}, {2.97, 6, -18}, {3.46, 5, 14}, {3.97, 4, -16},
    {4.35, 3, 25}, {4.52, 1, -24}, {5.00, 7, 0}, {5.20, 6, 20},
    {5.52, 5, 22}, {5.70, 4, -15}, {6.00, 2, -12},
}

function Finale:band(direction, offset)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local a = direction * math.pi / 4
    local dx, dy = math.cos(a), math.sin(a)
    local edge = arena.width / (2 * math.max(math.abs(dx), math.abs(dy)))
    self:warnStrike(cx - dy * offset, cy + dx * offset, a, 53, 0.30, edge + 68, 0)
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
        local spin = GersonFX.Double("enemies/gerson/spin", cx, cy, 1 / 30)
        spin:setOrigin(0.5, 0.5)
        self:spawnObject(spin)
        spin:fadeOutAndRemove(0.22)
    end)
end

function Finale:afterSlam()
    for _, strike in ipairs(STRIKES) do
        self.timer:after(strike[1], function() self:band(strike[2], strike[3]) end)
    end
    self.timer:after(6.98, function() self:ring() end)
    self.timer:after(8.64, function()
        local gerson = self:getAttackers()[1]
        if gerson then
            self:reappear()
            self.timer:after(0.18, function() gerson:setAnimation("hammer_up") end)
        end
    end)
    self.timer:after(10.20, function() self:setFinished() end)
end

return Finale
