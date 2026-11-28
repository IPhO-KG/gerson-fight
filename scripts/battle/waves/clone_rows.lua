-- Атака 13 (Deltarune Wiki). Скопировано покадрово с записи 1080p (332.93-346.17 с) по
-- «кимографу»: яркость внутри полосы по каждому столбцу в каждом кадре.
-- Рамка — плоская полоса (внутри x 108-537, y 205-275). Каждое предупреждение — серая полоса
-- на всю высоту, за 4 кадра разгорается до белого (время в таблице = белая вспышка), держится
-- 2 кадра и гаснет; через ~0.37 с после вспышки сверху падают клоны и бьют этот участок.
-- Сначала развёртка слева направо (шаг 0.167 с), потом справа налево (шаг 0.267 с),
-- потом группы по 2-3 полосы с просветами.
local CloneRows, super = Class(Wave)

local LEAD = -0.47      -- сдвиг старта волны Kristal относительно появления рамки
local DIVE = 0.37       -- от белой вспышки до удара клона
local RAMP = 4 / 30     -- разгорание серой полосы до белой

-- {время белой вспышки, x0, x1} в пикселях игры (как на записи)
local BANDS = {
    -- развёртка 1, слева направо
    {1.833, 108, 180}, {2.000, 122, 194}, {2.167, 172, 244}, {2.333, 222, 294},
    {2.500, 272, 344}, {2.667, 306, 378}, {2.833, 356, 428}, {3.000, 406, 478},
    -- развёртка 2, справа налево
    {4.333, 465, 537}, {4.600, 456, 528}, {4.867, 406, 478}, {5.133, 356, 428},
    {5.400, 306, 378}, {5.667, 272, 344}, {5.933, 222, 294}, {6.200, 172, 244},
    -- группы с просветами
    {7.400, 110, 194}, {7.467, 272, 378}, {7.533, 456, 535},
    {8.033, 110, 294}, {8.100, 356, 478},
    {9.133, 110, 343}, {9.333, 426, 535},
    {10.500, 110, 174}, {10.600, 272, 527},
    {11.567, 172, 294}, {11.633, 356, 478},
    {12.067, 110, 194}, {12.133, 272, 378}, {12.200, 456, 535},
}

local Band, band_super = Class(Object)

function Band:init(x0, x1, y0, y1)
    band_super.init(self, x0, y0)
    self.w, self.h = x1 - x0, y1 - y0
    self.t = 0
end

function Band:update()
    self.t = self.t + DT
    if self.t > RAMP + 2 / 30 + 0.13 then self:remove() end
    band_super.update(self)
end

function Band:draw()
    local t = self.t
    local l
    if t < RAMP then l = 0.2 + 0.8 * t / RAMP
    elseif t < RAMP + 2 / 30 then l = 1
    else l = math.max(0, 1 - (t - RAMP - 2 / 30) / 0.13) * 0.55 end
    Draw.setColor(l, l, l, 1)
    love.graphics.rectangle("fill", 0, 0, self.w, self.h)
    Draw.setColor(1, 1, 1, 1)
    band_super.draw(self)
end

function CloneRows:init()
    super.init(self)
    self.time = 13.2 + LEAD + 0.3
    self:setArenaSize(441, 66)
    self:setArenaPosition(323, 240)
end

function CloneRows:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1
    local function T(t) return math.max(0, (t + LEAD) / diff) end
    self.timer:after(T(1.2), function() GersonFX.hideGerson(self, gerson) end)

    local arena = Game.battle.arena
    for _, b in ipairs(BANDS) do
        local white, x0, x1 = b[1], b[2], b[3]
        -- полоса-предупреждение
        self.timer:after(T(white - RAMP), function()
            self:spawnObjectTo(Game.battle.mask, Band(x0, x1, arena:getTop(), arena:getBottom()))
        end)
        -- клоны: по одному на каждые ~50 пикселей полосы. Как в оригинале (1.4-2.2 с):
        -- за ~0.45 с до вспышки висят над рамкой (ноги на y ~155), вспыхивают белым вместе
        -- с полосой и ныряют вниз с лиловым полумесяцем, удар через DIVE после вспышки.
        local count = math.max(1, math.floor((x1 - x0) / 50 + 0.5))
        local slice = (x1 - x0) / count
        local hover_y = 155 -- ноги висящих клонов (запись 1.6 с: клоны y 0-130)
        for i = 1, count do
            local cx = x0 + slice * (i - 0.5)
            local d = GersonFX.Double("bullets/gerson/clone_fall", cx, hover_y, 1 / 15)
            d.alpha = 0
            self.timer:after(T(white - 0.45), function()
                self:spawnObject(d)
                self.timer:tween(0.1, d, {alpha = 1})
            end)
            self.timer:after(T(white - 0.07), function() d:setWhite(true) end)
            local fall = (arena:getBottom() - hover_y) / (24 * 30)
            self.timer:after(math.max(0, T(white + DIVE) - fall), function()
                d:remove()
                local bottom = arena:getBottom()
                self:spawnBullet("gerson/clone", cx, bottom + 4, hover_y, slice / 2)
                if i == 1 then
                    local cres = Sprite("bullets/gerson/crescent", (x0 + x1) / 2, (hover_y + bottom) / 2)
                    cres:setOrigin(0.5, 0.5)
                    cres:setScale(2, 2.4)
                    cres:setColor(0.8, 0.7, 0.9)
                    cres.layer = BATTLE_LAYERS["above_bullets"]
                    self:spawnObject(cres)
                    cres:fadeOutAndRemove(0.3)
                end
            end)
        end
    end
end

function CloneRows:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return CloneRows
