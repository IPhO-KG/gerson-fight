-- Зелёная душа: стоит на месте, стрелками поворачиваешь щит на 4 стороны.
-- Снаряды из waves/shield_*.lua проверяют щит через GreenSoul:blocks().
local GreenSoul, super = Class(Soul)

local DIRECTIONS = {
    {key = "up", angle = -math.pi / 2},
    {key = "right", angle = 0},
    {key = "down", angle = math.pi / 2},
    {key = "left", angle = math.pi},
}

function GreenSoul:init(x, y)
    super.init(self, x, y, {0, 1, 0})

    self.allow_focus = false

    self.shield_dir = DIRECTIONS[1].angle
    self.shield_angle = self.shield_dir
    self.shield_key = DIRECTIONS[1].key
    self.shield_radius = 22
    self.shield_flash = 0
end

-- Душа не двигается: стрелки только поворачивают щит
function GreenSoul:doMovement()
    self.moving_x, self.moving_y = 0, 0

    local held_direction
    for _, direction in ipairs(DIRECTIONS) do
        if Input.pressed(direction.key) then
            self.shield_dir = direction.angle
            self.shield_key = direction.key
            return
        end
        if not held_direction and Input.down(direction.key) then
            held_direction = direction
        end
    end

    if held_direction and not Input.down(self.shield_key) then
        self.shield_dir = held_direction.angle
        self.shield_key = held_direction.key
    end
end

-- Совпадает ли щит с направлением, откуда летит снаряд
function GreenSoul:blocks(angle)
    local diff = (angle - self.shield_dir + math.pi) % (math.pi * 2) - math.pi
    return math.abs(diff) < 0.2
end

function GreenSoul:onBlock()
    self.shield_flash = 1
    Assets.stopAndPlaySound("bell_bounce_short", 0.6)
end

function GreenSoul:update()
    -- Плавный поворот щита по кратчайшей дуге
    local diff = (self.shield_dir - self.shield_angle + math.pi) % (math.pi * 2) - math.pi
    self.shield_angle = self.shield_angle + diff * math.min(1, 0.6 * DTMULT)
    self.shield_flash = math.max(0, self.shield_flash - DT * 4)
    super.update(self)
end

function GreenSoul:draw()
    -- Восьмиугольник вокруг души
    local r = self.shield_radius + 2
    local points = {}
    for i = 0, 7 do
        local a = math.pi / 8 + i * math.pi / 4
        table.insert(points, math.cos(a) * r)
        table.insert(points, math.sin(a) * r)
    end
    love.graphics.setLineWidth(1)
    Draw.setColor(0, 0.55, 0, self.alpha)
    love.graphics.polygon("line", points)

    -- Щит
    local a = self.shield_angle
    local cx, cy = math.cos(a) * self.shield_radius, math.sin(a) * self.shield_radius
    local px, py = -math.sin(a) * 13, math.cos(a) * 13
    local f = self.shield_flash
    love.graphics.setLineWidth(3)
    Draw.setColor(0.4 + 0.6 * f, 1, 1, self.alpha)
    love.graphics.line(cx - px, cy - py, cx + px, cy + py)
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)
end

return GreenSoul
