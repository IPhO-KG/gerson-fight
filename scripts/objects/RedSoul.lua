local RedSoul, super = Class(Soul)

function RedSoul:init(x, y, color)
    super.init(self, x, y, color)
    -- DEVICE_KNIGHT's normal heart travels 4 pixels per axis per 30 Hz tick.
    -- Kristal also halves this speed while X or Shift is held.
    self.speed = 4
    self.allow_focus = not Input.down("cancel")
    self:setExactPosition(x, y)
end

function RedSoul:setExactPosition(x, y)
    self.partial_x, self.partial_y = 0, 0
    self:setPosition(x, y)
end

function RedSoul:doMovement()
    -- A cancel held through the previous dialogue must be released before focus.
    if not Input.down("cancel") then self.allow_focus = true end
    super.doMovement(self)
end

function RedSoul:move(x, y, speed)
    local arena = Game.battle.arena
    local dx, dy = x * (speed or 1), y * (speed or 1)
    local tx, ty = self.x + dx, self.y + dy
    if self.noclip or NOCLIP then
        self:setExactPosition(tx, ty)
        return dx ~= 0 or dy ~= 0, false
    end

    -- Gerson's red arenas are rectangles, including the rotating diamond.
    -- Clip the destination in arena space so motion parallel to a wall survives.
    local shape = arena and arena.shape
    if not shape or #shape ~= 4 or shape[1][2] ~= shape[2][2] or shape[2][1] ~= shape[3][1]
        or shape[3][2] ~= shape[4][2] or shape[4][1] ~= shape[1][1] or #Game.stage:getObjects(Solid) > 0 then
        super.setExactPosition(self, self.x, self.y)
        local moved, hit = super.move(self, x, y, speed)
        self:setExactPosition(self:getExactPosition())
        return moved, hit
    end

    local transform = arena:getTransform()
    local ax, ay = transform:inverseTransformPoint(tx, ty)
    local radius = self.collider.radius + 0.05
    local rx = math.min(radius / math.abs(arena.scale_x), arena.width / 2)
    local ry = math.min(radius / math.abs(arena.scale_y), arena.height / 2)
    local bx = MathUtils.clamp(ax, rx, arena.width - rx)
    local by = MathUtils.clamp(ay, ry, arena.height - ry)
    tx, ty = transform:transformPoint(bx, by)
    local moved = math.abs(tx - self.x) + math.abs(ty - self.y) > 0.0001
    self:setExactPosition(tx, ty)
    return moved, bx ~= ax or by ~= ay
end

return RedSoul
