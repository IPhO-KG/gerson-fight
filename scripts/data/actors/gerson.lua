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

    -- Кадры вырезаны из спрайт-листа (номера ячеек в README)
    self.animations = {
        ["idle"]      = {"idle", 0.15, true},
        ["hurt"]      = {"hurt", 1, true},
        ["spin"]      = {"spin", 1 / 20, true},       -- вихрь-телепорт
        ["hammer_up"] = {"hammer_up", 1 / 12, true},  -- держит молот над головой (таймер)
        ["bat"]       = {"bat", 1 / 20, false},       -- отбивает панцирь
        ["jump"]      = {"jump", 1 / 12, false},
        ["throw"]     = {"throw", 1 / 24, true},      -- бросает молоты фонтаном
        ["dash"]      = {"dash", 1 / 15, true},
        ["land"]      = {"land", 1 / 12, false},
        ["swing"]     = {"swing", 1 / 10, false},
        ["dodge"]     = {"dodge", 1, true},          -- уворот от удара Сьюзи
    }

    -- Смещения: ноги на одном уровне с idle (68x50), по центру
    self.offsets = {
        ["idle"]      = {0, 0},
        ["hurt"]      = {0, 1},
        ["spin"]      = {-8, -10},
        ["hammer_up"] = {-5, -11},
        ["bat"]       = {-14, -20},
        ["jump"]      = {-11, -26},
        ["throw"]     = {-8, -25},
        ["dash"]      = {-19, 0},
        ["land"]      = {-6, -22},
        ["swing"]     = {-13, -44},
        ["dodge"]     = {14, -3},
    }
end

return actor
