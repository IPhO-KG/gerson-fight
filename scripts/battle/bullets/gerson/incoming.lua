-- Стрелка для зелёной души: летит к душе с одной из 4 сторон.
-- Красная бьёт с той стороны, откуда летит. Жёлтая (reverse = true) у самой
-- рамки облетает душу и бьёт с противоположной стороны.
local Incoming, super = Class(Bullet)

-- side: угол стороны, откуда летит (0 справа, pi/2 снизу, pi слева, -pi/2 сверху)
function Incoming:init(side, speed, reverse)
    local soul = Game.battle.soul
    self.cx, self.cy = soul.x, soul.y
    self.angle = side
    self.dist = 230
    super.init(self, self.cx + math.cos(side) * self.dist, self.cy + math.sin(side) * self.dist,
        reverse and "bullets/gerson/arrow_yellow" or "bullets/gerson/arrow_red")
    self:setScale(1) -- в оригинале стрелка 10x18 игровых пикселей с обводкой в 1 пиксель

    self.speed = speed or 4
    self.reverse = reverse
    self.is_green = true -- снаряд зелёной фазы (убирается при ударе молота-таймера)
    self.turn_timer = nil

    -- Хитбокс у острия (спрайт нарисован остриём вниз)
    self.collider = CircleCollider(self, self.width / 2, self.height - 3, 3)
    self.can_graze = false
    self.remove_offscreen = false

    self:updatePosition()
end

function Incoming:updatePosition()
    self.x = self.cx + math.cos(self.angle) * self.dist
    self.y = self.cy + math.sin(self.angle) * self.dist
    -- Остриём к душе: направление полёта = angle + pi, спрайт смотрит вниз (pi/2)
    self.rotation = self.angle + math.pi / 2
end

function Incoming:update()
    local soul = Game.battle.soul
    if not soul then self:remove() return end

    if self.turn_timer then
        -- Облёт вокруг души на 180°
        self.turn_timer = self.turn_timer + DT
        local t = math.min(1, self.turn_timer / 0.35)
        self.angle = self.turn_from + math.pi * (1 - (1 - t) * (1 - t))
        if t >= 1 then self.turn_timer = nil end
    else
        self.dist = self.dist - self.speed * DTMULT
        if self.reverse and self.dist <= 75 then
            self.reverse = false
            self.turn_timer = 0
            self.turn_from = self.angle
            Assets.playSound("wing", 0.5)
        end
    end
    self:updatePosition()

    -- Топор лежит на радиусе shield_radius: блокируем, если он смотрит сюда
    if not self.turn_timer and soul.blocks and self.dist <= soul.shield_radius + 9 then -- остриё (центр + 9) касается топора
        if soul:blocks(self.angle) then
            soul:onBlock()
            self:remove()
            return
        end
    end

    super.update(self)
end

return Incoming
