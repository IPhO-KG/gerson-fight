-- Ходы 6 и 12 (на 12-м гуще и с тремя огромными молотами). Арена с шлейфом поворачивается ромбом. Герсон прыгает по правой
-- стороне и швыряет молоты фонтаном: они летят дугой через арену. В конце сверху
-- проходят два огромных молота.
local HammerFountain, super = Class(Wave)

function HammerFountain:init()
    super.init(self)
    self.time = 13
    self:setArenaSize(110, 110)
    self.rate = 9         -- молотов в секунду
    self.giants = 2       -- сколько огромных молотов в конце
end

-- Позиции Герсона относительно его обычного места
local SPOTS = {{0, 0}, {-25, -40}, {20, -20}, {-40, -10}, {10, -55}, {-15, 15}}

function HammerFountain:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()

    GersonFX.spinArena(self, 0, math.pi / 4, 0.4)

    if not gerson then return end
    if (gerson.turn or 0) > 8 then
        self.rate, self.giants = 12, 3
    end
    self.gerson_home = {gerson.x, gerson.y}
    local hx, hy = gerson.x, gerson.y
    gerson:setAnimation("throw")

    self.throwing = true
    local acc = 0
    self.timer:every(1 / 30, function()
        if not self.throwing then return end
        acc = acc + self.rate * diff / 30
        while acc >= 1 do
            acc = acc - 1
            -- Молот вылетает из-над головы Герсона и летит дугой влево к арене
            local sx, sy = gerson.x - 10, gerson.y - 95
            local vx = MathUtils.random(-6.2, -2.6) * (sx - cx) / 200
            local vy = MathUtils.random(-9.5, -6)
            self:spawnBullet("gerson/minihammer", sx, sy, vx, vy, 0.34)
        end
    end)
    self.timer:every(0.25, function()
        if self.throwing then Assets.playSound("heavyswing", 0.25) end
    end)

    -- Прыжки между точками
    self.timer:script(function(wait)
        local last = 1
        wait(1.4)
        while self.throwing do
            local i
            repeat i = love.math.random(#SPOTS) until i ~= last
            last = i
            local tx, ty = hx + SPOTS[i][1], hy + SPOTS[i][2]
            gerson:setAnimation("jump")
            Assets.playSound("jump", 0.5)
            self.timer:tween(0.25, gerson, {x = tx, y = ty}, "out-quad")
            wait(0.3)
            if not self.throwing then break end
            gerson:setAnimation("throw")
            wait(1.3)
        end
    end)

    -- Финал: огромные молоты
    self.timer:after(9.6, function()
        self.throwing = false
        gerson:setAnimation("dash")
    end)
    for k = 1, self.giants do
        self.timer:after(9.9 + (k - 1) * 1.1, function()
            Assets.playSound("heavyswing", 0.8)
            local side = (k % 2 == 1) and -1 or 1
            self:spawnBullet("gerson/bighammer", cx + side * 70, -90, cx - side * 10, SCREEN_HEIGHT + 120, 1.8)
        end)
    end
end

function HammerFountain:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return HammerFountain
