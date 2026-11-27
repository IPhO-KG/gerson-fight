-- Крутящийся панцирь: влетает с края экрана, рикошетит вокруг арены
-- и оставляет за собой хвост из звёзд.
local Shell, super = Class(Bullet)

function Shell:init(x, y, angle, speed, bounces)
    super.init(self, x, y)
    self:setSprite("bullets/gerson/shell", 1 / 30, true)
    self:setScale(1)

    self.vx = math.cos(angle) * speed
    self.vy = math.sin(angle) * speed
    self.bounces = bounces or 3
    self.star_timer = 0

    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 14)
    self.remove_offscreen = false
    self.destroy_on_hit = false
end

function Shell:update()
    self.x = self.x + self.vx * DTMULT
    self.y = self.y + self.vy * DTMULT

    -- Рикошет от невидимой рамки вокруг арены
    local arena = Game.battle.arena
    local m = 60
    local bounced = false
    if self.bounces > 0 and arena then
        if self.x < arena:getLeft() - m and self.vx < 0 then self.vx = -self.vx; bounced = true end
        if self.x > arena:getRight() + m and self.vx > 0 then self.vx = -self.vx; bounced = true end
        if self.y < arena:getTop() - m and self.vy < 0 then self.vy = -self.vy; bounced = true end
        if self.y > arena:getBottom() + m and self.vy > 0 then self.vy = -self.vy; bounced = true end
    end
    if bounced then
        self.bounces = self.bounces - 1
        Assets.playSound("bump", 0.5)
    end

    -- Хвост из звёзд
    self.star_timer = self.star_timer - DTMULT
    if self.star_timer <= 0 then
        self.star_timer = 2
        self.wave:spawnBullet("gerson/star", self.x, self.y)
    end

    if self.x < -100 or self.x > SCREEN_WIDTH + 100 or self.y < -100 or self.y > SCREEN_HEIGHT + 100 then
        self:remove()
        return
    end

    super.update(self)
end

return Shell
