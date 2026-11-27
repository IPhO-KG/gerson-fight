local Gerson, super = Class(EnemyBattler)

function Gerson:init()
    super.init(self)

    self.name = "Gerson"
    self:setActor("gerson")

    self.max_health = 2400
    self.health = 2400
    self.attack = 9      -- урон снарядов = attack * 5
    self.defense = 2
    self.money = 0

    -- SPARE без ACT не даёт пощады: её надо заработать действиями
    self.spare_points = 0

    -- Сложность растёт после каждого полного круга атак
    self.difficulty = 1
    self.turn = 0

    -- Сколько ходов надо продержаться, чтобы Герсон сдался сам
    self.survive_turns = 14

    -- Порядок атак (scripts/battle/waves/). shield_* = зелёная душа со щитом
    self.wave_order = {
        "shield_basic",
        "shell_stars",
        "hammer_rain",
        "shield_reverse",
        "clone_slam",
        "dive_slam",
        "shield_storm",
    }
    self.waves = self.wave_order

    -- Реплики перед атаками, по порядку
    self.dialogue_lines = {
        "Arrows mean\nhammers, kid!\nBlock 'em!",
        "Hoho! Let's see\nyou keep up with\nan old shell!",
        "Watch the sky!\nIt's rainin'\nhammers!",
        "Yellow ones\nare sneaky.\nJust like me!",
        "How many of me\ncan ya handle?",
        "Stay off the\nlines, now!",
        "Alright! All\ntogether now!",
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

    -- В бою только Сьюзи, поэтому все ACT лежат в её меню магии
    self:registerActFor("susie", "Check")
    self:registerActFor("susie", "Taunt", "Mercy\n+20")
    self:registerActFor("susie", "Listen", "Mercy\n+15")
    self:registerActFor("susie", "Duel", "Mercy\n+35", nil, 40)
end

-- Атаки по кругу, каждый круг быстрее
function Gerson:selectWave()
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

-- Продержалась нужное число ходов: Герсон сдаётся и его можно пощадить
function Gerson:onTurnStart()
    if self.turn >= self.survive_turns and self.mercy < 100 then
        self:addMercy(100 - self.mercy)
        self.dialogue_override = "Hoho...\nAlright, kid.\nYou win this one."
    end
end

function Gerson:onAct(battler, name)
    if name == "Taunt" then
        self:addMercy(20)
        self.dialogue_override = "Hah! Got a\nmouth on ya!\nI like it!"
        return "* Susie called Gerson an old\nfossil.\n* He laughed so hard he coughed."

    elseif name == "Listen" then
        self:addMercy(15)
        self.dialogue_override = "Where was I...?\nAh, yes!"
        return {
            "* Susie listened to Gerson's\nstory about the old days.",
            "* She pretended not to care.\n* She cared a little."
        }

    elseif name == "Duel" then
        self:addMercy(35)
        self.dialogue_override = "Now THAT'S\nthe spirit!"
        return {
            "* Susie challenged Gerson to a\nproper duel!",
            "* Gerson's shell rattles with\nexcitement."
        }

    elseif name == "Standard" then
        self:addMercy(10)
        return "* Susie flexed at Gerson.\n* Gerson flexed back."
    end

    return super.onAct(self, battler, name)
end

return Gerson
