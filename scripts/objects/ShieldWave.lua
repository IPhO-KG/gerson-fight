-- Общая основа для атак с зелёной душой (waves/shield_*.lua).
-- Наследник задаёт параметры в init(), а эта база сама генерирует серию снарядов.
local ShieldWave, super = Class(Wave)

local SIDES = {0, math.pi / 2, math.pi, -math.pi / 2}

function ShieldWave:init()
    super.init(self)
    self.green_soul = true -- encounter создаст GreenSoul (см. encounters/gerson.lua)
    self:setArenaSize(142, 142)

    self.count = 10            -- сколько снарядов
    self.interval = 0.6        -- секунд между снарядами
    self.speed = 4             -- пикселей за кадр (30 FPS)
    self.reverse_chance = 0    -- доля жёлтых «обходящих» снарядов
    self.quick_chance = 0      -- шанс, что следующий прилетит почти сразу с другой стороны
end

function ShieldWave:getDifficulty()
    local attacker = self:getAttackers()[1]
    return attacker and attacker.difficulty or 1
end

function ShieldWave:fire(side, reverse, speed)
    if not Game.battle.soul then return end
    self:spawnBullet("gerson/incoming", side, speed, reverse)
end

function ShieldWave:onStart()
    local diff = self:getDifficulty()
    local speed = self.speed * diff
    local t = 0.4
    local last
    for _ = 1, self.count do
        local side
        repeat side = TableUtils.pick(SIDES) until side ~= last or love.math.random() < 0.3
        last = side
        local reverse = love.math.random() < self.reverse_chance
        self.timer:after(t, function() self:fire(side, reverse, speed) end)
        if love.math.random() < self.quick_chance then
            t = t + 0.28 / diff
        else
            t = t + self.interval / diff
        end
    end
    -- Волна длится, пока не долетит последний снаряд
    self.time = t + 230 / (speed * 30) + 0.8
    Game.battle.wave_length = math.max(Game.battle.wave_length, self.time)
end

return ShieldWave
