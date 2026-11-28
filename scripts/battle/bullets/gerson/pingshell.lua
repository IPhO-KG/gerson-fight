local PingShell, super = Class(Bullet)
local TRAIL_SPACING = 46

function PingShell:init(x, y)
    super.init(self, x, y)
    self:setSprite("bullets/gerson/shell", 1 / 40, true)
    self:setScale(1)
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 13)
    self.remove_offscreen = false
    self.destroy_on_hit = false
    self.until_star = TRAIL_SPACING
end

-- Carry unused frame time through both wall contacts and hammer strikes.
function PingShell:launch(points, speed, on_arrive)
    self.path, self.segment = points, 1
    self.flight_speed, self.on_arrive = speed, on_arrive
end

function PingShell:update()
    local remaining = DT
    while self.path and remaining > 0 do
        local dest = self.path[self.segment]
        local dx, dy = dest[1] - self.x, dest[2] - self.y
        local length = math.sqrt(dx * dx + dy * dy)
        local travel = math.min(self.flight_speed * remaining, length)
        if length > 0 then
            local ux, uy = dx / length, dy / length
            while self.until_star <= travel do
                self.wave:spawnBullet("gerson/star", self.x + ux * self.until_star, self.y + uy * self.until_star, nil, nil, 0.65)
                self.until_star = self.until_star + TRAIL_SPACING
            end
            self.until_star = self.until_star - travel
            self:setPosition(self.x + ux * travel, self.y + uy * travel)
        end
        if travel < length then break end
        remaining = remaining - travel / self.flight_speed
        self:setPosition(dest[1], dest[2])
        self.segment = self.segment + 1
        if self.segment > #self.path then
            local arrived = self.on_arrive
            self.path, self.on_arrive = nil, nil
            if arrived then arrived() end
        end
    end
    super.update(self)
end

return PingShell
