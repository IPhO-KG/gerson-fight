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
    self.contact_time = math.sqrt(2 * (cy - self.apex_y) / FALL_ACCELERATION)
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
        local contact = fall - self.contact_time
        if contact >= 0 then
            if not self.shook then
                self.shook = true
                Game.battle:shakeCamera(0, 4)
            end
            if contact < 0.52 then
                -- The head dips, springs back, then rocks inside the diamond.
                local wobble = math.sin(contact * 30) * math.exp(-contact * 8)
                self.y = self.center_y + 15 + 61 * wobble * (1 - contact / 0.52)
                self.rotation = math.pi + 0.13 * wobble
                self.y = self.y - 15 * math.max(0, 1 - contact / 0.07)
            else
                local drop = contact - 0.52
                self.y = self.center_y + 15 + 115 * drop + 0.5 * FALL_ACCELERATION * drop ^ 2
            end
        end
    end
    super.update(self)
    if self.y > SCREEN_HEIGHT + self.height * 3 then self:remove() end
end

return FinalHammer
