-- Shared flight for the shells that Susie can block. Distances are measured
-- from the stationary green soul, speeds in game pixels per second.
local ShieldShell, super = Class(Bullet)
local SHIELD_RADIUS, BLOCK_HOLD = 45, 2 / 30

function ShieldShell:init(side, start, speed, sweep)
    super.init(self, 0, 0)
    local soul = Game.battle.soul
    self.cx, self.cy = soul.x, soul.y
    self.target_angle = side
    self.start_dist = math.max(SHIELD_RADIUS, start)
    self.sweep = sweep or 0
    self.speed = speed
    self.contact_in = (self.start_dist - SHIELD_RADIUS) / speed
    self.state = "in"

    self:setSprite("bullets/gerson/shell", 1 / 30, true)
    self:setScale(0.75)
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, self.height / 2 - 2)
    self.is_green = true
    self.can_graze = false
    self.remove_offscreen = false
    self:place(self.start_dist, side + self.sweep)
end

function ShieldShell:place(distance, angle)
    self.dist, self.angle = distance, angle
    self:setPosition(self.cx + math.cos(angle) * distance, self.cy + math.sin(angle) * distance)
end

function ShieldShell:getTimeToHit()
    return self.contact_in or math.huge
end

-- Same-side returns follow a parabola. Turning returns follow a sine arch.
-- Compute the speed at the END of this particular arc, including its angular
-- motion, so a miss can carry that speed straight through the shield.
function ShieldShell:rebound(duration, target, apex, parabola)
    self.state = "arc"
    self.contact_in = duration
    self.arc_span = duration - math.min(BLOCK_HOLD, duration / 2)
    self.arc_from = self.angle
    self.arc_turn = (target - self.angle + math.pi) % (2 * math.pi) - math.pi
    self.target_angle = target
    self.arc_height = apex - SHIELD_RADIUS
    self.parabola = parabola
    local radial = self.arc_height * (parabola and 4 or math.pi)
    local tangent = SHIELD_RADIUS * self.arc_turn
    self.speed = math.sqrt(radial * radial + tangent * tangent) / self.arc_span
end

function ShieldShell:leave(hold, speed)
    self.state = "out"
    self.hold, self.speed = hold, speed
    self.collider = nil
    self.is_green = false
end

function ShieldShell:advanceMiss(soul, dt)
    local destination = self.dist - self.speed * dt
    -- A long frame can cross the whole heart. Check the nearest point of
    -- this straight segment before continuing past it. Kristal applies damage
    -- and invulnerability and consumes the shell through its normal hit path.
    local nearest = MathUtils.clamp(0, destination, self.dist)
    self:place(nearest, self.angle)
    if not soul.transitioning and self:meetsCollider(soul:getCollider()) then
        soul:onCollide(self)
    elseif nearest ~= destination then
        self:place(destination, self.angle)
    end
end

function ShieldShell:update()
    local soul = Game.battle.soul
    if not soul then self:remove() return end
    local dt = DT
    -- Spend only the part of the frame before each contact on the incoming leg.
    while self.contact_in and dt >= self.contact_in do
        dt = dt - self.contact_in
        self.contact_in = nil
        self:place(SHIELD_RADIUS, self.target_angle)
        if soul.blocks and soul:blocks(self.target_angle) then
            soul:onBlock()
            Assets.playSound("bump", 0.6)
            self:onShieldBlock()
            if self:isRemoved() then return end
        else
            self.state = "miss"
            self.remove_offscreen = true
        end
    end

    if self.contact_in then self.contact_in = self.contact_in - dt end
    if self.state == "in" then
        local distance = SHIELD_RADIUS + self.speed * self.contact_in
        local p = (distance - SHIELD_RADIUS) / math.max(1, self.start_dist - SHIELD_RADIUS)
        self:place(distance, self.target_angle + self.sweep * p * p)
    elseif self.state == "arc" then
        local p = math.max(0, 1 - self.contact_in / self.arc_span)
        local height = self.parabola and 4 * p * (1 - p) or math.sin(math.pi * p)
        self:place(SHIELD_RADIUS + self.arc_height * height, self.arc_from + self.arc_turn * p)
    elseif self.state == "miss" then
        self:advanceMiss(soul, dt)
    else
        local travel = math.max(0, dt - self.hold)
        self.hold = math.max(0, self.hold - dt)
        self:place(self.dist + self.speed * travel, self.angle)
        if self.dist > 420 then self:remove() return end
    end
    if not self:isRemoved() then super.update(self) end
end

return ShieldShell
