-- Фон боя: библиотека Герсона, восстановленная из кадров оригинального боя
-- (медиана по многим кадрам убрала персонажей и снаряды). Цвет меняется от хода
-- к ходу, как в оригинале; во время размена Rude Buster фон темнеет (setDim).
local GersonBackground, super = Class(BattleBackground)

-- Вариант фона по ходам (assets/sprites/backgrounds/gerson/*.png)
local TURN_PALETTE = {
    "green", "green", "indigo", "teal", "night", "night", "sunset",
    "violet", "purple", "purple", "purple", "green", "green", "green",
}

function GersonBackground:init()
    super.init(self)
    self.current = "green"
    self.previous = nil
    self.fade = 1      -- 0..1: насколько уже проявился текущий вариант
    self.dim = 0
    self.dim_target = 0
end

function GersonBackground:setDim(amount)
    self.dim_target = amount
end

function GersonBackground:update()
    super.update(self)
    local gerson = Game.battle and Game.battle.enemies[1]
    local turn = MathUtils.clamp(self.next_turn or (gerson and gerson.turn) or 1, 1, #TURN_PALETTE)
    local wanted = TURN_PALETTE[turn]
    if wanted ~= self.current then
        self.previous, self.current, self.fade = self.current, wanted, 0
    end
    self.fade = math.min(1, self.fade + DT * 1.5)
    self.dim = self.dim + (self.dim_target - self.dim) * math.min(1, 6 * DT)
end

function GersonBackground:draw()
    Draw.setColor(0, 0, 0, self.alpha)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)

    if self.previous and self.fade < 1 then
        Draw.setColor(1, 1, 1, self.alpha)
        Draw.draw(Assets.getTexture("backgrounds/gerson/" .. self.previous), 0, 0)
    end
    Draw.setColor(1, 1, 1, self.alpha * self.fade)
    Draw.draw(Assets.getTexture("backgrounds/gerson/" .. self.current), 0, 0)

    -- Фиолетовое затемнение на время размена Rude Buster
    if self.dim > 0.01 then
        Draw.setColor(0.12, 0.02, 0.2, self.alpha * self.dim * 0.65)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
    Draw.setColor(1, 1, 1, 1)
end

return GersonBackground
