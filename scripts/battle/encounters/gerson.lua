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

-- После победы / пощады возвращаемся в меню Kristal
function GersonEncounter:onReturnToWorld(events)
    Mod.return_to_menu = true
end

return GersonEncounter
