-- Атака: зелёная душа, жёлтые снаряды облетают и бьют с другой стороны
local ShieldReverse, super = Class(ShieldWave)

function ShieldReverse:init()
    super.init(self)
    self.count = 12
    self.interval = 0.6
    self.speed = 4.5
    self.reverse_chance = 0.35
    self.quick_chance = 0.1
end

return ShieldReverse
