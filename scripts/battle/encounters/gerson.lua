local GersonEncounter, super = Class(Encounter)

function GersonEncounter:init()
    super.init(self)

    self.text = "* Gerson blocks the way!\n* The old hammer gleams."

    -- Музыка: assets/music/gerson.ogg. Если файла нет, играет стандартная "battle".
    self.music = Assets.getMusicPath("gerson") and "gerson" or "battle"

    self.background = true

    self:addEnemy("gerson")
end

-- Атаки с полем green_soul = true (waves/shield_*.lua) получают зелёную душу со щитом
function GersonEncounter:createSoul(x, y, color)
    for _, wave in ipairs(Game.battle.waves or {}) do
        if wave.green_soul then
            return GreenSoul(x, y)
        end
    end
    local soul = super.createSoul(self, x, y, color)
    soul.speed = 5
    return soul
end

-- После 14-го хода (весь сценарий атак пройден) вместо хода игрока идёт
-- финальная сцена: Сьюзи отвечает своим ударом, и бой заканчивается победой.
function GersonEncounter:onTurnStart()
    local gerson = Game.battle.enemies[1]
    if self.finale_started or not gerson or (gerson.turn or 0) < #gerson.wave_order then return end
    self.finale_started = true
    -- Движок после onTurnStart сам ставит ход игрока, поэтому сцену запускаем кадром позже
    Game.battle.timer:after(1 / 30, function() self:startFinale(gerson) end)
end

function GersonEncounter:startFinale(gerson)
    local cutscene = Game.battle:startCutscene(function(cutscene)
        Game.battle.battle_ui:clearEncounterText()
        local susie = cutscene:getCharacter("susie")
        gerson:setAnimation("hammer_up")
        cutscene:battlerText(gerson, "Hoho! Ya\nweathered the\nwhole storm!")
        cutscene:battlerText(susie, "...Okay.\nI think I get\nit now.", {right = true})
        cutscene:battlerText(susie, "My turn.\nTake THIS!!!", {right = true})

        susie:setAnimation("battle/spell")
        cutscene:wait(0.5)
        Assets.playSound("rudebuster_swing")
        local x, y = susie:getRelativePos(susie.width, susie.height / 2 - 10, Game.battle)
        local tx, ty = gerson:getRelativePos(gerson.width / 2, gerson.height / 2, Game.battle)
        local hit = false
        local blast = RudeBusterBeam(true, x, y, tx, ty, function()
            Assets.playSound("scytheburst")
            gerson:flash()
            gerson:shake(6)
            gerson:setAnimation("hurt")
            hit = true
        end)
        blast.layer = BATTLE_LAYERS["above_ui"]
        Game.battle:addChild(blast)
        cutscene:wait(function() return hit end)
        cutscene:wait(1)
        gerson:setAnimation("idle")
        cutscene:battlerText(gerson, "Hah! NOW that's\na hero's swing!")
        cutscene:battlerText(gerson, "Alright, kid.\nYou win.")
    end)
    cutscene:after(function()
        gerson:setAnimation("idle")
        Game.battle:setState("VICTORY")
    end, true)
end

-- После победы / пощады возвращаемся в меню Kristal
function GersonEncounter:onReturnToWorld(events)
    Mod.return_to_menu = true
end

return GersonEncounter
