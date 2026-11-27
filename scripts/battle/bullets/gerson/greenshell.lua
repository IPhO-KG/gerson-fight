-- Крутящийся панцирь для зелёной души. Подлетает к душе по дуге и в конце
-- бьёт со стороны side (одно из 8 направлений). Отбивается топором, как стрелка.
local GreenShell, super = Class(Bullet)

-- side: сторона удара; sweep: на сколько радиан панцирь закручивается по пути
-- bounce (необязательно): {flight, start, back, apex} — отскакивающий панцирь (ходы 8-10
-- первого видео): летит от края экрана, после блока ~2 кадра жёлтый у топора, по параболе
-- уходит наружу до apex и через back секунд после первого удара бьёт ту же сторону снова.
function GreenShell:init(side, speed, sweep, bounce)
    local soul = Game.battle.soul
    self.cx, self.cy = soul.x, soul.y
    self.side = side
    self.sweep = sweep or 0
    self.start_dist = 240
    self.dist = self.start_dist
    self.bounce = bounce
    if bounce then
        self.start_dist = bounce.start
        self.dist = bounce.start
        speed = (bounce.start - 45) / math.max(1, bounce.flight * 30)
    end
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
    if self.arc_time then
        -- Парабола между двумя ударами (первое видео, ход 9: 141.0-142.8 с и 143.3-145.4 с)
        self.arc_time = self.arc_time + DT
        local b = self.bounce
        local hold = 2 / 30
        local span = b.back - hold
        local p = math.max(0, math.min(1, (self.arc_time - hold) / span))
        self.dist = 45 + (b.apex - 45) * 4 * p * (1 - p)
        self:updatePosition()
        if self.arc_time >= b.back then
            self.arc_time = nil
            if soul.blocks and soul:blocks(self.side) then
                -- второй блок: панцирь рассыпается (145.40 с)
                soul:onBlock()
                Assets.playSound("bump", 0.6)
                self:remove()
                return
            end
            -- не отбит: летит в сердце
            self.speed = 6
            self.bounce = nil
        end
        return super.update(self)
    end
    if self.bounced then
        -- Второе видео, 289.70-290.27 с: отбитый панцирь ~5 кадров прижат к топору,
        -- желтеет и улетает обратно по той же линии. Урона больше не наносит.
        self.hold = self.hold - DT
        if self.hold <= 0 then
            self.dist = self.dist + self.speed * 1.1 * DTMULT -- обратно чуть быстрее, чем внутрь (~310 px/с видео)
            self:updatePosition()
            if self.dist > 420 then self:remove() return end
        end
        return super.update(self)
    end
    self.dist = self.dist - self.speed * DTMULT
    self:updatePosition()

    if soul.blocks and self.dist <= 45 then
        if soul:blocks(self.side) then
            soul:onBlock()
            Assets.playSound("bump", 0.6)
            self.sweep = 0
            if self.bounce then
                self.arc_time = 0
                self.dist = 45
                self:setSprite("bullets/gerson/shell_yellow", 1 / 30, true)
                return super.update(self)
            end
            self.bounced = true
            self.hold = 5 / 30
            self.sweep = 0
            self.collider = nil
            self.is_green = false
            self:setSprite("bullets/gerson/shell_yellow", 1 / 30, true)
            return
        end
    end
    super.update(self)
end

return GreenShell
