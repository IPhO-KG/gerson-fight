-- Панцирь для пинг-понга: Герсон отбивает его молотом из точки в точку.
-- Волна командует полётом через :launch(). По пути остаётся хвост из звёзд.
local PingShell, super = Class(Bullet)

function PingShell:init(x, y)
    super.init(self, x, y)
    self:setSprite("bullets/gerson/shell", 1 / 40, true)
    self:setScale(1)
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 13)
    self.remove_offscreen = false
    self.destroy_on_hit = false
    self.star_timer = 0
    self.flying = false
end

-- Лететь в точку (tx, ty) за time секунд
function PingShell:launch(tx, ty, time)
    self.x0, self.y0, self.tx, self.ty = self.x, self.y, tx, ty
    self.time, self.t = time, 0
    self.flying = true
end

function PingShell:update()
    if self.flying then
        self.t = self.t + DT
        local p = math.min(1, self.t / self.time)
        self.x = self.x0 + (self.tx - self.x0) * p
        self.y = self.y0 + (self.ty - self.y0) * p
        if p >= 1 then self.flying = false end

        self.star_timer = self.star_timer - DTMULT
        if self.star_timer <= 0 then
            self.star_timer = 4 -- в оригинале звезда каждые ~4 кадра (шаг ~47 px)
            self.wave:spawnBullet("gerson/star", self.x, self.y, nil, nil, 0.65) -- в оригинале видно ~5 звёзд следа: живёт ~0.65 с
        end
    end
    super.update(self)
end

return PingShell
