local actor, super = Class(Actor, "gerson")

function actor:init()
    super.init(self)

    self.name = "Gerson"

    -- Размер кадра idle (assets/sprites/enemies/gerson/idle_*.png)
    self.width = 68
    self.height = 50

    self.color = {0.3, 0.8, 0.4}

    self.path = "enemies/gerson"
    self.default = "idle"

    self.animations = {
        ["idle"] = {"idle", 0.15, true},
        ["hurt"] = {"hurt", 1, true},
        ["spin"] = {"spin", 1 / 15, true},
    }

    -- Смещения, чтобы ноги стояли на одном уровне
    self.offsets = {
        ["idle"] = {0, 0},
        ["hurt"] = {0, 15},
        ["spin"] = {-8, -10},
    }
end

return actor
