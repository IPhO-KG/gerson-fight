-- Ход 7. Восьмиугольник, плотный поток стрелок с 8 сторон и «поезда».
local Arrows8dir, super = Class(ShieldWave)

function Arrows8dir:init()
    super.init(self)
    self.time = 8.5
    self:octagonAt(0)
    self:stream(0, 7, {gap = 0.42, yellow = 0.35, trains = 0.15, dirs = {0, 1, 2, 3, 4, 5, 6, 7}, speed = 5.5})
end

return Arrows8dir
