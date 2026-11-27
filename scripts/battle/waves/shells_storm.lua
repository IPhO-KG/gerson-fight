-- Ход 13. Восьмиугольник, панцири летят со всех сторон, в конце снова стрелки.
local ShellsStorm, super = Class(ShieldWave)

function ShellsStorm:init()
    super.init(self)
    self.time = 13
    self:octagonAt(0)
    self:stream(0, 7.5, {gap = 0.4, shells = 0.7, dirs = {0, 1, 2, 3, 4, 5, 6, 7}})
    self:stream(8, 11.4, {gap = 0.4, yellow = 0.4, trains = 0.2, dirs = {0, 1, 2, 3, 4, 5, 6, 7}, speed = 6})
end

return ShellsStorm
