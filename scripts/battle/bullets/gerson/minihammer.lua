-- Крутящийся двуглавый молот для «фонтана молотов»: летит по дуге с гравитацией
local MiniHammer, super = Class(Bullet)

function MiniHammer:init(x, y, vx, vy, gravity)
    super.init(self, x, y, "bullets/gerson/minihammer")
    self:setScale(2)
    self.physics.speed_x = vx
    self.physics.speed_y = vy
    self.physics.gravity = gravity or 0.25
    self.physics.gravity_direction = math.pi / 2
    self.spin = MathUtils.random(0.2, 0.4) * (vx < 0 and -1 or 1)
    self.collider = CircleCollider(self, self.width / 2, self.height / 2 - 3, 6)
    self.remove_offscreen = false
end

function MiniHammer:update()
    self.rotation = self.rotation + self.spin * DTMULT
    super.update(self)
    if self.y > SCREEN_HEIGHT + 60 or self.x < -80 then self:remove() end
end

return MiniHammer
