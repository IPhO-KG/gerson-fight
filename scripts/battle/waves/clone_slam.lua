-- Атака: арена вытягивается в длинную полосу, сверху падают клоны Герсона.
-- Серая полоса на полу показывает, куда придётся удар.
local CloneSlam, super = Class(Wave)

function CloneSlam:init()
    super.init(self)
    self.time = 8
    self:setArenaSize(420, 64)
    self:setArenaOffset(0, 30)
end

function CloneSlam:slamAt(x)
    local arena = Game.battle.arena
    local top, bottom = arena:getTop(), arena:getBottom()

    local warn = Rectangle(x - 34, top, 68, bottom - top)
    warn:setColor(0.6, 0.6, 0.6, 0.45)
    self:spawnObjectTo(Game.battle.mask, warn)
    self.timer:after(0.55, function()
        warn:remove()
        self:spawnBullet("gerson/clone", x, bottom + 4)
    end)
end

function CloneSlam:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1
    local arena = Game.battle.arena
    local left, right = arena:getLeft() + 34, arena:getRight() - 34

    if gerson then
        gerson:setAnimation("spin")
        self.timer:tween(0.4, gerson, {alpha = 0})
    end

    local n = 0
    self.timer:every(0.75 / diff, function()
        n = n + 1
        local soul = Game.battle.soul
        if n % 3 == 0 then
            -- Пара клонов с двух сторон от души
            local sx = soul and soul.x or (left + right) / 2
            self:slamAt(MathUtils.clamp(sx - 90, left, right))
            self:slamAt(MathUtils.clamp(sx + 90, left, right))
        else
            -- Один клон прямо по душе
            local sx = soul and soul.x or MathUtils.random(left, right)
            self:slamAt(MathUtils.clamp(sx + MathUtils.random(-10, 10), left, right))
        end
    end)
end

function CloneSlam:onEnd()
    local gerson = self:getAttackers()[1]
    if gerson then
        gerson.alpha = 1
        gerson:setAnimation("idle")
    end
end

return CloneSlam
