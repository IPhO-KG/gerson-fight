-- Рывок Герсона вдоль полосы-предупреждения (диагональ, вертикаль, горизонталь)
local Dash, super = Class(Bullet)

-- (cx, cy) — центр полосы, angle — направление полосы, speed — пикс/кадр
function Dash:init(cx, cy, angle, speed)
    self.cx, self.cy, self.angle = cx, cy, angle
    self.t = -240
    super.init(self, cx + math.cos(angle) * self.t, cy + math.sin(angle) * self.t, "bullets/gerson/dash")
    self:setScale(1.5)
    self.speed = speed or 28
    self.rotation = angle - math.pi / 2 -- спрайт нарисован «молотом вниз»
    self.collider = CircleCollider(self, self.width / 2, self.height / 2 + 10, 10)
    self.remove_offscreen = false
    self.destroy_on_hit = false
end

function Dash:update()
    self.t = self.t + self.speed * DTMULT
    self.x = self.cx + math.cos(self.angle) * self.t
    self.y = self.cy + math.sin(self.angle) * self.t

    -- Шлейф
    if self.t > -150 and self.t < 150 then
        local ghost = Sprite("bullets/gerson/dash", self.x, self.y)
        ghost:setOrigin(0.5, 0.5)
        ghost.rotation = self.rotation
        ghost:setScale(1.5)
        ghost.alpha = 0.4
        ghost.layer = self.layer - 1
        ghost:fadeOutAndRemove(0.2)
        self.wave:spawnObject(ghost)
    end

    if self.t > 260 then self:remove() return end
    super.update(self)
end

return Dash
