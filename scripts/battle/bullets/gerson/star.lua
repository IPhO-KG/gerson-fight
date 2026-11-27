-- Звезда из хвоста панциря: висит секунду, потом гаснет (погасшая не ранит)
local Star, super = Class(Bullet)

function Star:init(x, y)
    super.init(self, x + MathUtils.random(-6, 6), y + MathUtils.random(-6, 6),
        TableUtils.pick({"bullets/gerson/star", "bullets/gerson/star_small"}))
    self:setScale(1)
    self.life = 1.1
    self.rotation = MathUtils.random(0, math.pi * 2)
    self.spin = MathUtils.random(-0.15, 0.15)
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
    if self.life <= 0 then self:remove() return end
    super.update(self)
end

return Star
