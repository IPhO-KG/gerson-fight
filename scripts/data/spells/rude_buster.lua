-- Rude Buster против Герсона, как в оригинале: Герсон отбивает луч молотом обратно,
-- Сьюзи отбивает его топором, луч ходит туда-сюда, а в конце Герсон уходит вихрем.
-- Если пропустить обратный луч, урон получает Сьюзи.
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

-- A caught beam stays on the hammer. Kristal's normal hit would burst across
-- the whole pose before the return swing.
local HammerBeam, beam_super = Class(RudeBusterBeam)

function HammerBeam:update()
    if MathUtils.dist(self.x, self.y, self.target_x, self.target_y) <= 40 then
        self.caught = true
        self:remove()
        return
    end
    beam_super.update(self)
end

local function beam(beam_type, from_x, from_y, to_x, to_y, after)
    local b = beam_type(false, from_x, from_y, to_x, to_y, after)
    b.layer = BATTLE_LAYERS["above_ui"]
    Game.battle:addChild(b)
    return b
end

-- The visible prompt is also the input window. A tap before it opens leaves
-- the next tap available, and held menu keys never count as new swings.
local PressZ = Class(Object)
local PROMPT_TEXT = "Z / RETURN"
local PROMPT_DISTANCE = 200

function PressZ:init(x, y, incoming)
    Object.init(self, x + 22, y - 22)
    self.beam = incoming
    self.target_x, self.target_y = x, y
    self.font = Assets.getFont("main")
    self.layer = BATTLE_LAYERS["top"]
    self.visible = false
end

function PressZ:inReach()
    return self.beam.final_bolt_set or MathUtils.dist(self.beam.x, self.beam.y, self.target_x, self.target_y) <= PROMPT_DISTANCE
end

function PressZ:press()
    if self:inReach() then
        self.accepted = true
        self.visible = false
    end
end

function PressZ:update()
    self.visible = not self.accepted and self:inReach()
    Object.update(self)
end

function PressZ:draw()
    local width = self.font:getWidth(PROMPT_TEXT) * 0.7
    Draw.setColor(0.22, 0.12, 0.14, 0.95)
    love.graphics.rectangle("fill", -4, -2, width + 8, 25)
    Draw.setColor(1, 0.65, 0.65, 1)
    love.graphics.setFont(self.font)
    love.graphics.print(PROMPT_TEXT, 0, 0, 0, 0.7, 0.7)
    Draw.setColor(1, 1, 1, 1)
end

function spell:onCast(user, target)
    user:setAnimation("battle/rude_buster")
    local ux, uy = user:getRelativePos(user.width, user.height / 2 - 10, Game.battle)
    local face_x, face_y = target:getRelativePos(-24, 15, Game.battle)
    local gx, gy = target:getRelativePos(25, 19, Game.battle)
    Mod.buster_count = (Mod.buster_count or 0) + 1
    local exchanges = math.min(Mod.buster_count, 3)
    local bg = Game.battle.encounter.bg

    -- Сьюзи блокирует белой вспышкой и отбивает топором
    local function susieHits()
        Game.battle:addChild(GersonFX.Ring(ux, uy, 40, 0.25))
        user:setAnimation("battle/attack")
        user:flash()
        Assets.playSound("scytheburst", 0.8)
    end

    Game.battle.timer:script(function(wait)
        wait(15 / 30)
        if bg then bg:setDim(1) end
        local failed = false
        for _ = 1, exchanges do
            Assets.playSound("rudebuster_swing", 0.8)
            local outbound = beam(HammerBeam, ux, uy, face_x, face_y)
            while not outbound.caught and MathUtils.dist(outbound.x, outbound.y, face_x, face_y) > 235 do wait() end
            target:setAnimation("buster_ready")
            while not outbound.caught do wait() end
            target:setAnimation("buster_catch")
            Assets.playSound("bump", 0.8)
            Game.battle:shakeCamera(2, 1)
            Game.battle:addChild(GersonFX.Ring(face_x + 20, face_y - 12, 22, 0.15, {1, 0.72, 0.88}, 2))
            -- The crescent compresses against the face of the hammer while he braces it.
            local charge = Sprite("effects/gerson/buster_charge", -24, 15)
            charge:setOrigin(0.5, 0.5)
            charge:setScale(0.24, 0.48)
            charge.rotation = -0.30
            charge:play(1 / 15, true)
            charge.layer = 2
            target:addChild(charge)
            wait(12 / 30)
            charge:remove()

            local done = false
            target:setAnimation("buster_return")
            Assets.playSound("rudebuster_swing", 0.8)
            local incoming = beam(RudeBusterBeam, face_x, face_y, ux, uy, function() done = true end)
            incoming.physics.speed = 20
            incoming.physics.friction = -0.4
            local hint = PressZ(ux, uy, incoming)
            Game.battle:addChild(hint)
            Game.battle.buster_parry = hint
            while not done do wait() end
            -- The axe can still catch the beam during its first impact frames.
            if not hint.accepted then wait(0.11) end
            Game.battle.buster_parry = nil
            hint:remove()
            if hint.accepted then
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

        -- The last crescent flies through the spin and off the right edge.
        Assets.playSound("rudebuster_swing", 0.8)
        local exit_x = SCREEN_WIDTH * 3
        local exit_y = uy + (gy - uy) * (exit_x - ux) / (gx - ux)
        local last = beam(RudeBusterBeam, ux, uy, exit_x, exit_y)
        last.rotation = MathUtils.angle(ux, uy, gx, gy)
        while last.x < gx - 48 do wait() end
        target:setAnimation("buster_spin")
        Assets.playSound("rudebuster_hit", 0.8)
        if bg then bg:setDim(0) end
        wait(10 / 30)
        last:remove()
        target:setAnimation("buster_twirl")
        wait(0.48)
        GersonStars.add(8, {stagger = 0.1, hold = 0.6})
        wait(0.42)
        target:setAnimation("buster_rest")
        wait(0.52)
        target:setAnimation("idle")
        user:setAnimation("battle/idle")
        Game.battle:finishAction()
    end)
    return false
end

return spell
