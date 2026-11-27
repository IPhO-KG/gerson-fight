-- Зелёная душа: стоит на месте в квадратной рамке, стрелками поворачиваешь
-- топор Сьюзи на 4 стороны. Топор лежит вдоль стороны рамки и отбивает стрелки.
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
    self.box_half = 26      -- половина стороны квадратной рамки
    self.shield_radius = 30 -- на этом расстоянии от души лежит топор
    self.shield_flash = 0
end

-- Душа не двигается: клавиши направления поворачивают щит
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
    super.update(self)
    -- Плавный поворот щита по кратчайшей дуге
    local diff = (self.shield_dir - self.shield_angle + math.pi) % (math.pi * 2) - math.pi
    self.shield_angle = self.shield_angle + diff * (1 - 0.4 ^ DTMULT)
    self.shield_flash = math.max(0, self.shield_flash - DT * 4)
end

-- Топор в локальных координатах «щит смотрит вверх»: рукоять вдоль верхней
-- стороны рамки, лезвие на левом конце, остриём наружу
local HANDLE = {-26, -30, 54, 3}
local BLADE = {-34, -30, -24, -38, -15, -35, -13, -28, -18, -26, -30, -27}
local BLADE_EDGE = {-34, -30, -24, -38, -15, -35}

function GreenSoul:draw()
    -- Квадратная рамка вокруг души
    local h = self.box_half
    love.graphics.setLineWidth(1)
    Draw.setColor(0, 0.5, 0, self.alpha)
    love.graphics.rectangle("line", -h, -h, h * 2, h * 2)

    -- Топор Сьюзи, повёрнутый в сторону щита
    local f = self.shield_flash
    love.graphics.push()
    love.graphics.rotate(self.shield_angle + math.pi / 2)
    Draw.setColor(0.55 + 0.45 * f, 0.15 + 0.85 * f, 0.45 + 0.55 * f, self.alpha)
    love.graphics.rectangle("fill", HANDLE[1], HANDLE[2], HANDLE[3], HANDLE[4])
    Draw.setColor(0.35 + 0.65 * f, 0.88 + 0.12 * f, 0.78 + 0.22 * f, self.alpha)
    love.graphics.polygon("fill", BLADE)
    Draw.setColor(0.85 + 0.15 * f, 1, 0.97, self.alpha)
    love.graphics.setLineWidth(2)
    love.graphics.line(BLADE_EDGE)
    love.graphics.setLineWidth(1)
    love.graphics.pop()
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)
end

return GreenSoul
