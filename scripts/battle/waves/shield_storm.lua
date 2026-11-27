-- Атака: зелёная душа, быстрая серия с двойными ударами
local ShieldStorm, super = Class(ShieldWave)

function ShieldStorm:init()
    super.init(self)
    self.count = 16
    self.interval = 0.5
    self.speed = 5
    self.reverse_chance = 0.3
    self.quick_chance = 0.3
end

return ShieldStorm
