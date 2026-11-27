-- Ход 3 (первое видео 31.97-39.97 с = второе 182-189 с). Сначала сверху и с боков,
-- в 4.7 с рамка становится восьмиугольником, в конце 3 стрелки по диагонали сверху-слева
-- и одна сверху-справа.
local Arrows3, super = Class(ShieldWave)

function Arrows3:init()
    super.init(self)
    self.lead = -0.45 -- рамка в Kristal появляется на 0.45 с раньше старта волны
    self.time = 8
    local U, L, R, UL, UR = 6, 4, 0, 5, 7
    self:arrowF(1.16, U, 0.65)
    self:arrowF(1.53, R, 0.67)
    self:arrowF(1.80, U, 0.83)
    self:arrowF(2.23, L, 0.67)
    self:arrowF(2.86, U, 0.65)
    self:arrowF(3.23, R, 0.67)
    self:arrowF(3.50, U, 0.63)
    self:arrowF(3.93, L, 0.5)
    self:arrowF(4.53, U, 0.65)
    self:octagonAt(4.7)
    self:arrowF(5.16, U, 0.65)
    self:arrowF(5.53, L, 0.6)
    self:arrowF(6.26, UL, 0.65)
    self:arrowF(6.60, UL, 0.65)
    self:arrowF(6.93, UL, 0.65)
    self:arrowF(7.60, UR, 0.65)
end

return Arrows3
