local actor, super = Class(Actor, "gerson")

function actor:init()
    super.init(self)

    self.name = "Gerson"
    self.voice = "gerson"

    -- Размер кадра idle (assets/sprites/enemies/gerson/idle_*.png)
    self.width = 68
    self.height = 50

    self.color = {0.3, 0.8, 0.4}

    self.path = "enemies/gerson"
    self.default = "idle"

    -- Кадры вырезаны из спрайт-листа (номера ячеек в README)
    self.animations = {
        -- Покой как в оригинале: тело (ячейки 137-150) по 0.1 с, ленту рисует GersonHair
        ["idle"]      = {"idle_body", 1 / 10, true},
        ["hurt"]      = {"hurt", 1, true},
        ["spin"]      = {"spin", 1 / 20, true},       -- вихрь-телепорт
        ["hammer_up"] = {"hammer_up", 1 / 12, true},  -- держит молот над головой (таймер)
        ["bat"]       = {"bat", 1 / 20, false},       -- отбивает панцирь
        ["juggle"]    = {"juggle", 1 / 15, true, frames = {1, 1, 1, 2, 3}},
        ["jump"]      = {"jump", 1 / 12, false},
        ["throw"]     = {"throw", 1 / 24, false},     -- один замах и бросок
        ["dash"]      = {"dash", 1 / 15, true},
        ["land"]      = {"land", 1 / 12, false},
        ["swing"]     = {"swing", 1 / 10, false},
        ["swing_hit"] = {"swing", 0.3, false},             -- присед 0.3 с, потом удар полумесяцем
        ["bat_after"] = {"bat", 1, false, frames = {1}},   -- поза после удара (спиной, молот внизу)
        ["dodge"]     = {"evade", 1 / 24, false},          -- уворот от удара Сьюзи
    }

    -- Смещения: ноги на одном уровне с idle (68x50), по центру
    self.offsets = {
        ["idle"]      = {0, 0},
        ["idle_body"] = {0, 11},  -- тело без ленты: та же точка, что у idle_1 (68x50)
        ["hurt"]      = {0, 1},
        ["spin"]      = {-8, -10},
        ["hammer_up"] = {-5, -11},
        ["bat"]       = {-14, -20},
        ["juggle"]    = {4, -6},
        ["jump"]      = {-11, -26},
        ["throw"]     = {-8, -25},
        ["dash"]      = {-19, 0},
        ["land"]      = {-6, -22},
        ["swing"]     = {-13, -44},
        ["evade"]     = {9, -54},
    }
end

-- The recording repeats one syllable about every tenth of a second. Let it
-- ring out across letters and keep punctuation and text skipping in Kristal.
function actor:onTextSound()
    if not self.talking or not self.talking:isPlaying() then
        self.talking = Assets.playSound("voice/gerson")
    end
    return true
end

return actor
