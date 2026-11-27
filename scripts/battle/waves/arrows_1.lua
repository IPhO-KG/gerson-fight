-- Ход 1. Квадратная рамка, стрелки с 4 сторон, иногда жёлтые.
local Arrows1, super = Class(ShieldWave)

function Arrows1:init()
    super.init(self)
    self:openingPattern(1, 0.25, 5)
end

return Arrows1
