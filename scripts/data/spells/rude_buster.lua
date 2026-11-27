-- Rude Buster против Герсона, как в оригинале: Герсон отбивает луч молотом обратно,
-- Сьюзи отбивает его топором, луч ходит туда-сюда, а в конце Герсон уходит вихрем.
-- Урона нет ни у кого. Описание и стоимость как у обычного Rude Buster из Kristal.
local spell, super = Class(Spell, "rude_buster")

function spell:init()
    super.init(self)
    self.name = "Rude Buster"
    self.cast_name = nil
    self.effect = "Rude\ndamage"
    self.description = "Deals moderate Rude-elemental damage to\none foe. Depends on Attack & Magic."
    self.cost = 50
    self.target = "enemy"
    self.tags = {"rude", "damage"}
end

function spell:getCastMessage(user, target)
    return "* " .. user.chara:getName() .. " used " .. self:getCastName() .. "!"
end

local function beam(red, from_x, from_y, to_x, to_y, after)
    local b = RudeBusterBeam(red, from_x, from_y, to_x, to_y, function()
        if after then after() end
        after = nil
    end)
    b.layer = BATTLE_LAYERS["above_ui"]
    Game.battle:addChild(b)
    return b
end

function spell:onCast(user, target)
    user:setAnimation("battle/attack")
    local ux, uy = user:getRelativePos(user.width, user.height / 2 - 10, Game.battle)
    local gx, gy = target:getRelativePos(target.width / 2, target.height / 2, Game.battle)
    local home_x, home_y = target.x, target.y

    -- Герсон отбивает: поза удара, вспышка, звук
    local function gersonHits()
        target:setAnimation("bat")
        target:flash()
        Assets.playSound("bump", 1)
        Assets.playSound("rudebuster_swing", 0.6)
        Game.battle:shakeCamera(2)
    end
    -- Сьюзи отбивает топором: белая вспышка у неё
    local function susieHits()
        user:setAnimation("battle/attack")
        user:flash()
        Assets.playSound("scytheburst", 0.8)
        Game.battle:addChild(GersonFX.Ring(ux, uy, 40, 0.25))
    end

    Game.battle.timer:script(function(wait)
        wait(15 / 30)
        local legs = {
            {false, ux, uy, gx, gy, gersonHits},
            {true,  gx, gy, ux, uy, susieHits},
            {false, ux, uy, gx, gy, gersonHits},
            {true,  gx, gy, ux, uy, susieHits},
        }
        for _, leg in ipairs(legs) do
            local done = false
            Assets.playSound("rudebuster_swing", 0.8)
            beam(leg[1], leg[2], leg[3], leg[4], leg[5], function()
                leg[6]()
                done = true
            end)
            while not done do wait() end
            wait(0.15)
        end

        -- Последний луч: Герсон уходит вихрем, луч пролетает мимо
        target:setAnimation("spin")
        local done = false
        beam(false, ux, uy, gx, gy, function() done = true end)
        Game.battle.timer:tween(0.2, target, {alpha = 0.4, y = home_y - 30})
        while not done do wait() end
        target:statusMessage("msg", "miss")
        wait(0.3)
        Game.battle.timer:tween(0.2, target, {alpha = 1, x = home_x, y = home_y})
        wait(0.25)
        target:setAnimation("idle")
        user:setAnimation("battle/idle")
        Game.battle:finishAction()
    end)
    return false
end

return spell
