-- Ход 2 (первое видео 17.77-25.27 с = второе 165-172 с). Средние стрелки (~0.65 с полёта)
-- со всех 4 сторон через 0.33-0.5 с, две медленные (слева и справа, ~1.55 с) и одна быстрая.
local Arrows2, super = Class(ShieldWave)

function Arrows2:init()
    super.init(self)
    self.lead = -0.45 -- рамка в Kristal появляется на 0.45 с раньше старта волны
    self.time = 7.5
    local U, L, D, R = 6, 4, 2, 0
    self:arrowF(1.20, R, 0.63)
    self:arrowF(1.53, U, 0.63)
    self:arrowF(1.90, D, 0.65)
    self:arrowF(2.30, R, 0.67)
    self:arrowF(2.63, D, 0.65)
    self:arrowF(3.00, U, 0.65)
    self:arrowF(3.40, L, 1.57)
    self:arrowF(3.93, R, 0.65)
    self:arrowF(4.43, U, 0.67)
    self:arrowF(4.80, D, 0.65)
    self:arrowF(5.16, L, 0.60)
    self:arrowF(5.53, D, 0.65)
    self:arrowF(5.90, U, 0.65)
    self:arrowF(6.67, L, 0.5)
    self:arrowF(7.07, R, 1.53)
end

return Arrows2
