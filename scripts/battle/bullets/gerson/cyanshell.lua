-- Панцирь, который после каждого блока поворачивает на 90° против часовой (атака 15 по
-- Deltarune Wiki). Снято с первого видео (215.07-225 с, трекер по каждому кадру):
--  * подлетает к первой стороне по прямой от края экрана;
--  * после блока ~2 кадра у топора, желтеет и летит по дуге: на полпути (угол +45°) уходит
--    на 169 игровых пикселей от души и возвращается к стороне, повёрнутой на 90° против часовой
--    (1.97 с: угол -139°, r 169; модель r = 45 + 124·sin(πp) даёт -141° и 166);
--  * между ударами 1.0-1.17 с (время каждого удара задаёт волна);
--  * после последнего блока улетает наружу.
local CyanShell, super = Class(Bullet)

local HIT, APEX, HOLD = 45, 169, 2 / 30

-- angle: сторона первого удара; flight: секунд до первого удара; start: расстояние старта;
-- hits: список {dt, angle} — следующие удары (dt от предыдущего удара)
function CyanShell:init(angle, flight, start, hits, options)
    local soul = Game.battle.soul
    self.cx, self.cy = soul.x, soul.y
    self.angle = angle
    self.dist = start
    self.speed = (start - HIT) / math.max(1, flight * 30)
    self.hits = hits or {}
    self.apex = options and options.apex or APEX
    self.ranked = options and options.ranked
    self.next_hit = 1
    super.init(self, 0, 0)
    self:setSprite("bullets/gerson/shell", 1 / 30, true)
    self:setShellRank(#self.hits + 1)
    self:setScale(0.75)
    self.is_green = true
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 6)
    self.can_graze = false
    self.remove_offscreen = false
    self.state = "in"
    self:updatePosition()
end

-- Only the green enamel changes color. The shell's metal rim, underside and
-- outlines keep their native colors throughout the spin.
local RANK_COLORS = {
    [3] = {0, 0.94, 0.82}, [4] = {0.76, 0.19, 0.91}, [5] = {0.98, 0.06, 0.14},
}

function CyanShell:setShellRank(rank)
    if not self.ranked then return end
    self.tint = RANK_COLORS[rank]
    if rank == 1 then self:setSprite("bullets/gerson/shell_yellow", 1 / 30, true) end
end

function CyanShell:draw()
    if not self.tint then return super.draw(self) end
    Draw.pushShader("gerson_shell_rank", {enamel = self.tint})
    super.draw(self)
    Draw.popShader()
end

function CyanShell:updatePosition()
    self.x = self.cx + math.cos(self.angle) * self.dist
    self.y = self.cy + math.sin(self.angle) * self.dist
end

function CyanShell:onHit()
    local soul = Game.battle.soul
    if soul.blocks and soul:blocks(self.angle) then
        soul:onBlock()
        Assets.playSound("bump", 0.6)
        local nxt = self.hits[self.next_hit]
        if self.ranked then
            if not nxt then self:remove() return true end
            self:setShellRank(#self.hits - self.next_hit + 1)
        else
            self:setSprite("bullets/gerson/shell_yellow", 1 / 30, true)
        end
        if nxt then
            self.next_hit = self.next_hit + 1
            self.state = "arc"
            self.arc_t, self.arc_len = 0, nxt[1]
            self.arc_from = self.angle
            self.arc_delta = (nxt[2] - self.angle + math.pi) % (2 * math.pi) - math.pi
        else
            self.state = "out"
            self.collider = nil
            self.is_green = false
        end
        return true
    end
    -- не отбит: летит дальше в сердце
    self.state = "miss"
    return false
end

-- Секунд до следующего удара о топор (для подсказки цвета и тестов)
function CyanShell:getTimeToHit()
    if self.state == "in" then return (self.dist - HIT) / math.max(0.01, self.speed * 30) end
    if self.state == "arc" then return self.arc_len - self.arc_t end
    return math.huge
end

function CyanShell:update()
    local soul = Game.battle.soul
    if not soul then self:remove() return end
    if self.state == "in" then
        self.dist = self.dist - self.speed * DTMULT
        if self.dist <= HIT then self.dist = HIT; self:onHit() end
    elseif self.state == "arc" then
        self.arc_t = self.arc_t + DT
        local p = math.max(0, math.min(1, (self.arc_t - HOLD) / (self.arc_len - HOLD)))
        self.angle = self.arc_from + self.arc_delta * p
        self.dist = HIT + (self.apex - HIT) * math.sin(math.pi * p)
        if self.arc_t >= self.arc_len then
            self.dist = HIT
            self:onHit()
        end
    elseif self.state == "out" then
        self.dist = self.dist + 8 * DTMULT
        if self.dist > 420 then self:remove() return end
    elseif self.state == "miss" then
        self.dist = self.dist - 4 * DTMULT
        if self.dist < -10 then self:remove() return end
    end
    self:updatePosition()
    super.update(self)
end

return CyanShell
