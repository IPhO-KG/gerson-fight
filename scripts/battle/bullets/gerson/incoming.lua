-- Стрелка для зелёной души: летит к душе с одной из 4 сторон.
-- Красная бьёт с той стороны, откуда летит. Жёлтая (reverse = true) у самой
-- рамки облетает душу и бьёт с противоположной стороны.
local Incoming, super = Class(Bullet)
local START_DISTANCE = 230
local TURN_DISTANCE = 75
local TURN_TIME = 0.35

-- side: угол стороны, откуда летит (0 справа, pi/2 снизу, pi слева, -pi/2 сверху)
function Incoming:init(side, speed, reverse)
    local soul = Game.battle.soul
    self.cx, self.cy = soul.x, soul.y
    self.angle = side
    self.dist = START_DISTANCE
    super.init(self, self.cx + math.cos(side) * self.dist, self.cy + math.sin(side) * self.dist,
        reverse and "bullets/gerson/arrow_yellow" or "bullets/gerson/arrow_red")
    self:setScale(1) -- в оригинале стрелка 10x18 игровых пикселей с обводкой в 1 пиксель

    self.speed = (speed or 4) * 30
    self.reverse = reverse
    self.is_green = true -- снаряд зелёной фазы (убирается при ударе молота-таймера)
    self.age = 0
    self.start_angle = side
    self.turn_at = (START_DISTANCE - TURN_DISTANCE) / self.speed
    self.played_turn_sound = false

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

    self.age = self.age + DT
    local turning = false
    if not self.reverse or self.age < self.turn_at then
        self.dist = START_DISTANCE - self.speed * self.age
    else
        if not self.played_turn_sound then
            self.played_turn_sound = true
            Assets.playSound("wing", 0.5)
        end

        local elapsed = self.age - self.turn_at
        if elapsed < TURN_TIME then
            turning = true
            local p = elapsed / TURN_TIME
            -- Smoothly join both straight approaches at the endpoints of the turn.
            self.angle = self.start_angle + math.pi * p * p * (3 - 2 * p)
            self.dist = TURN_DISTANCE + self.speed * TURN_TIME * p * (1 - p) * (2 * p - 1)
        else
            self.angle = self.start_angle + math.pi
            self.dist = TURN_DISTANCE - self.speed * (elapsed - TURN_TIME)
        end
    end
    self:updatePosition()

    -- Топор лежит на радиусе shield_radius: блокируем, если он смотрит сюда
    if not turning and soul.blocks and self.dist <= soul.shield_radius + 9 then
        if soul:blocks(self.angle) then
            soul:onBlock()
            self:remove()
            return
        end
    end
    if self.dist < -20 then self:remove() return end

    super.update(self)
end

return Incoming
