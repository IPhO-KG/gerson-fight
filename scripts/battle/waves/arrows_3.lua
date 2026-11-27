-- Ход 3. Сначала квадрат, потом рамка становится восьмиугольником и стрелки летят и по диагоналям.
local Arrows3, super = Class(ShieldWave)

function Arrows3:init()
    super.init(self)
    self.time = 8
    self:stream(0, 3, {gap = 0.45, yellow = 0.3, speed = 5.5})
    self:octagonAt(3.4)
    self:stream(4, 6.6, {gap = 0.55, yellow = 0.25, dirs = {0, 1, 2, 3, 4, 5, 6, 7}, speed = 5})
end

return Arrows3
