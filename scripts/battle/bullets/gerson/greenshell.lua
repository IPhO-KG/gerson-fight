-- A green shell returns on the same side. Legacy swept shells leave the
-- screen after their first block instead of coming back to the shield.
local GreenShell, super = Class(ShieldShell)

function GreenShell:init(side, speed, sweep, bounce)
    local start = 240
    local entry_speed = (speed or 3) * 30
    if bounce then
        start = bounce.start
        entry_speed = bounce.entry_speed or (start - 45) / bounce.flight
    end
    super.init(self, side, start, entry_speed, sweep)
    self.bounce = bounce
end

function GreenShell:onShieldBlock()
    if self.state == "arc" then
        self:remove()
        return
    end
    self:setSprite("bullets/gerson/shell_yellow", 1 / 30, true)
    if self.bounce then
        self:rebound(self.bounce.back, self.angle, self.bounce.apex, true)
    else
        self:leave(5 / 30, self.speed * 1.1)
    end
end

return GreenShell
