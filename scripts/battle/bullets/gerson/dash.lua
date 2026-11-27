-- Рывок Герсона вдоль полосы-предупреждения (диагональ, вертикаль, горизонталь)
local Dash, super = Class(Bullet)

-- (cx, cy) — центр полосы, angle — направление полосы, speed — пикс/кадр
-- texture/rotation: свой спрайт и его поворот (по умолчанию спрайт «молотом вниз»)
function Dash:init(cx, cy, angle, speed, texture, rotation)
    self.cx, self.cy, self.angle = cx, cy, angle
    self.dx, self.dy = math.cos(angle), math.sin(angle)
    self.t = -240
    self.next_ghost = -150
    self.texture = texture or "bullets/gerson/dash"
    super.init(self, cx + math.cos(angle) * self.t, cy + math.sin(angle) * self.t, self.texture)
    self:setScale(1.5)
    self.speed = speed or 28
    self.rotation = rotation or (angle - math.pi / 2)
    self.collider = CircleCollider(self, self.width / 2, self.height / 2 + 10, 10)
    self.remove_offscreen = false
    self.destroy_on_hit = false
end

function Dash:update()
    self.t = self.t + self.speed * DTMULT
    self.x = self.cx + self.dx * self.t
    self.y = self.cy + self.dy * self.t

    -- Space the afterimages in world pixels so the trail does not get denser
    -- when the display refreshes faster.
    while self.t >= self.next_ghost and self.next_ghost < 150 do
        local ghost = Sprite(self.texture, self.cx + self.dx * self.next_ghost, self.cy + self.dy * self.next_ghost)
        ghost:setOrigin(0.5, 0.5)
        ghost.rotation = self.rotation
        ghost:setScale(1.5)
        ghost.alpha = 0.4
        ghost.layer = self.layer - 1
        ghost:fadeOutAndRemove(0.2)
        self.wave:spawnObject(ghost)
        self.next_ghost = self.next_ghost + 34
    end

    if self.t > 260 then self:remove() return end
    super.update(self)
end

return Dash
