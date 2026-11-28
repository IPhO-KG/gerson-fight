-- Зелёная душа: стоит на месте в рамке, стрелками поворачиваешь топор Сьюзи.
-- Квадратная рамка: 4 направления. Восьмиугольная (setOctagon): 8 направлений,
-- диагональ = две соседние клавиши одновременно. Топор отбивает стрелки и панцири.
-- Снаряды из waves/shield_*.lua проверяют щит через GreenSoul:blocks().
local GreenSoul, super = Class(Soul)
local SHIELD_TURN_TIME = 0.10

local DIRECTIONS = {
    {key = "up", angle = -math.pi / 2},
    {key = "right", angle = 0},
    {key = "down", angle = math.pi / 2},
    {key = "left", angle = math.pi},
}

function GreenSoul:init(x, y)
    super.init(self, x, y, {0.31, 0.67, 0.21}) -- цвет сердца как в оригинале

    self.allow_focus = false

    self.shield_dir = DIRECTIONS[1].angle
    self.shield_angle = self.shield_dir
    self.visual_dir = self.shield_dir
    self.turn_elapsed = SHIELD_TURN_TIME
    self.shield_key = DIRECTIONS[1].key
    self.box_half = 29      -- половина стороны рамки (в оригинале 58 пикселей)
    self.shield_radius = 32 -- рукоять топора лежит вплотную над рамкой
    self.shield_flash = 0
    self.octagon = false
    self.dormant = false -- красное сердце без рамки и топора (до зелёной волны в начале боя)
end

function GreenSoul:setDormant(on)
    self.dormant = on
    if on then self:setColor(1, 0, 0) else self:setColor(0.31, 0.67, 0.21) end
end

-- Проходит зелёная волна: сердце зеленеет, появляются рамка и топор
function GreenSoul:awaken()
    if not self.dormant then return end
    self:setDormant(false)
    self.shield_flash = 1
    Assets.playSound("bell", 0.6)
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
    if self.dormant then self.moving_x, self.moving_y = 0, 0 return end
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
    if self.dormant then return false end
    local diff = (angle - self.shield_dir + math.pi) % (math.pi * 2) - math.pi
    return math.abs(diff) < 0.2
end

function GreenSoul:onBlock()
    self.shield_flash = 1
    -- За каждый отбитый снаряд +1% TP
    Game:giveTension(1)
    Assets.stopAndPlaySound("bell_bounce_short", 0.6)
    -- В оригинале (7.6-7.8 с) при отбитии от лезвия вверх-в-сторону разлетаются
    -- 3 маленькие искры: жёлтая крестом и две серые точки.
    self.sparks = self.sparks or {}
    local side = 2 * self.box_half
    for i = 1, 3 do
        table.insert(self.sparks, {
            x = -side / 2 + 8 + (i - 1) * 6, y = -self.box_half - 6,
            vx = -0.6 + (i - 1) * 0.5 + MathUtils.random(-0.2, 0.2),
            vy = -1.2 - MathUtils.random(0, 0.6),
            life = 0.4, yellow = (i == 1), angle = self.shield_dir,
        })
    end
end

function GreenSoul:update()
    super.update(self)
    if self.visual_dir ~= self.shield_dir then
        self.visual_dir = self.shield_dir
        self.turn_from = self.shield_angle
        self.turn_delta = (self.shield_dir - self.shield_angle + math.pi) % (math.pi * 2) - math.pi
        self.turn_elapsed = 0
    end
    if self.turn_elapsed < SHIELD_TURN_TIME then
        self.turn_elapsed = math.min(SHIELD_TURN_TIME, self.turn_elapsed + DT)
        local progress = self.turn_elapsed / SHIELD_TURN_TIME
        self.shield_angle = self.turn_from + self.turn_delta * (1 - (1 - progress) ^ 2)
    end
    self.shield_flash = math.max(0, self.shield_flash - DT * 4)
    if self.sparks then
        for i = #self.sparks, 1, -1 do
            local p = self.sparks[i]
            p.x, p.y = p.x + p.vx * DTMULT, p.y + p.vy * DTMULT
            p.life = p.life - DT
            if p.life <= 0 then table.remove(self.sparks, i) end
        end
    end
end

-- Топор снят по пикселям оригинала, в локальных координатах «щит смотрит вверх».
-- Рукоять (3 пикселя) лежит вплотную над верхней стороной рамки, лезвие свисает
-- от её левого конца вниз и влево, на 4 пикселя за край рамки.
-- Строки лезвия: {y, x_от, x_до} относительно левого края рамки (x = 0) и её верха (y = 0).
local BLADE_ROWS = {
    {0, 3, 15}, {1, 3, 15}, {2, 2, 16}, {3, 2, 16}, {4, 1, 18},
    {5, 0, 18}, {6, 0, 16}, {7, -4, 14}, {8, -4, 11}, {9, 1, 7},
}

function GreenSoul:draw()
    if self.dormant then return super.draw(self) end
    local h = self.box_half
    love.graphics.setLineWidth(1)
    Draw.setColor(0.18, 0.42, 0.16, self.alpha)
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

    -- Топор Сьюзи, повёрнутый в сторону щита. В восьмиугольнике сторона короче.
    local side = self.octagon and (2 * h * math.tan(math.pi / 8)) or (2 * h)
    local left = -side / 2
    local f = self.shield_flash
    love.graphics.push()
    love.graphics.rotate(self.shield_angle + math.pi / 2)
    Draw.setColor(0.45 + 0.55 * f, 0.11 + 0.89 * f, 0.34 + 0.66 * f, self.alpha)
    love.graphics.rectangle("fill", left + 3, -h - 3, side - 2, 3)
    Draw.setColor(0.47 + 0.53 * f, 0.88 + 0.12 * f, 0.76 + 0.24 * f, self.alpha)
    for _, row in ipairs(BLADE_ROWS) do
        love.graphics.rectangle("fill", left + row[2], -h + row[1], row[3] - row[2] + 1, 1)
    end
    love.graphics.pop()

    for _, p in ipairs(self.sparks or {}) do
        love.graphics.push()
        love.graphics.rotate(p.angle + math.pi / 2)
        local a = self.alpha * math.min(1, p.life / 0.2)
        if p.yellow then
            Draw.setColor(1, 0.9, 0.2, a)
            love.graphics.rectangle("fill", p.x - 1, p.y - 3, 2, 6)
            love.graphics.rectangle("fill", p.x - 3, p.y - 1, 6, 2)
        else
            Draw.setColor(0.75, 0.75, 0.75, a)
            love.graphics.rectangle("fill", p.x - 1, p.y - 1, 2, 2)
        end
        love.graphics.pop()
    end
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)
end

return GreenSoul
