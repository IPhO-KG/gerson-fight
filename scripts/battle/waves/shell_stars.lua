-- Атака: Герсон прячется в панцирь и носится вокруг арены, оставляя звёзды
local ShellStars, super = Class(Wave)

function ShellStars:init()
    super.init(self)
    self.time = 8
    self:setArenaSize(142, 142)
end

function ShellStars:launch(diff)
    local arena = Game.battle.arena
    local from_right = love.math.random() < 0.5
    local x = from_right and SCREEN_WIDTH + 40 or -40
    local y = MathUtils.random(arena:getTop() - 40, arena:getBottom() + 40)
    -- Целимся в случайную точку арены
    local tx = MathUtils.random(arena:getLeft() + 20, arena:getRight() - 20)
    local ty = MathUtils.random(arena:getTop() + 20, arena:getBottom() - 20)
    local angle = MathUtils.angle(x, y, tx, ty)
    Assets.playSound("wing", 0.7)
    self:spawnBullet("gerson/shell", x, y, angle, 9 * diff, 3)
end

function ShellStars:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1

    -- Герсон закручивается и исчезает
    if gerson then
        gerson:setAnimation("spin")
        self.timer:tween(0.4, gerson, {alpha = 0})
    end

    self.timer:after(0.5, function() self:launch(diff) end)
    self.timer:after(2.7, function() self:launch(diff) end)
    self.timer:after(4.9, function() self:launch(diff) end)
    if diff > 1 then
        self.timer:after(5.8, function() self:launch(diff) end)
    end
end

function ShellStars:onEnd()
    local gerson = self:getAttackers()[1]
    if gerson then
        gerson.alpha = 1
        gerson:setAnimation("idle")
    end
end

return ShellStars
