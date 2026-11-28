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
    self:launchPath({{tx, ty}}, time)
end

-- Лететь по ломаной (отскоки от стенок) с постоянной скоростью за time секунд
function PingShell:launchPath(points, time)
    self.pts = {{self.x, self.y}}
    for _, p in ipairs(points) do table.insert(self.pts, p) end
    self.cum = {0}
    for i = 2, #self.pts do
        local a, b = self.pts[i - 1], self.pts[i]
        self.cum[i] = self.cum[i - 1] + math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
    end
    self.time, self.t = math.max(time, 0.01), 0
    self.flying = true
end

function PingShell:update()
    if self.flying then
        self.t = self.t + DT
        local p = math.min(1, self.t / self.time)
        local d = p * self.cum[#self.cum]
        for i = 2, #self.pts do
            if d <= self.cum[i] or i == #self.pts then
                local seg = math.max(self.cum[i] - self.cum[i - 1], 0.001)
                local f = math.min(1, (d - self.cum[i - 1]) / seg)
                local a, b = self.pts[i - 1], self.pts[i]
                self.x = a[1] + (b[1] - a[1]) * f
                self.y = a[2] + (b[2] - a[2]) * f
                break
            end
        end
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
