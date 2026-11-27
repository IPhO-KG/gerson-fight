-- Ход 9. Панцири и стрелки вперемешку, с середины хода восьмиугольник.
local Shells2, super = Class(ShieldWave)

function Shells2:init()
    super.init(self)
    self.time = 12
    self:stream(0, 3, {gap = 0.5, yellow = 0.3, shells = 0.35, speed = 5.5})
    self:octagonAt(3.3)
    self:stream(3.9, 10.4, {gap = 0.48, yellow = 0.3, trains = 0.15, shells = 0.35, dirs = {0, 1, 2, 3, 4, 5, 6, 7}, speed = 5.5})
end

return Shells2
