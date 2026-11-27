-- Ход 11. Арена вытягивается в длинную плоскую полосу. Над ней появляются ряды
-- клонов Герсона; серые колонны на полу показывают, куда они упадут (чем ярче,
-- тем скорее), клон вспыхивает белым и падает. В каждом ряду есть просвет.
local CloneRows, super = Class(Wave)

local SLOTS, SLOT_W = 9, 49 -- 9 колонок по 49 = 441 (первое видео: обводка арены x 99-547, y 204-276)

function CloneRows:init()
    super.init(self)
    self.time = 13
    self:setArenaSize(SLOTS * SLOT_W, 66)
    self:setArenaPosition(323, 240)
end

function CloneRows:slotX(i)
    local arena = Game.battle.arena
    return arena:getLeft() + SLOT_W * (i - 0.5)
end

-- Один клон: появляется над ареной, колонна-предупреждение, белая вспышка, падение
function CloneRows:drop(i, delay)
    local arena = Game.battle.arena
    local x = self:slotX(i)
    local top, bottom = arena:getTop(), arena:getBottom()

    local d = GersonFX.Double("bullets/gerson/clone_fall", x, top - 6, 1 / 15)
    d.alpha = 0
    self:spawnObject(d)
    self.timer:tween(0.2, d, {alpha = 1})

    local warn = GersonFX.Warn(x, (top + bottom) / 2, SLOT_W - 4, bottom - top, 0, delay)
    self:spawnObjectTo(Game.battle.mask, warn)

    self.timer:after(delay - 0.12, function() d:setWhite(true) end)
    self.timer:after(delay, function()
        d:remove()
        self:spawnBullet("gerson/clone", x, bottom + 4, top - 6, SLOT_W / 2 - 4)
    end)
end

-- Ряд: все слоты, кроме просвета, падают по очереди слева направо
function CloneRows:row(gap_from, gap_size, delay, stagger)
    local k = 0
    for i = 1, SLOTS do
        if i < gap_from or i >= gap_from + gap_size then
            self:drop(i, delay + k * stagger)
            k = k + 1
        end
    end
end

function CloneRows:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1
    GersonFX.hideGerson(self, gerson)

    self.timer:script(function(wait)
        wait(0.5)
        -- Разминка: одиночные клоны прямо над душой
        for _ = 1, 3 do
            local soul = Game.battle.soul
            local arena = Game.battle.arena
            local i = soul and MathUtils.clamp(math.floor((soul.x - arena:getLeft()) / SLOT_W) + 1, 1, SLOTS) or 5
            self:drop(i, 0.6 / diff)
            wait(0.75 / diff)
        end
        wait(0.4)
        -- Ряды с просветом: сначала широкий, потом в один слот
        local gaps = {3, 3, 2, 2, 2, 1, 1, 1}
        for _, size in ipairs(gaps) do
            local from = love.math.random(1, SLOTS - size + 1)
            self:row(from, size, 0.7 / diff, 0.04)
            wait(1.15 / diff)
        end
    end)
end

function CloneRows:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return CloneRows
