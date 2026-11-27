-- Ход 3 (первое видео 31.93-40.0 с). С 4.73 с рамка восьмиугольная (исчезают углы внутреннего квадрата),
-- в конце медленная стрелка и тройка быстрых по диагонали сверху-слева, одна сверху-справа.
-- Время — момент удара о топор от появления рамки (с), затем сторона и время полёта от края экрана.
-- Снято трекером по каждому кадру первого видео (30 кадров/с).
local Arrows3, super = Class(ShieldWave)

function Arrows3:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = 8.0
    self:octagonAt(4.73)
    self:arrowF(1.18, 6, 0.64) -- U
    self:arrowF(1.56, 0, 0.66) -- R
    self:arrowF(1.83, 6, 0.65) -- U
    self:arrowF(2.25, 4, 0.68) -- L
    self:arrowF(2.90, 6, 0.65) -- U
    self:arrowF(3.26, 0, 0.66) -- R
    self:arrowF(3.55, 6, 0.65) -- U
    self:arrowF(3.96, 4, 0.45) -- L
    self:arrowF(4.54, 6, 0.55) -- U
    self:arrowF(5.00, 0, 0.55) -- R
    self:arrowF(5.20, 6, 0.65) -- U
    self:arrowF(5.59, 4, 0.65) -- L
    self:arrowF(6.30, 5, 2.32) -- UL
    self:arrowF(6.64, 5, 0.61) -- UL
    self:arrowF(6.81, 5, 0.60) -- UL
    self:arrowF(6.98, 5, 0.60) -- UL
    self:arrowF(7.65, 7, 0.55) -- UR
end

return Arrows3
