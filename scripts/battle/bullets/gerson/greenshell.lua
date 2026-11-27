-- Крутящийся панцирь для зелёной души. Подлетает к душе по дуге и в конце
-- бьёт со стороны side (одно из 8 направлений). Отбивается топором, как стрелка.
local GreenShell, super = Class(Bullet)

-- side: сторона удара; sweep: на сколько радиан панцирь закручивается по пути
function GreenShell:init(side, speed, sweep)
    local soul = Game.battle.soul
    self.cx, self.cy = soul.x, soul.y
    self.side = side
    self.sweep = sweep or 0
    self.start_dist = 240
    self.dist = self.start_dist
    super.init(self, 0, 0)
    self:setSprite("bullets/gerson/shell", 1 / 30, true)
    self:setScale(0.75)

    self.speed = speed or 3
    self.is_green = true
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 6)
    self.can_graze = false
    self.remove_offscreen = false
    self:updatePosition()
end

-- Текущий угол: в начале повёрнут на sweep, к душе выходит ровно на side
function GreenShell:getAngle()
    local p = math.max(0, (self.dist - 34) / (self.start_dist - 34))
    return self.side + self.sweep * p * p
end

function GreenShell:updatePosition()
    local a = self:getAngle()
    self.x = self.cx + math.cos(a) * self.dist
    self.y = self.cy + math.sin(a) * self.dist
end

function GreenShell:update()
    local soul = Game.battle.soul
    if not soul then self:remove() return end
    self.dist = self.dist - self.speed * DTMULT
    self:updatePosition()

    if soul.blocks and self.dist <= soul.shield_radius + 6 then
        if soul:blocks(self.side) then
            soul:onBlock()
            Assets.playSound("bump", 0.6)
            self:remove()
            return
        end
    end
    super.update(self)
end

return GreenShell
