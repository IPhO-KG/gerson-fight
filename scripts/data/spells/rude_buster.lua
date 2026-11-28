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

-- Подсказка "PRESS Z" (скриншот оригинала): красные буквы на сером полупрозрачном фоне
-- прямо перед Сьюзи, пока отражённый луч подлетает
local PressZ = Class(Object)
function PressZ:init(x, y)
    Object.init(self, x, y)
    self.font = Assets.getFont("main")
    self.layer = BATTLE_LAYERS["top"]
end
function PressZ:draw()
    local w = self.font:getWidth("PRESS Z")
    Draw.setColor(0.75, 0.75, 0.75, 0.55)
    love.graphics.rectangle("fill", -3, -3, w * 0.75 + 6, 30)
    Draw.setColor(1, 0.15, 0.15, 1)
    love.graphics.setFont(self.font)
    love.graphics.print("PRESS Z", 0, 0, 0, 0.75, 0.75)
    Draw.setColor(1, 1, 1, 1)
end

function spell:onCast(user, target)
    user:setAnimation("battle/attack")
    local ux, uy = user:getRelativePos(user.width, user.height / 2 - 10, Game.battle)
    local gx, gy = target:getRelativePos(target.width / 2, target.height / 2, Game.battle)
    local home_x, home_y = target.x, target.y

    -- Как в оригинале: с каждым использованием размен на одну передачу длиннее
    Mod.buster_count = (Mod.buster_count or 0) + 1
    local exchanges = math.min(Mod.buster_count, 3) -- Wiki: каждое применение +1 отбив, максимум 3
    local bg = Game.battle.encounter.bg

    -- Герсон отбивает: розовый прицел, поза удара
    local function gersonHits()
        Game.battle:addChild(GersonFX.Ring(gx, gy, 34, 0.3, {1, 0.4, 0.9}))
        target:setAnimation("bat")
        target:flash()
        Assets.playSound("bump", 1)
        Assets.playSound("rudebuster_swing", 0.6)
        Game.battle:shakeCamera(2)
    end
    -- Сьюзи блокирует белой вспышкой и отбивает топором
    local function susieHits()
        Game.battle:addChild(GersonFX.Ring(ux, uy, 40, 0.25))
        user:setAnimation("battle/attack")
        user:flash()
        Assets.playSound("scytheburst", 0.8)
    end

    -- Окно отбивания: луч ближе этого расстояния до Сьюзи (пикселей)
    local PARRY_WINDOW = 120

    Game.battle.timer:script(function(wait)
        wait(15 / 30)
        if bg then bg:setDim(1) end
        local failed = false
        for _ = 1, exchanges do
            -- Сьюзи -> Герсон: он отбивает
            local done = false
            Assets.playSound("rudebuster_swing", 0.8)
            beam(false, ux, uy, gx, gy, function() gersonHits() done = true end)
            while not done do wait() end
            wait(0.12)

            -- Герсон -> Сьюзи: X или Enter в момент подлёта, иначе урон
            done = false
            local pressed, in_time = false, false
            Assets.playSound("rudebuster_swing", 0.8)
            local b = beam(false, gx, gy, ux, uy, function() done = true end)
            local hint
            while not done do
                if not hint and not pressed and MathUtils.dist(b.x, b.y, ux, uy) <= PARRY_WINDOW + 40 then
                    hint = PressZ(ux + 23, uy - 12) -- на скриншоте x 168-268, y 142-173
                    Game.battle:addChild(hint)
                end
                if hint and pressed then hint:remove() end
                if not pressed and (Input.pressed("confirm") or Input.pressed("cancel")) then
                    pressed = true
                    in_time = MathUtils.dist(b.x, b.y, ux, uy) <= PARRY_WINDOW
                end
                wait()
            end
            if hint then hint:remove() end
            if in_time then
                susieHits()
                wait(0.12)
            else
                failed = true
                break
            end
        end

        if failed then
            GersonStars.add(6) -- Wiki: неудачный отбив всё равно даёт 6 звёзд
            -- Не отбила: луч попадает в Сьюзи, Герсон довольно встаёт обратно
            Assets.playSound("scytheburst", 1)
            Game.battle:hurt(Mod.gersonDamage(user.chara:getHealth()), false, user) -- та же формула, что у атак
            target:setAnimation("idle")
            if bg then bg:setDim(0) end
            wait(0.8)
            user:setAnimation("battle/idle")
            Game.battle:finishAction()
            return
        end

        -- Последний луч (запись 6468f8fe, 5.4-6.9 с): луч врезается в Герсона, он крутится
        -- вихрем (5.7-5.9), потом жонглирует молотом, а над головой по одной зажигаются
        -- звёзды впечатления (6.4, 6.5, 6.6...). Надписи MISS нет.
        local done = false
        Assets.playSound("rudebuster_swing", 0.8)
        beam(false, ux, uy, gx, gy, function() done = true end)
        while not done do wait() end
        target:setAnimation("spin")
        Assets.playSound("rudebuster_hit", 0.8)
        if bg then bg:setDim(0) end
        wait(0.3)
        target:setAnimation("juggle")
        wait(0.3)
        GersonStars.add(8, {stagger = 0.1, hold = 0.6}) -- над головой по одной каждые 0.1 с (6.4, 6.5, 6.6...)
        wait(1.0)
        target:setAnimation("idle")
        user:setAnimation("battle/idle")
        Game.battle:finishAction()
    end)
    return false
end

return spell
