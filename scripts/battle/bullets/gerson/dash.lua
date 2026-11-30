-- The slash and the upside-down landing share a pivot in the source frames.
-- The hit ends at the marked position; only the landing pose fades there.
local Dash, super = Class(Bullet)

function Dash:init(x, y, end_x, end_y, angle, width, travel)
    super.init(self, x, y, "enemies/gerson/slam_1")
    self:setOrigin(0.5, 0.625)
    self:setScale(2)
    self.rotation = angle - math.pi / 2
    self.from_x, self.from_y = x, y
    self.to_x, self.to_y = end_x, end_y
    self.travel = travel or math.max(1 / 30, MathUtils.dist(x, y, end_x, end_y) / 870)
    self.age = 0
    local w = width / self.scale_x
    self.collider = Hitbox(self, (self.width - w) / 2, self.height - 48, w, 48)
    self.remove_offscreen = false
    self.destroy_on_hit = false
end

function Dash:update()
    self.age = self.age + DT
    if not self.landed then
        local p = math.min(1, self.age / self.travel)
        self:setPosition(self.from_x + (self.to_x - self.from_x) * p, self.from_y + (self.to_y - self.from_y) * p)
        if p == 1 then
            self.landed = true
            self:setSprite("enemies/gerson/smash", 1 / 20, false)
        end
    end
    if self.landed then
        local since = self.age - self.travel
        if since >= 0.05 then
            self.collider, self.can_graze = nil, false
            self.alpha = math.max(0, 1 - (since - 0.05) / 0.22)
        end
        if self.alpha == 0 then self:remove() return end
    end
    super.update(self)
end

return Dash
