-- Ход 8. Квадрат. «Поезда» стрелок и первые крутящиеся панцири, которые заходят по дуге.
local Shells1, super = Class(ShieldWave)

function Shells1:init()
    super.init(self)
    self.time = 11
    self:stream(0, 9.5, {gap = 0.5, yellow = 0.3, trains = 0.3, shells = 0.25, speed = 5.5})
end

return Shells1
