-- Огромный молот в конце «фонтана молотов»: медленно проходит через арену
local BigHammer, super = Class(Bullet)

function BigHammer:init(x, y, tx, ty, time)
    super.init(self, x, y, "bullets/gerson/minihammer")
    self:setScale(6)
    self.x0, self.y0, self.tx, self.ty, self.time, self.t = x, y, tx, ty, time, 0
    self.rotation = MathUtils.angle(x, y, tx, ty) - math.pi / 2
    -- The collision stays inside the visible hammer head as it tilts.
    self.collider = CircleCollider(self, self.width / 2, self.height / 2 - 3, 6)
    self.remove_offscreen = false
    self.destroy_on_hit = false
end

function BigHammer:update()
    self.t = self.t + DT
    local p = self.t / self.time
    self.x = self.x0 + (self.tx - self.x0) * p
    self.y = self.y0 + (self.ty - self.y0) * p
    if p >= 1 then self:remove() return end
    super.update(self)
end

return BigHammer
