-- Крутящийся двуглавый молот для «фонтана молотов»: летит по дуге с гравитацией
local MiniHammer, super = Class(Bullet)

function MiniHammer:init(x, y, vx, vy, gravity, scale)
    super.init(self, x, y, "bullets/gerson/minihammer")
    self:setScale(scale)
    self.x0, self.y0 = x, y
    self.vx, self.vy, self.gravity = vx, vy, gravity or 0.25
    self.age = 0
    self.initial_rotation = MathUtils.angle(0, 0, vx, vy) + math.pi / 2
    self.spin = MathUtils.random(0.14, 0.21) * (vx < 0 and -1 or 1)
    self.rotation = self.initial_rotation
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 6)
    self.remove_offscreen = false
end

function MiniHammer:update()
    self.age = self.age + DTMULT
    if self.analytic ~= false then -- огромный молот в конце ведёт волна (tween), не формула
        -- Analytic trajectory keeps the arc identical at 30 and 60 Hz.
        self.x = self.x0 + self.vx * self.age
        self.y = self.y0 + self.vy * self.age + 0.5 * self.gravity * self.age ^ 2
        self.rotation = self.initial_rotation + self.spin * self.age
    end
    super.update(self)
    if self.y > SCREEN_HEIGHT + 60 or self.x < -80 then self:remove() end
end

return MiniHammer
