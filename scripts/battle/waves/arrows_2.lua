-- Ход 2 (первое видео 17.73-25.4 с). Средние стрелки ~0.65 с со всех сторон, две медленные (~1.5 с).
-- Время — момент удара о топор от появления рамки (с), затем сторона и время полёта от края экрана.
-- Снято трекером по каждому кадру первого видео (30 кадров/с).
local Arrows2, super = Class(ShieldWave)

function Arrows2:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = 7.5
    self:arrowF(1.22, 0, 0.62) -- R
    self:arrowF(1.55, 6, 0.63) -- U
    self:arrowF(1.92, 2, 0.65) -- D
    self:arrowF(2.33, 0, 0.66) -- R
    self:arrowF(2.67, 2, 0.65) -- D
    self:arrowF(3.02, 6, 0.63) -- U
    self:arrowF(3.40, 4, 1.53) -- L
    self:arrowF(3.98, 0, 0.53) -- R
    self:arrowF(4.45, 6, 0.65) -- U
    self:arrowF(4.83, 2, 0.67) -- D
    self:arrowF(5.29, 4, 0.75) -- L
    self:arrowF(5.51, 2, 0.60) -- D
    self:arrowF(5.89, 6, 0.65) -- U
    self:arrowF(6.31, 4, 0.66) -- L
    self:arrowF(6.70, 4, 0.51) -- L
    self:arrowF(7.05, 0, 1.51) -- R
end

return Arrows2
