-- Зелёная душа: стоит на месте в рамке, стрелками поворачиваешь топор Сьюзи.
-- Квадратная рамка: 4 направления. Восьмиугольная (setOctagon): 8 направлений,
-- диагональ = две соседние клавиши одновременно. Топор отбивает стрелки и панцири.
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
    self.octagon = false
end

-- Переключить рамку на восьмиугольник (8 направлений) или обратно на квадрат
function GreenSoul:setOctagon(on)
    self.octagon = on
    if not on then
        -- В квадрате диагонали нет: вернуть щит к ближайшей стороне
        self.shield_dir = math.floor(self.shield_dir / (math.pi / 2) + 0.5) * (math.pi / 2)
    end
end

-- Душа не двигается: клавиши направления поворачивают щит
function GreenSoul:doMovement()
    self.moving_x, self.moving_y = 0, 0

    if self.octagon then
        local dx = (Input.down("right") and 1 or 0) - (Input.down("left") and 1 or 0)
        local dy = (Input.down("down") and 1 or 0) - (Input.down("up") and 1 or 0)
        if dx ~= 0 and dy ~= 0 then
            self.shield_dir = math.atan2(dy, dx)
            self.shield_key = nil -- после диагонали следующая клавиша сразу поворачивает щит
            return
        end
    end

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

    if held_direction and (not self.shield_key or not Input.down(self.shield_key)) then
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
-- стороны рамки, лезвие на левом конце, остриём наружу. Координаты лезвия даны
-- для рукояти длиной 2 * 26; в восьмиугольнике рукоять короче, лезвие сдвигается.
local BLADE = {-34, -30, -24, -38, -15, -35, -13, -28, -18, -26, -30, -27}
local BLADE_EDGE = {-34, -30, -24, -38, -15, -35}

local function shifted(points, dx)
    local out = {}
    for i = 1, #points, 2 do
        out[i], out[i + 1] = points[i] + dx, points[i + 1]
    end
    return out
end

function GreenSoul:draw()
    local h = self.box_half
    love.graphics.setLineWidth(1)
    Draw.setColor(0, 0.5, 0, self.alpha)
    if self.octagon then
        -- Восьмиугольник с тем же расстоянием до сторон, что у квадрата
        local r = h / math.cos(math.pi / 8)
        local points = {}
        for i = 0, 7 do
            local a = math.pi / 8 + i * math.pi / 4
            table.insert(points, math.cos(a) * r)
            table.insert(points, math.sin(a) * r)
        end
        love.graphics.polygon("line", points)
    else
        love.graphics.rectangle("line", -h, -h, h * 2, h * 2)
    end

    -- Топор Сьюзи, повёрнутый в сторону щита
    local half = self.octagon and 16 or 26
    local dx = 26 - half
    local f = self.shield_flash
    love.graphics.push()
    love.graphics.rotate(self.shield_angle + math.pi / 2)
    Draw.setColor(0.55 + 0.45 * f, 0.15 + 0.85 * f, 0.45 + 0.55 * f, self.alpha)
    love.graphics.rectangle("fill", -half, -30, half * 2 + 2, 3)
    Draw.setColor(0.35 + 0.65 * f, 0.88 + 0.12 * f, 0.78 + 0.22 * f, self.alpha)
    love.graphics.polygon("fill", shifted(BLADE, dx))
    Draw.setColor(0.85 + 0.15 * f, 1, 0.97, self.alpha)
    love.graphics.setLineWidth(2)
    love.graphics.line(shifted(BLADE_EDGE, dx))
    love.graphics.setLineWidth(1)
    love.graphics.pop()
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)
end

return GreenSoul
