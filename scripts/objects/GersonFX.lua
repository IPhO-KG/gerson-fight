-- Визуальные эффекты боя: двойник Герсона, кольцо удара, предупреждающие полосы,
-- шлейф. Ничего из этого не наносит урон.
local GersonFX = {}

-- Спрайт Герсона, который не является врагом: телепорты, клоны, силуэты.
-- white = true заливает его белым (как в оригинале перед ударом).
local Double, double_super = Class(Sprite)
GersonFX.Double = Double

function Double:init(texture, x, y, speed, loop)
    double_super.init(self, texture, x, y)
    self:setScale(2)
    self:setOrigin(0.5, 1)
    if speed then self:play(speed, loop ~= false) end
    self.layer = BATTLE_LAYERS["above_battlers"]
end

function Double:setWhite(on)
    if on and not self.white_fx then
        self.white_fx = self:addFX(ColorMaskFX({1, 1, 1}, 1))
    elseif not on and self.white_fx then
        self:removeFX(self.white_fx)
        self.white_fx = nil
    end
end

-- Расходящееся кольцо (удар молота-таймера)
local Ring, ring_super = Class(Object)
GersonFX.Ring = Ring

-- thick (необязательно): толстое кольцо удара таймера (первое видео 55.47-55.67 с):
-- начинается с радиуса 0.75*max и толщины thick, расширяется и истончается.
function Ring:init(x, y, max_radius, time, color, thick)
    ring_super.init(self, x, y)
    self.thick = thick
    self.ring_color = color or {1, 1, 1}
    self.t, self.time, self.max_radius = 0, time or 0.4, max_radius or 80
    self.layer = BATTLE_LAYERS["above_bullets"]
end

function Ring:update()
    self.t = self.t + DT
    if self.t >= self.time then self:remove() end
    ring_super.update(self)
end

function Ring:draw()
    local p = self.t / self.time
    local c = self.ring_color
    if self.thick then
        love.graphics.setLineWidth(math.max(1, self.thick * (1 - p)))
        Draw.setColor(c[1], c[2], c[3], 1 - p * p)
        love.graphics.circle("line", 0, 0, self.max_radius * (0.75 + 0.25 * p))
        love.graphics.setLineWidth(1)
        Draw.setColor(1, 1, 1, 1)
        return
    end
    love.graphics.setLineWidth(3)
    Draw.setColor(c[1], c[2], c[3], 1 - p)
    love.graphics.circle("line", 0, 0, self.max_radius * (0.3 + 0.7 * p))
    if p < 0.3 then
        Draw.setColor(c[1], c[2], c[3], 1 - p / 0.3)
        love.graphics.circle("fill", 0, 0, 22 * (1 - p))
    end
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)
end

-- Серая полоса-предупреждение. Повёрнутый прямоугольник; яркость растёт к моменту удара.
local Warn, warn_super = Class(Object)
GersonFX.Warn = Warn

function Warn:init(x, y, w, h, rotation, life, brighten)
    warn_super.init(self, x, y)
    self.w, self.h = w, h
    self.rotation = rotation or 0
    self.life, self.max_life = life, life
    self.brighten = brighten
end

function Warn:update()
    self.life = self.life - DT
    if self.life <= 0 then self:remove() end
    warn_super.update(self)
end

-- В оригинале полоса серая -> белая -> серая (первое видео 55.80 серая, 55.87-55.93 белая, 56.0 серая)
function Warn:draw()
    local p = 1 - self.life / self.max_life
    local l = self.brighten and p or (0.45 + 0.55 * math.sin(math.pi * p))
    Draw.setColor(l, l, l, 1)
    love.graphics.rectangle("fill", -self.w / 2, -self.h / 2, self.w, self.h)
    Draw.setColor(1, 1, 1, 1)
end

-- Шлейф поворачивающейся арены
local ArenaGhost, ghost_super = Class(Object)
GersonFX.ArenaGhost = ArenaGhost

function ArenaGhost:init(x, y, w, h, rotation)
    ghost_super.init(self, x, y)
    self.w, self.h = w, h
    self.rotation = rotation
    self.life = 0.25
end

function ArenaGhost:update()
    self.life = self.life - DT
    if self.life <= 0 then self:remove() end
    ghost_super.update(self)
end

function ArenaGhost:draw()
    love.graphics.setLineWidth(3)
    Draw.setColor(0, 0.75, 0, self.life / 0.25 * 0.6)
    love.graphics.rectangle("line", -self.w / 2, -self.h / 2, self.w, self.h)
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)
end

-- Повернуть арену с шлейфом (как при появлении арены и в атаке с молотами)
function GersonFX.spinArena(wave, from, to, time)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local w, h = arena.width, arena.height
    arena.rotation = from
    wave.timer:tween(time, arena, {rotation = to}, "out-quad")
    wave.timer:every(time / 5, function()
        wave:spawnObject(ArenaGhost(cx, cy, w, h, arena.rotation))
    end, 4)
end

-- Брызги удара
function GersonFX.impact(wave, x, y, scale)
    local fx = Sprite("effects/gerson/impact", x, y)
    fx:setOrigin(0.5, 1)
    fx:setScale(scale or 2)
    fx:play(1 / 20, false, function() fx:remove() end)
    fx.layer = BATTLE_LAYERS["above_bullets"]
    wave:spawnObject(fx)
    return fx
end

-- Спрятать настоящего Герсона на время атаки и вернуть в конце
function GersonFX.hideGerson(wave, gerson)
    if not gerson then return end
    wave.gerson_home = wave.gerson_home or {gerson.x, gerson.y}
    gerson:setAnimation("spin")
    wave.timer:tween(0.25, gerson, {alpha = 0})
end

function GersonFX.restoreGerson(wave, gerson)
    if not gerson then return end
    if wave.gerson_home then gerson.x, gerson.y = wave.gerson_home[1], wave.gerson_home[2] end
    gerson.alpha = 1
    gerson:setAnimation("idle")
end

return GersonFX
