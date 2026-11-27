-- Ход 1 (первое видео 5.83-13.50 с = второе видео 146-154 с, совпадают до кадра).
-- Время = момент удара о топор от появления рамки; третье число = время полёта от края экрана.
-- Сначала 5 медленных стрелок (скорость 3.56 px видео/кадр), потом «шквал»: быстрые стрелки
-- (0.5 с) справа и слева через каждые 0.30 с, в конце три подряд сверху через 0.13 с.
local Arrows1, super = Class(ShieldWave)

function Arrows1:init()
    super.init(self)
    self.lead = -0.45 -- рамка в Kristal появляется на 0.45 с раньше старта волны
    self.time = 7.7
    local U, L, D, R = 6, 4, 2, 0
    self:arrowF(1.84, U, 1.37)
    self:arrowF(2.40, U, 1.37)
    self:arrowF(3.00, U, 1.43)
    self:arrowF(3.57, L, 2.00)
    self:arrowF(4.57, D, 1.40)
    self:arrowF(5.14, R, 0.5)
    self:arrowF(5.44, R, 0.5)
    self:arrowF(5.74, L, 0.5)
    self:arrowF(6.04, L, 0.5)
    self:arrowF(6.34, R, 0.5)
    self:arrowF(6.64, L, 0.5)
    self:arrowF(6.94, U, 0.5)
    self:arrowF(7.07, U, 0.5)
    self:arrowF(7.20, U, 0.5)
end

return Arrows1
