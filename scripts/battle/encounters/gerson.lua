local GersonEncounter, super = Class(Encounter)

function GersonEncounter:init()
    super.init(self)

    self.text = "* Gerson blocks the way!\n* The old hammer gleams."

    -- Музыка: assets/music/gerson.ogg. Если файла нет, играет стандартная "battle".
    self.music = Assets.getMusicPath("gerson") and "gerson" or "battle"

    self.background = true
    self.default_xactions = false  -- Susie's two spells are the whole MAGIC menu here.

    -- Положение как в оригинале: на 20 px левее и на 36 ниже стандартного (550, 200)
    -- (корреляция силуэта Герсона в первом видее, 9.5 с)
    self:addEnemy("gerson", 530, 236)
end

-- Сьюзи в оригинале на 29 px правее и на 9 ниже стандартной позиции Kristal
function GersonEncounter:getPartyPosition(index)
    local x, y = super.getPartyPosition(self, index)
    return x + 29, y + 9
end

-- Свой фон: библиотека Герсона, цвет окон меняется по ходам (objects/GersonBackground.lua)
function GersonEncounter:createBackground()
    self.bg = Game.battle:addChild(GersonBackground())
    return self.bg
end

-- Атаки с полем green_soul = true (waves/shield_*.lua) получают зелёную душу со щитом
function GersonEncounter:createSoul(x, y, color)
    for _, wave in ipairs(Game.battle.waves or {}) do
        if wave.green_soul then
            local soul = GreenSoul(x, y)
            -- Вступление обычного боя: сердце красное, пока не пройдёт зелёная волна
            if wave.needsIntro and wave:needsIntro() then soul:setDormant(true) end
            return soul
        end
    end
    return RedSoul(x, y, color)
end

-- После 14-го хода (весь сценарий атак пройден) вместо хода игрока идёт
-- финальная сцена: Сьюзи отвечает своим ударом, и бой заканчивается победой.
function GersonEncounter:onTurnStart()
    local gerson = Game.battle.enemies[1]

    -- PRACTICE / SINGLE ATTACK / ENDLESS: вместо хода игрока сразу следующая атака
    local run = Mod.run
    if run and run.mode ~= "hitless" then
        Game.battle.timer:after(1 / 30, function()
            if not Game.battle or Game.battle.state ~= "ACTIONSELECT" then return end
            -- SINGLE ATTACK идёт бесконечно: прошёл атаку - HP снова полное, атака с начала
            if run.mode == "single" and run.runs >= 1 then
                run.clears = (run.clears or 0) + 1
                for _, battler in ipairs(Game.battle.party) do
                    battler.chara:setHealth(battler.chara:getStat("health"))
                end
            end
            local wave, turn, difficulty = Mod:nextAttack()
            if gerson then
                gerson.turn = turn
                gerson.difficulty = difficulty
            end
            run.runs = run.runs + 1
            Game.battle:setState("DEFENDINGBEGIN", {wave})
        end)
        return
    end

    if self.bg and gerson then self.bg.next_turn = gerson.turn + 1 end

    if self.finale_started or not gerson or (gerson.turn or 0) < #gerson.wave_order then return end
    self.finale_started = true
    -- Движок после onTurnStart сам ставит ход игрока, поэтому сцену запускаем кадром позже
    Game.battle.timer:after(1 / 30, function() self:startFinale(gerson) end)
end

-- Перед каждым ходом - реплики оригинала (Герсон рассказывает историю, иногда отвечает Сьюзи)
function GersonEncounter:getDialogueCutscene()
    if Mod.run then return end
    local gerson = Game.battle.enemies[1]
    if not gerson or not gerson.getTurnDialogue then return end
    local lines = gerson:getTurnDialogue()
    if not lines then return end
    return function(cutscene)
        local susie = Game.battle.party[1]
        for _, line in ipairs(lines) do
            if line[1] == "S" then
                cutscene:battlerText(susie, line[2], {right = true})
            else
                cutscene:battlerText(gerson, line[2])
            end
        end
    end
end

-- Финал как в оригинале: Сьюзи стреляет маленьким снарядом, Герсон уворачивается
-- и дразнит, Сьюзи бьёт серпом, экран уходит в белое.
function GersonEncounter:startFinale(gerson)
    local cutscene = Game.battle:startCutscene(function(cutscene)
        Game.battle:setSelectedParty()
        Game.battle.battle_ui:clearEncounterText()
        local susie = cutscene:getCharacter("susie")
        gerson:setAnimation("idle")
        local D = modRequire("scripts.data.gerson_dialogue")
        local bx, by = susie.sprite:getRelativePos(susie.sprite.width, susie.sprite.height / 2, Game.battle)
        for _, line in ipairs(D.ending) do
            cutscene:battlerText(susie, line[2], {right = true, x = bx + 38, y = by})
        end

        -- Выстрел Сьюзи пролетает над Герсоном
        susie:setAnimation("battle/attack")
        Assets.playSound("rudebuster_swing", 0.6)
        local sx, sy = susie:getRelativePos(susie.width, susie.height / 2, Game.battle)
        local bolt = Sprite("effects/gerson/final_bolt", sx, sy)
        bolt:setOrigin(0.5, 0.5)
        bolt:setScale(2)
        bolt.layer = BATTLE_LAYERS["above_battlers"]
        Game.battle:addChild(bolt)
        -- At 464.5–465.4 s the shot accelerates upwards past the hammer;
        -- it is still visible when Gerson starts his reply.
        local elapsed = 0
        Game.battle.timer:during(1.2, function()
            elapsed = elapsed + DT
            local travel = 51 * elapsed + 416 * elapsed * elapsed
            bolt:setPosition(sx + travel, sy - 0.145 * travel)
        end, function() bolt:remove() end)
        cutscene:wait(0.85)
        cutscene:battlerText(gerson, modRequire("scripts.data.gerson_dialogue").ending_gerson)

        -- Удар серпом и белая вспышка
        susie:setAnimation("battle/attack")
        local slash = Sprite("bullets/gerson/crescent", sx + 30, sy)
        slash:setOrigin(0.5, 0.5)
        slash:setScale(2)
        slash:setColor(0.8, 0.75, 1)
        slash.layer = BATTLE_LAYERS["above_battlers"]
        Game.battle:addChild(slash)
        Assets.playSound("scytheburst", 1)
        Game.battle.timer:tween(0.3, slash, {rotation = -math.pi * 0.8, alpha = 0})
        local white = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        white:setColor(1, 1, 1, 0)
        white.layer = BATTLE_LAYERS["top"]
        Game.battle:addChild(white)
        cutscene:wait(0.4)
        Game.battle.timer:tween(1.6, white, {alpha = 1})
        Game.battle.music:fade(0, 1.5)
        cutscene:wait(2.4)
    end)
    cutscene:after(function()
        local hitless = Mod.run and Mod.run.mode == "hitless"
        Mod.last_result = hitless and "HITLESS: CLEAR! NO HITS" or "NORMAL: CLEAR!"
        Mod.return_to_menu = true
        Game.battle:returnToWorld()
    end, true)
end

-- После победы / пощады / выхода из практики возвращаемся в титульное меню
function GersonEncounter:onReturnToWorld(events)
    if Mod.run and Mod.run.mode == "hitless" then
        Mod.last_result = "HITLESS: CLEAR! NO HITS"
    end
    Mod.return_to_menu = true
end

return GersonEncounter
