-- Атака: зелёная душа, обычные снаряды
local ShieldBasic, super = Class(ShieldWave)

function ShieldBasic:init()
    super.init(self)
    self.count = 10
    self.interval = 0.65
    self.speed = 4
    self.reverse_chance = 0
    self.quick_chance = 0
end

return ShieldBasic
