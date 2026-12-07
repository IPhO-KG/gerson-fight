-- Ход 10 (первое видео 155.63-165.9 с). Восьмиугольник, три отскакивающих панциря, потом таймер
-- влетает сбоку (в первом видео слева, во втором справа) и бьёт в 3.75 с. Дальше колонны (серая полоса ->
-- клон ныряет) по замеренным x, удар по нижней полосе, вихрь сверху; конец в 10.27 с.
-- Время — момент удара о топор от появления рамки (с), затем сторона и время полёта от края экрана.
-- Снято трекером по каждому кадру первого видео (30 кадров/с).
local ShellsTimer, super = Class(ShieldWave)

function ShellsTimer:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = -1
    self:octagonAt(0)
    self:shellB(1.30, 6, 0.55, 1.25, 215) -- U, второй удар через 1.25 с, вершина 215
    self:shellB(1.77, 4, 0.75, 1.26, 208) -- L, второй удар через 1.26 с, вершина 208
    self:shellB(2.23, 2, 0.55, 1.24, 207) -- D, второй удар через 1.24 с, вершина 207
    self.timer_time = 3.75
    self.keep_gerson = true -- в оригинале Герсон стоит справа всё время колонн
    self.timer_spec = {from = love.math.random() < 0.5 and "left" or "right", appear = 0.35}
end

-- Колонны после удара (3.75 с): начало серой полосы и её x-диапазон (абсолютные игровые координаты)
local COLUMNS = {
    {4.27, 276, 355}, {4.80, 247, 325}, {5.33, 329, 392}, {5.90, 284, 363},
    {6.47, 329, 392}, {6.97, 284, 363}, {7.53, 329, 392},
}

function ShellsTimer:sweep(side, warn_time)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local y = cy + side * arena.height / 4
    self:warnStrike(cx, y, math.pi, arena.height / 2, warn_time, arena.width / 2 + 76, arena.width / 2)
end

function ShellsTimer:afterSlam()
    for _, c in ipairs(COLUMNS) do
        self.timer:after(c[1] - 3.75, function() self:column(c[2], c[3], 0.25) end)
    end
    -- нижняя полоса белеет, клон проносится по низу справа налево (164.6-164.8 с)
    self.timer:after(8.13 - 3.75, function()
        local arena = Game.battle.arena
        local cx = arena:getCenter()
        for _, side in ipairs({-1, 1}) do
            local double = GersonFX.Double("bullets/gerson/clone_fall", cx + side * 38, arena:getTop() - 4, 1 / 15)
            self:spawnObject(double)
            self.timer:after(1.12, function() double:fadeOutAndRemove(0.22) end)
        end
    end)
    self.timer:after(8.77 - 3.75, function() self:sweep(1, 0.26) end)
    self.timer:after(10.27 - 3.75, function() self:setFinished() end)
end

return ShellsTimer
