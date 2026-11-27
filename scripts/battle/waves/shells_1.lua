-- Ход 8 (первое видео 118.63-130.1 с). Восьмиугольник. Стрелки тройками с боков,
-- потом отскакивающие панцири: сверху, слева, справа.
-- Время — момент удара о топор от появления рамки (с), затем сторона и время полёта от края экрана.
-- Снято трекером по каждому кадру первого видео (30 кадров/с).
local Shells1, super = Class(ShieldWave)

function Shells1:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = 11.5
    self:octagonAt(0)
    self:arrowF(1.23, 4, 0.63) -- L
    self:arrowF(1.72, 4, 0.78) -- L
    self:arrowF(1.90, 0, 0.64) -- R
    self:arrowF(2.22, 0, 0.70) -- R
    self:arrowF(2.38, 0, 0.78) -- R
    self:arrowF(2.48, 6, 0.91) -- U
    self:arrowF(2.85, 5, 1.02) -- UL
    self:arrowF(3.19, 2, 0.90) -- D
    self:arrowF(3.57, 1, 1.01) -- DR
    self:arrowF(3.96, 0, 0.64) -- R
    self:arrowF(4.29, 0, 0.70) -- R
    self:arrowF(4.45, 0, 0.76) -- R
    self:arrowF(4.63, 4, 0.64) -- L
    self:arrowF(4.79, 4, 0.70) -- L
    self:arrowF(5.00, 4, 0.76) -- L
    self:arrowF(5.19, 2, 0.88) -- D
    self:arrowF(5.57, 1, 1.01) -- DR
    self:arrowF(5.87, 6, 0.90) -- U
    self:shellB(6.97, 6, 0.55, 1.46, 208) -- U, второй удар через 1.46 с, вершина 208
    self:shellB(9.30, 4, 0.75, 1.27, 202) -- L, второй удар через 1.27 с, вершина 202
    self:shellB(9.83, 0, 0.75, 1.20, 207) -- R, второй удар через 1.20 с, вершина 207
    self:arrowF(10.88, 4, 1.46) -- L
end

return Shells1
