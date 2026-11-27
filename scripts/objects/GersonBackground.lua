-- Фон боя: библиотека Герсона, как в оригинале. Три высоких окна, книжные полки,
-- шторы и полосы света на полу. Цвет окон меняется от хода к ходу (палитра по видео),
-- во время размена Rude Buster всё темнеет в фиолетовый (setDim).
local GersonBackground, super = Class(BattleBackground)

-- Цвет окон по ходам: {верх окна}, {низ окна}
local PALETTE = {
    {{0.45, 1.00, 0.70}, {0.10, 0.45, 0.30}}, -- 1  зелёный
    {{0.45, 1.00, 0.70}, {0.10, 0.45, 0.30}}, -- 2
    {{0.55, 0.55, 1.00}, {0.15, 0.15, 0.40}}, -- 3  индиго
    {{0.40, 1.00, 1.00}, {0.10, 0.45, 0.55}}, -- 4  бирюзовый
    {{0.35, 0.55, 1.00}, {0.05, 0.10, 0.35}}, -- 5  ночной синий
    {{0.45, 0.45, 1.00}, {0.10, 0.08, 0.35}}, -- 6
    {{1.00, 0.35, 0.55}, {1.00, 0.60, 0.20}}, -- 7  закат
    {{0.85, 0.40, 0.90}, {0.30, 0.08, 0.35}}, -- 8  пурпурный
    {{0.70, 0.35, 0.85}, {0.20, 0.05, 0.30}}, -- 9
    {{1.00, 0.35, 0.85}, {0.35, 0.05, 0.30}}, -- 10 маджента
    {{1.00, 0.35, 0.85}, {0.35, 0.05, 0.30}}, -- 11
    {{0.45, 1.00, 0.70}, {0.10, 0.45, 0.30}}, -- 12 зелёный
    {{0.45, 1.00, 0.70}, {0.10, 0.45, 0.30}}, -- 13
    {{0.45, 1.00, 0.70}, {0.10, 0.45, 0.30}}, -- 14
}

local WINDOWS = {{258, 18, 124, 150}, {196, 38, 52, 120}, {392, 38, 52, 120}} -- x, y, w, h

function GersonBackground:init()
    super.init(self)
    self.top = {0.45, 1, 0.7}
    self.bottom = {0.1, 0.45, 0.3}
    self.dim = 0
    self.dim_target = 0
    self.t = 0
    -- Корешки книг: заранее, чтобы не мерцали
    self.books = {}
    local rng = love.math.newRandomGenerator(4)
    for side = 0, 1 do
        local x0 = side == 0 and 0 or 470
        for shelf = 0, 4 do
            local x = x0
            while x < x0 + 170 do
                local w = rng:random(4, 9)
                table.insert(self.books, {x, 30 + shelf * 44, w, rng:random(26, 38), rng:random() * 0.5 + 0.5})
                x = x + w + 1
            end
        end
    end
end

-- Затемнить фон в фиолетовый (0..1), например на время размена Rude Buster
function GersonBackground:setDim(amount)
    self.dim_target = amount
end

local function lerp(a, b, t) return a + (b - a) * t end

function GersonBackground:update()
    super.update(self)
    self.t = self.t + DT
    local gerson = Game.battle and Game.battle.enemies[1]
    local turn = gerson and gerson.turn or 1
    local palette = PALETTE[MathUtils.clamp(turn, 1, #PALETTE)]
    local k = math.min(1, 2 * DT)
    for i = 1, 3 do
        self.top[i] = lerp(self.top[i], palette[1][i], k)
        self.bottom[i] = lerp(self.bottom[i], palette[2][i], k)
    end
    self.dim = lerp(self.dim, self.dim_target, math.min(1, 6 * DT))
end

function GersonBackground:tint(c, k, a)
    -- Цвет окна, приглушённый в k раз, с фиолетовым затемнением
    local d = self.dim
    return lerp(c[1] * k, 0.25 * k, d), lerp(c[2] * k, 0.05 * k, d), lerp(c[3] * k, 0.35 * k, d), (a or 1) * self.alpha
end

function GersonBackground:draw()
    local top, bottom = self.top, self.bottom

    -- Стена и пол
    Draw.setColor(0.02, 0.025, 0.035, self.alpha)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    Draw.setColor(self:tint(bottom, 0.25))
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, 190)

    -- Окна: вертикальный градиент полосами, переплёты
    for _, w in ipairs(WINDOWS) do
        local x, y, ww, hh = w[1], w[2], w[3], w[4]
        local steps = 12
        for s = 0, steps - 1 do
            local p = s / (steps - 1)
            local c = {lerp(top[1], bottom[1], p), lerp(top[2], bottom[2], p), lerp(top[3], bottom[3], p)}
            Draw.setColor(self:tint(c, 0.55))
            love.graphics.rectangle("fill", x, y + hh * s / steps, ww, hh / steps + 1)
        end
        Draw.setColor(self:tint(bottom, 0.15))
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", x, y, ww, hh)
        for i = 1, 2 do love.graphics.line(x + ww * i / 3, y, x + ww * i / 3, y + hh) end
        for i = 1, 3 do love.graphics.line(x, y + hh * i / 4, x + ww, y + hh * i / 4) end
        love.graphics.setLineWidth(1)
    end

    -- Книжные полки по бокам
    for _, b in ipairs(self.books) do
        Draw.setColor(self:tint(top, 0.12 * b[5]))
        love.graphics.rectangle("fill", b[1], b[2] + 40 - b[4], b[3], b[4])
    end
    Draw.setColor(self:tint(bottom, 0.12))
    for shelf = 0, 5 do
        love.graphics.rectangle("fill", 0, 70 + shelf * 44 - 44, 172, 4)
        love.graphics.rectangle("fill", 468, 70 + shelf * 44 - 44, 172, 4)
    end

    -- Шторы со складками
    for side = -1, 1, 2 do
        local cx = side < 0 and 182 or 458
        for f = 0, 3 do
            local fx = cx + side * f * 7
            Draw.setColor(self:tint(bottom, 0.2 + 0.08 * (f % 2)))
            love.graphics.polygon("fill", fx - 8, 0, fx + 8, 0, fx + 4 + side * 6, 190, fx - 4 + side * 6, 190)
        end
    end

    -- Балюстрада под окнами
    Draw.setColor(self:tint(bottom, 0.3))
    love.graphics.rectangle("fill", 0, 186, SCREEN_WIDTH, 6)

    -- Полосы света на полу от окон
    for _, w in ipairs(WINDOWS) do
        local x, ww = w[1], w[3]
        Draw.setColor(self:tint(top, 0.35, 0.18))
        love.graphics.polygon("fill", x, 192, x + ww, 192, x + ww + 60, SCREEN_HEIGHT, x - 60, SCREEN_HEIGHT)
    end

    Draw.setColor(1, 1, 1, 1)
end

return GersonBackground
