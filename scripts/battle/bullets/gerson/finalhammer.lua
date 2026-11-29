local FinalHammer, super = Class(Bullet)
local RISE = 0.86
local HANG = 0.35
local FALL_ACCELERATION = 1850

function FinalHammer:init(x, y, cx, cy)
    super.init(self, x, y, "bullets/gerson/minihammer")
    self:setScale(6)
    self.start_x, self.start_y = x, y
    self.center_x, self.center_y = cx, cy
    self.apex_y = math.min(y - 55, cy - 214)
    self.age = 0
    self.rotation = -math.pi
    self.remove_offscreen = false
    self.destroy_on_hit = false
    self.collider = ColliderGroup(self, {
        CircleCollider(self, 4, 5, 3.8),
        CircleCollider(self, 13, 10, 4.3),
        LineCollider(self, 5, 20, 10, 8),
    })
end

function FinalHammer:update()
    self.age = self.age + DT
    if self.age < RISE then
        local remaining = 1 - self.age / RISE
        self.x = self.center_x + (self.start_x - self.center_x) * remaining ^ 1.3
        self.y = self.apex_y + (self.start_y - self.apex_y) * remaining ^ 2
        self.rotation = math.pi - 2 * math.pi * remaining ^ 2
    else
        -- The head settles downward above the diamond before the vertical drop.
        local fall = math.max(0, self.age - RISE - HANG)
        self.x = self.center_x
        self.y = self.apex_y + 0.5 * FALL_ACCELERATION * fall ^ 2
        self.rotation = math.pi
        if not self.shook and self.y >= self.center_y then
            self.shook = true
            Game.battle:shakeCamera(0, 4)
        end
    end
    super.update(self)
    if self.y > SCREEN_HEIGHT + self.height * 3 then self:remove() end
end

return FinalHammer
