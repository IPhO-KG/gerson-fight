-- Ход 1. Квадратная рамка, стрелки с 4 сторон, иногда жёлтые.
local Arrows1, super = Class(ShieldWave)

function Arrows1:init()
    super.init(self)
    self.time = 7.5
    self:stream(0, 6, {gap = 0.55, yellow = 0.25, speed = 5})
end

return Arrows1
