-- Ход 4. Восьмиугольник, 8 направлений. Сверху спускается молот-таймер; удар делает душу красной.
local ArrowsTimer, super = Class(ShieldWave)

function ArrowsTimer:init()
    super.init(self)
    self.time = 9.3
    self:octagonAt(0)
    self:stream(0, 6, {gap = 0.5, yellow = 0.3, dirs = {0, 1, 2, 3, 4, 5, 6, 7}, speed = 5.5})
    self.timer_time = 7.4
end

return ArrowsTimer
