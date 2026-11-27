-- Атака: серая полоса через арену (по диагонали, вертикали или горизонтали),
-- затем Герсон проносится вдоль неё. Стой вне полосы.
local DiveSlam, super = Class(Wave)

-- Полоса-предупреждение
local Band, band_super = Class(Object)

function Band:init(x, y, angle, width, life)
    band_super.init(self, x, y)
    self.rotation = angle
    self.band_width = width
    self.life = life
    self.max_life = life
end

function Band:update()
    self.life = self.life - DT
    if self.life <= 0 then self:remove() end
    band_super.update(self)
end

function Band:draw()
    local blink = (self.life < 0.2 and math.floor(self.life * 30) % 2 == 0) and 0.2 or 0.45
    Draw.setColor(0.75, 0.75, 0.75, blink)
    love.graphics.rectangle("fill", -300, -self.band_width / 2, 600, self.band_width)
    Draw.setColor(1, 1, 1, 1)
end

function DiveSlam:init()
    super.init(self)
    self.time = 8
    self:setArenaSize(142, 142)
end

local ANGLES = {math.pi / 4, -math.pi / 4, math.pi / 2, 0}

function DiveSlam:dive(angle, offset, diff)
    local cx, cy = Game.battle.arena:getCenter()
    -- Сдвиг полосы перпендикулярно её направлению
    local x = cx - math.sin(angle) * offset
    local y = cy + math.cos(angle) * offset
    local warn_time = 0.65 / math.sqrt(diff)
    self:spawnObjectTo(Game.battle.mask, Band(x, y, angle, 60, warn_time))
    self.timer:after(warn_time, function()
        Assets.playSound("rudebuster_swing", 0.7)
        self:spawnBullet("gerson/dash", x, y, angle, 30)
    end)
end

function DiveSlam:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1

    if gerson then
        gerson:setAnimation("spin")
        self.timer:tween(0.4, gerson, {alpha = 0})
    end

    local last
    self.timer:every(1.0 / diff, function()
        local angle
        repeat angle = TableUtils.pick(ANGLES) until angle ~= last
        last = angle
        self:dive(angle, MathUtils.random(-32, 32), diff)
        -- На повышенной сложности вторая полоса крест-накрест
        if diff > 1 then
            self:dive(angle + math.pi / 2, MathUtils.random(-32, 32), diff)
        end
    end)
end

function DiveSlam:onEnd()
    local gerson = self:getAttackers()[1]
    if gerson then
        gerson.alpha = 1
        gerson:setAnimation("idle")
    end
end

return DiveSlam
