-- Атака: арена с шлейфом поворачивается ромбом, Герсон прыгает,
-- а сверху справа сыплются крутящиеся двуглавые молоты
local HammerRain, super = Class(Wave)

-- Шлейф поворачивающейся арены: зелёный контур, который быстро гаснет
local Ghost, ghost_super = Class(Object)

function Ghost:init(x, y, size, rotation)
    ghost_super.init(self, x, y)
    self.size = size
    self.rotation = rotation
    self.life = 0.25
end

function Ghost:update()
    self.life = self.life - DT
    if self.life <= 0 then self:remove() end
    ghost_super.update(self)
end

function Ghost:draw()
    local h = self.size / 2
    love.graphics.setLineWidth(3)
    Draw.setColor(0, 0.75, 0, self.life / 0.25 * 0.6)
    love.graphics.rectangle("line", -h, -h, self.size, self.size)
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)
end

function HammerRain:init()
    super.init(self)
    self.time = 8
    self:setArenaSize(110, 110)
end

function HammerRain:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()

    -- Поворот арены в ромб за 0.4 с, с шлейфом
    arena.rotation = 0
    self.timer:tween(0.4, arena, {rotation = math.pi / 4}, "out-quad")
    self.timer:during(0.4, function()
        self:spawnObject(Ghost(cx, cy, 110, arena.rotation))
    end)

    -- Герсон подпрыгивает перед каждой волной молотов
    if gerson then
        local base_y = gerson.y
        self.timer:every(1.4, function()
            Assets.playSound("jump", 0.6)
            self.timer:tween(0.2, gerson, {y = base_y - 40}, "out-quad", function()
                self.timer:tween(0.2, gerson, {y = base_y}, "in-quad")
            end)
        end)
        self.gerson_y = base_y
    end

    -- Молоты летят волнами: 1 с поток, 0.4 с передышка
    local t = 0
    self.timer:every(1 / 30, function()
        t = t + 1 / 30
        if t < 0.5 or t % 1.4 > 1 then return end
        if love.math.random() > 0.16 * diff then return end
        local x = MathUtils.random(cx - 40, cx + 260)
        local vx = MathUtils.random(-4.5, -1.5)
        local vy = MathUtils.random(0, 2)
        self:spawnBullet("gerson/minihammer", x, -40, vx, vy)
    end)
    self.timer:every(0.5, function() Assets.playSound("heavyswing", 0.3) end)
end

function HammerRain:onEnd()
    local gerson = self:getAttackers()[1]
    if gerson and self.gerson_y then gerson.y = self.gerson_y end
end

return HammerRain
