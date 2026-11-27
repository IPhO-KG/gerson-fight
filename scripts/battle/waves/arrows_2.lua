-- Ход 2. Быстрее, больше жёлтых, появляются «поезда» из трёх стрелок.
local Arrows2, super = Class(ShieldWave)

function Arrows2:init()
    super.init(self)
    self:openingPattern(0.83, 0.42, 5.5)
end

return Arrows2
