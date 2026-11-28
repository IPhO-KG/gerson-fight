-- «Звёзды впечатления» Герсона (Deltarune Wiki: «Stars are shown above Gerson's head»).
-- Очки: FIGHT +4, OKHeal +9, отбитый Rude Buster +8, неотбитый +6. От 84 очков следующей
-- идёт финальная атака. Одна звезда на экране = одно очко.
-- Как в оригинале (запись 77539dab, 30.70-31.60 с, 30 кадров/с): звёзды зажигаются по одной
-- каждые 0.075 с по диагонали сверху-слева к поднятой руке, первые 2-3 кадра белые, потом
-- жёлтые; через ~0.27 с каждая с ускорением улетает вверх и уменьшается (~0.2 с).
-- Размер звезды ~7 игровых пикселей.
local GersonStars = {}

local Star, super = Class(Sprite)

function Star:init(x, y, hold)
    super.init(self, "effects/gerson/impress_star", x, y)
    self:setOrigin(0.5, 0.5)
    self:setScale(0.5) -- ребёнок Герсона (масштаб 2): рисуется 1:1 в игровых пикселях
    self.age, self.hold, self.y0 = 0, hold or 0.27, y
end

function Star:update()
    super.update(self)
    self.age = self.age + DT
    if self.age < 0.08 then self:setColor(1, 1, 1) else self:setColor(1, 0.9, 0.2) end
    local t = self.age - self.hold
    if t > 0 then
        -- ~22 игровых пикселя вверх за 0.2 с с ускорением (в координатах Герсона это вдвое меньше)
        self.y = self.y0 - 0.5 * 550 * t * t
        local s = math.max(0, 1 - t / 0.22)
        self:setScale(0.5 * s)
        if s <= 0 then self:remove() end
    end
end

-- Места (в пикселях спрайта от левого верхнего угла рамки Герсона 68x50)
GersonStars.DODGE_SPOTS = {{52, -19}, {62, -10}, {71, -1}, {81, 8}}
GersonStars.HEAD_SPOTS = {{14, -12}, {24, -16}, {34, -14}, {44, -18}, {4, -16}, {54, -14}, {-6, -12}, {64, -18}, {74, -14}}

function GersonStars.add(points, opts)
    opts = opts or {}
    local battle = Game.battle
    local gerson = battle and battle.enemies[1]
    if not gerson then return end
    gerson.stars = (gerson.stars or 0) + points
    local spots = opts.spots or GersonStars.HEAD_SPOTS
    for i = 1, math.min(points, #spots) do
        battle.timer:after((opts.delay or 0) + (i - 1) * (opts.stagger or 0.075), function()
            local spot = spots[i]
            local star = Star(spot[1], spot[2], opts.hold)
            star.layer = 10
            gerson:addChild(star)
        end)
    end
end

function GersonStars.get()
    local gerson = Game.battle and Game.battle.enemies[1]
    return gerson and gerson.stars or 0
end

return GersonStars
