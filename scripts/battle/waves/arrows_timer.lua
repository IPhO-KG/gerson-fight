-- Ход 4 (первое видео 47.87-57.4 с). Восьмиугольник с начала. Герсон поднимает молот (0.78-2.3 с),
-- сверху спускается таймер (появляется в 1.0 с, повисает в 5.9 с, замах в 7.03 с, удар в 7.43 с).
-- После удара: белый силуэт над рамкой, колонна x 284-363 (7.93-8.13 с), клон ныряет; конец в 9.53 с.
-- Время — момент удара о топор от появления рамки (с), затем сторона и время полёта от края экрана.
-- Снято трекером по каждому кадру первого видео (30 кадров/с).
local ArrowsTimer, super = Class(ShieldWave)

function ArrowsTimer:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = 9.53
    self:octagonAt(0)
    self:arrowF(4.12, 2, 0.66) -- D
    self:arrowF(4.47, 5, 0.67) -- UL
    self:arrowF(4.76, 2, 0.63) -- D
    self:arrowF(5.14, 7, 0.69) -- UR
    self:arrowF(5.83, 2, 0.69) -- D
    self:arrowF(6.18, 0, 0.65) -- R
    self:arrowF(6.48, 2, 0.65) -- D
    self:arrowF(6.86, 4, 0.65) -- L
    self.timer_time = 7.43
    self.hide_at = 4.6 -- Герсон уходит вихрем (52.47-52.65 с первого видео)
    self.timer_spec = {from = "top", appear = 6.43, hang = 4.9}
end

function ArrowsTimer:afterSlam()
    -- колонна видна 7.93-8.13 с, удар 7.43 с: через 0.5 с после удара
    self.timer:after(0.45, function() self:column(284, 363, 0.25) end) -- белый пик 7.97-8.07 с
end

return ArrowsTimer
