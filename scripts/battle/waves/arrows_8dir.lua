-- Ход 7 (первое видео 100.6-109.2 с). Восьмиугольник. Пары и тройки стрелок сверху/по диагоналям,
-- в конце быстрые снизу и снизу по диагоналям.
-- Время — момент удара о топор от появления рамки (с), затем сторона и время полёта от края экрана.
-- Снято трекером по каждому кадру первого видео (30 кадров/с).
local Arrows8Dir, super = Class(ShieldWave)

function Arrows8Dir:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = 8.6
    self:octagonAt(0)
    self:arrowF(1.18, 5, 1.00) -- UL
    self:arrowF(1.51, 5, 0.97) -- UL
    self:arrowF(1.86, 6, 0.65) -- U
    self:arrowF(2.19, 6, 0.65) -- U
    self:arrowF(2.53, 7, 0.81) -- UR
    self:arrowF(3.04, 7, 0.81) -- UR
    self:arrowF(4.06, 5, 0.70) -- UL
    self:arrowF(4.40, 6, 0.47) -- U
    self:arrowF(4.70, 7, 0.49) -- UR
    self:arrowF(5.06, 6, 0.44) -- U
    self:arrowF(5.20, 6, 0.44) -- U
    self:arrowF(5.33, 6, 0.44) -- U
    self:arrowF(5.39, 5, 0.70) -- UL
    self:arrowF(5.74, 6, 0.41) -- U
    self:arrowF(6.09, 7, 0.49) -- UR
    self:arrowF(7.08, 2, 0.41) -- D
    self:arrowF(7.49, 3, 0.49) -- DL
    self:arrowF(7.88, 2, 0.42) -- D
    self:arrowF(8.15, 1, 0.49) -- DR
end

return Arrows8Dir
