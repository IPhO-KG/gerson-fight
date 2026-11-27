-- Ход 5. Герсон отбивает панцирь молотом, как в пинг-понге: появляется в вихре
-- то с одной, то с другой стороны арены, панцирь оставляет хвост из звёзд.
-- Финал: Герсон прыгает, крутится и бьёт в пол, звёзды взлетают фонтаном и падают.
local ShellPingPong, super = Class(Wave)

function ShellPingPong:init()
    super.init(self)
    self.time = 13
    self:setArenaSize(142, 142)
end

-- Точки, откуда Герсон отбивает панцирь (относительно центра арены).
-- Чередуются стороны, чтобы панцирь пересекал арену.
local POINTS = {
    {170, -10}, {-165, 25}, {135, 105}, {-150, -95}, {160, -100},
    {-170, 95}, {175, 35}, {-160, -40}, {120, -115}, {-130, 120},
}

function ShellPingPong:showBatter(x, y, hit_time)
    -- Герсон появляется в вихре, отбивает и исчезает
    local facing = x < Game.battle.arena:getCenter() and -1 or 1
    local d = GersonFX.Double("enemies/gerson/spin", x + 30 * facing, y + 45, 1 / 20)
    d.scale_x = 2 * facing
    d.alpha = 0
    self:spawnObject(d)
    self.timer:tween(0.12, d, {alpha = 1})
    self.timer:after(math.max(0, hit_time - 0.2), function()
        d:setSprite("enemies/gerson/bat")
        d:play(1 / 30, false)
    end)
    self.timer:after(hit_time + 0.25, function()
        d:setSprite("enemies/gerson/spin")
        d:play(1 / 20, true)
        d:fadeOutAndRemove(0.15)
    end)
end

function ShellPingPong:onStart()
    local gerson = self:getAttackers()[1]
    local diff = gerson and gerson.difficulty or 1
    local cx, cy = Game.battle.arena:getCenter()

    GersonFX.spinArena(self, -math.pi / 2, 0, 0.3)
    GersonFX.hideGerson(self, gerson)

    local start = {cx + 190, cy - 30}
    local shell = self:spawnBullet("gerson/pingshell", start[1], start[2])
    shell.alpha = 0

    self.timer:script(function(wait)
        wait(0.4)
        shell.alpha = 1
        self:showBatter(start[1], start[2], 0.2)
        wait(0.2)
        local time = 0.8 / diff
        for i, p in ipairs(POINTS) do
            local x, y = cx + p[1], cy + p[2]
            Assets.playSound("bump", 0.7)
            shell:launch(x, y, time)
            self:showBatter(x, y, time)
            wait(time)
            time = math.max(0.5 / diff, time - 0.03)
        end

        -- Финал: панцирь улетает вверх, Герсон падает в центр арены с ударом
        shell:launch(cx, cy - 230, 0.4)
        wait(0.45)
        shell:remove()

        local arena = Game.battle.arena
        local slam = GersonFX.Double("bullets/gerson/crescent", cx, cy - 210)
        slam:setOrigin(0.5, 0.5)
        self:spawnObject(slam)
        Assets.playSound("jump", 0.8)
        self.timer:during(0.45, function() slam.rotation = slam.rotation + 0.6 * DTMULT end)
        self.timer:tween(0.45, slam, {y = arena:getBottom() - 40}, "in-quad")
        wait(0.45)
        slam:remove()
        Assets.playSound("impact", 1)
        Game.battle:shakeCamera(5)
        GersonFX.impact(self, cx - 40, arena:getBottom())
        GersonFX.impact(self, cx + 40, arena:getBottom())

        -- Звёздный фонтан
        for _ = 1, 34 do
            self:spawnBullet("gerson/star", cx + MathUtils.random(-20, 20), arena:getBottom() - 10,
                MathUtils.random(-3.2, 3.2), MathUtils.random(-11, -6.5), 3)
        end
    end)
end

function ShellPingPong:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return ShellPingPong
