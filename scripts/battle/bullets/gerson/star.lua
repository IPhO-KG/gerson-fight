-- Звезда. Без скорости: висит в хвосте панциря и гаснет.
-- Со скоростью: летит фонтаном и падает под гравитацией (финал пинг-понга).
-- Погасающая звезда не ранит.
local Star, super = Class(Bullet)

function Star:init(x, y, vx, vy, life)
    super.init(self, x + MathUtils.random(-5, 5), y + MathUtils.random(-5, 5),
        vx and "bullets/gerson/star_small" or "bullets/gerson/star")
    self:setScale(vx and MathUtils.random(0.82, 1.20) or 2)
    self.life = life or 1.2
    self.rotation = MathUtils.random(0, math.pi * 2)
    self.spin = MathUtils.random(-0.15, 0.15)
    if vx or vy then
        self.physics.speed_x = vx or 0
        self.physics.speed_y = vy or 0
        self.physics.gravity = 0.3
        self.physics.gravity_direction = math.pi / 2
    end
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 5)
    self.remove_offscreen = false
end

function Star:isActive() return self.life > 0.3 end
function Star:canGraze() return self:isActive() and super.canGraze(self) end
function Star:onCollide(soul) if self:isActive() then super.onCollide(self, soul) end end

function Star:update()
    self.life = self.life - DT
    self.rotation = self.rotation + self.spin * DTMULT
    if self.life <= 0.3 then self.alpha = math.max(0, self.life / 0.3) end
    if self.life <= 0 or self.y > SCREEN_HEIGHT + 30 then self:remove() return end
    super.update(self)
end

return Star
