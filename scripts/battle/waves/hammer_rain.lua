-- Атака: арена поворачивается ромбом, сверху справа сыплются крутящиеся молоты
local HammerRain, super = Class(Wave)

function HammerRain:init()
    super.init(self)
    self.time = 8
    self:setArenaSize(110, 110)
    self:setArenaRotation(math.pi / 4)
end

function HammerRain:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1
    local cx = Game.battle.arena:getCenter()

    Assets.playSound("jump", 0.8)

    -- Молоты летят волнами: 1 с плотный поток, 0.4 с передышка
    local t = 0
    self.timer:every(1 / 30, function()
        t = t + 1 / 30
        if t % 1.4 > 1 then return end
        if love.math.random() > 0.22 * diff then return end
        local x = MathUtils.random(cx - 60, cx + 260)
        local vx = MathUtils.random(-4.5, -1.5)
        local vy = MathUtils.random(0, 2)
        self:spawnBullet("gerson/minihammer", x, -30, vx, vy)
    end)
    self.timer:every(0.5, function() Assets.playSound("heavyswing", 0.3) end)
end

return HammerRain
