-- Ход 2. Быстрее, больше жёлтых, появляются «поезда» из трёх стрелок.
local Arrows2, super = Class(ShieldWave)

function Arrows2:init()
    super.init(self)
    self.time = 7.5
    self:stream(0, 6.2, {gap = 0.42, yellow = 0.35, trains = 0.12, speed = 5.5})
end

return Arrows2
