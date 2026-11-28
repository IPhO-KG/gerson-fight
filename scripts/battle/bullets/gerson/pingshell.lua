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

-- Лететь по ломаной за time секунд. Оригинал (запись 09.51.02, 30 к/с по зелёной спине панциря):
-- по прямой панцирь летит ровно (~330 px/с, 5.63-6.6 с: x 517->180), а у стенки рамки почти
-- замирает на ~0.3 с (7.2-7.5 с: x 356->380 у верха; 8.0-8.33 с: x 370->330 у низа; 12.47-12.7 у низа)
-- и снова разгоняется. Время между отбивами при этом то же, что в 1080p (1.1, 1.1, 0.95, 0.8 ...).
-- Модель: в зоне W вокруг отскока скорость v*(1+0.9cos(2πu))/1.9 - на краях v, у стенки v/19.
local LINGER_A = 0.9

function PingShell:launchPath(points, time)
    self.pts = {{self.x, self.y}}
    for _, p in ipairs(points) do table.insert(self.pts, p) end
    self.cum = {0}
    for i = 2, #self.pts do
        local a, b = self.pts[i - 1], self.pts[i]
        self.cum[i] = self.cum[i - 1] + math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
    end
    local L = self.cum[#self.cum]
    time = math.max(time, 0.01)
    -- зоны замедления у отскоков
    local zones, extra = {}, 0
    for i = 2, #self.pts - 1 do
        local before = self.cum[i] - self.cum[i - 1]
        local after = self.cum[i + 1] - self.cum[i]
        local h = math.min(30, before * 0.45, after * 0.45)
        if h > 1 then
            table.insert(zones, {self.cum[i] - h, self.cum[i] + h})
            extra = extra + LINGER_A * 2 * h
        end
    end
    local v = (L + extra) / time
    -- куски {t0, t1, d0, d1, zone?} по порядку
    self.pieces = {}
    local t, d = 0, 0
    for _, z in ipairs(zones) do
        if z[1] > d then
            local dt = (z[1] - d) / v
            table.insert(self.pieces, {t, t + dt, d, z[1]})
            t, d = t + dt, z[1]
        end
        local W = z[2] - z[1]
        local dt = (1 + LINGER_A) * W / v
        table.insert(self.pieces, {t, t + dt, z[1], z[2], true})
        t, d = t + dt, z[2]
    end
    table.insert(self.pieces, {t, math.max(t + (L - d) / v, t + 0.001), d, L})
    self.time, self.t = time, 0
    self.flying = true
end

function PingShell:distanceAt(t)
    for _, pc in ipairs(self.pieces) do
        if t <= pc[2] then
            local u = math.max(0, (t - pc[1]) / (pc[2] - pc[1]))
            if pc[5] then
                -- d(u) = u + a*sin(2πu)/(2π): скорость 1+a*cos(2πu), у стенки (u=0.5) минимальна
            end
            return pc[3] + (pc[4] - pc[3]) * u
        end
    end
    return self.cum[#self.cum]
end

function PingShell:update()
    if self.flying then
        self.t = self.t + DT
        local p = math.min(1, self.t / self.time)
        local d = self:distanceAt(self.t)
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
