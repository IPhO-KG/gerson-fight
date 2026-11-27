-- Ход 10. Панцири и стрелки, сверху спускается молот-таймер. После удара душа
-- красная: Герсон бьёт колоннами в левую/правую половину арены (серая подсветка
-- заранее), падает серпом, потом проносится горизонтально по нижней и верхней половине.
local ShellsTimer, super = Class(ShieldWave)

function ShellsTimer:init()
    super.init(self)
    self.time = 10.5
    self:stream(0, 3.2, {gap = 0.5, yellow = 0.3, shells = 0.4, speed = 5.5})
    self.timer_time = 4.2
end

-- Колонна: подсветка половины арены, белый силуэт сверху, клон падает
function ShellsTimer:column(side, warn_time)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local half = arena.width / 2
    local x = cx + side * half / 2
    local top, bottom = arena:getTop(), arena:getBottom()

    self:spawnObjectTo(Game.battle.mask, GersonFX.Warn(x, cy, half, arena.height, 0, warn_time))
    local d = GersonFX.Double("bullets/gerson/clone_fall", x, top - 4, 1 / 15)
    d:setWhite(true)
    d.alpha = 0
    self:spawnObject(d)
    self.timer:tween(0.2, d, {alpha = 1})
    self.timer:after(warn_time, function()
        d:remove()
        self:spawnBullet("gerson/clone", x, bottom + 4, top - 4, half / 2 - 2)
    end)
end

-- Серп: большой полумесяц падает по половине арены, вращаясь
function ShellsTimer:crescent(side, warn_time)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local half = arena.width / 2
    local x = cx + side * half / 2
    self:spawnObjectTo(Game.battle.mask, GersonFX.Warn(x, cy, half, arena.height, 0, warn_time))
    self.timer:after(warn_time, function()
        Assets.playSound("rudebuster_swing", 0.7)
        self:spawnBullet("gerson/dash", x, cy, math.pi / 2, 26, "bullets/gerson/crescent")
    end)
end

-- Горизонтальный рывок по нижней (1) или верхней (-1) половине
function ShellsTimer:sweep(side, warn_time)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local y = cy + side * arena.height / 4
    self:spawnObjectTo(Game.battle.mask, GersonFX.Warn(cx, y, arena.width, arena.height / 2, 0, warn_time))
    self.timer:after(warn_time, function()
        Assets.playSound("rudebuster_swing", 0.7)
        self:spawnBullet("gerson/dash", cx, y, math.pi, 30, "enemies/gerson/dash_2", 0)
    end)
end

function ShellsTimer:afterSlam()
    self.timer:script(function(wait)
        wait(0.7)
        self:column(-1, 0.55); wait(0.75)
        self:column(1, 0.5); wait(0.7)
        self:crescent(-1, 0.45); wait(0.6)
        self:crescent(1, 0.45); wait(0.6)
        self:sweep(1, 0.5); wait(0.7)
        self:sweep(-1, 0.45); wait(0.65)
        self:column(1, 0.4)
    end)
end

return ShellsTimer
