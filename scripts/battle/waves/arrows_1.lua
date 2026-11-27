-- Ход 1 (первое видео 5.77-13.5 с; второе видео 146-154 с — совпадает до кадра).
-- Медленные стрелки, потом «шквал»: быстрые справа и слева через 0.30 с, в конце три сверху через 0.13 с.
-- Время — момент удара о топор от появления рамки (с), затем сторона и время полёта от края экрана.
-- Снято трекером по каждому кадру первого видео (30 кадров/с).
local Arrows1, super = Class(ShieldWave)

function Arrows1:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = 7.7
    self:arrowF(1.90, 6, 1.35) -- U
    self:arrowF(2.44, 6, 1.35) -- U
    self:arrowF(3.02, 6, 1.37) -- U
    self:arrowF(3.60, 4, 1.94) -- L
    self:arrowF(4.58, 2, 1.80) -- D
    self:arrowF(5.18, 0, 0.51) -- R
    self:arrowF(5.48, 0, 0.51) -- R
    self:arrowF(5.78, 4, 0.51) -- L
    self:arrowF(6.08, 4, 0.50) -- L
    self:arrowF(6.38, 0, 0.51) -- R
    self:arrowF(6.69, 4, 0.51) -- L
    self:arrowF(7.00, 6, 0.53) -- U
    self:arrowF(7.13, 6, 0.53) -- U
    self:arrowF(7.26, 6, 0.53) -- U
end

return Arrows1
