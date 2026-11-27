local Gerson, super = Class(EnemyBattler)

function Gerson:init()
    super.init(self)

    -- Так он подписан в меню выбора цели в оригинале
    self.name = "Hammer of Justice"
    self:setActor("gerson")

    self.max_health = 2400
    self.health = 2400
    self.attack = 9      -- урон снарядов = attack * 5
    self.defense = 2
    self.money = 0

    -- Пощады нет, как в оригинале: бой заканчивается по сценарию после 14 атак
    self.spare_points = 0

    -- Бой идёт по сценарию оригинала: 14 ходов подряд, потом финальная сцена
    -- (encounters/gerson.lua). Если повторять круг, сложность растёт.
    self.difficulty = 1
    self.turn = 0

    -- Порядок атак (scripts/battle/waves/). arrows_*, shells_* и finale = зелёная душа
    self.wave_order = {
        "arrows_1",        -- 1  стрелки с 4 сторон
        "arrows_2",        -- 2  быстрее, «поезда»
        "arrows_3",        -- 3  посреди хода восьмиугольник, диагонали
        "arrows_timer",    -- 4  молот-таймер, удар, душа красная
        "shell_pingpong",  -- 5  пинг-понг панцирем, звёздный фонтан
        "hammer_fountain", -- 6  ромб, фонтан молотов, огромные молоты
        "arrows_8dir",     -- 7  стрелки с 8 сторон
        "shells_1",        -- 8  «поезда» и первые панцири
        "shells_2",        -- 9  панцири и стрелки, восьмиугольник
        "shells_timer",    -- 10 таймер, потом колонны, серпы, рывки
        "clone_rows",      -- 11 длинная арена, ряды клонов
        "hammer_fountain", -- 12 фонтан гуще
        "shells_storm",    -- 13 панцири со всех сторон
        "finale",          -- 14 таймер, полосы-рывки, кольцо клонов
    }
    self.waves = self.wave_order

    -- Реплики перед атаками, по порядку ходов
    self.dialogue_lines = {
        "Grab that axe,\nkid! Block\nwhat comes!",
        "Faster now!\nKeep yer eyes\nopen!",
        "Corners count\ntoo, y'know!",
        "Hear that?\nThat's the\nbell tollin'!",
        "Let's play a\nlittle game\nof catch!",
        "Hammers! Lots\nof 'em! Hoho!",
        "Eight ways in.\nOne way out!",
        "Shells spin\nfunny. Watch\nthe curve!",
        "Mixin' it up!",
        "When the bell\ndrops, you\nmove!",
        "How many of me\ncan ya handle?",
        "Once more,\nwith feelin'!",
        "No breaks for\nthe young!",
        "Alright, kid.\nShow me\neverything!",
    }

    self.check = "AT 9 DF 2\n* A legendary old hero.\n* Hits hard. Laughs harder."

    self.text = {
        "* Gerson adjusts his grip on\nthe hammer.",
        "* Smells like old books and\ngunpowder.",
        "* Gerson is chuckling to\nhimself.",
        "* The air rings like a bell.",
        "* Gerson cracks his neck.\n* It sounds like thunder.",
    }
    self.low_health_text = "* Gerson is breathing heavily,\nbut he's still grinning."

    -- В оригинале у Сьюзи нет ACT: только FIGHT, MAGIC (Rude Buster, OKHeal), ITEM, SPARE, DEFEND
end

-- Атаки по порядку; после 14-го хода encounter запускает финальную сцену
function Gerson:selectWave()
    -- Обычный бой начинается с обучающего хода (второе видео, 123-137 с); в бою без урона
    -- (первое видео) его нет, там сразу ход 1. Счётчик ходов он не трогает.
    -- В обычном бою Mod.run == nil (HUD и счётчик не нужны)
    if not Mod.run and not self.tutorial_done then
        self.tutorial_done = true
        self.selected_wave = "arrows_intro"
        return self.selected_wave
    end
    local count = #self.wave_order
    local index = (self.turn % count) + 1
    self.difficulty = 1 + math.floor(self.turn / count) * 0.25
    self.turn = self.turn + 1

    self.selected_wave = self.wave_order[index]
    return self.selected_wave
end

function Gerson:getEnemyDialogue()
    if self.dialogue_override then
        local dialogue = self.dialogue_override
        self.dialogue_override = nil
        return dialogue
    end
    return self.dialogue_lines[(self.turn % #self.dialogue_lines) + 1]
end

-- Как в оригинале: Герсон уворачивается от любого удара. Kristal при уроне 0
-- сам пишет MISS и вызывает onDodge.
-- В оригинале вместо HP знаки вопроса
function Gerson:getHealthDisplay()
    return "???"
end

function Gerson:hurt(amount, battler, on_defeat, color, show_status, attacked)
    return super.hurt(self, 0, battler, on_defeat, color, show_status, attacked)
end

-- Уворот: подпрыгивает вверх-назад в позу спиной, вокруг вспыхивают звёздочки
function Gerson:onDodge(battler, attacked)
    if self.dodging then return end
    self.dodging = true
    local x, y = self.x, self.y
    self:setAnimation("dodge")
    Assets.playSound("jump", 0.6)
    Game.battle.timer:tween(0.15, self, {x = x + 16, y = y - 22}, "out-quad")
    for i = 1, 5 do
        local star = Sprite(i % 2 == 0 and "bullets/gerson/star" or "bullets/gerson/star_small",
            x + 10 + MathUtils.random(-20, 30), y - 70 + MathUtils.random(-25, 15))
        star:setOrigin(0.5, 0.5)
        star:setColor(1, 0.9, 0.2)
        star.layer = BATTLE_LAYERS["above_battlers"]
        Game.battle:addChild(star)
        star.physics.speed_y = -1
        star:fadeOutAndRemove(0.6 + i * 0.05)
    end
    Game.battle.timer:after(0.7, function()
        Game.battle.timer:tween(0.15, self, {x = x, y = y}, "in-quad", function()
            self:setAnimation("idle")
            self.dodging = false
        end)
    end)
end

return Gerson
