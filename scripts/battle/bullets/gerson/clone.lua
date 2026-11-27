-- Клон Герсона: падает сверху в длинную арену и бьёт молотом в пол.
-- Опасен во время падения и удара, потом гаснет.
local Clone, super = Class(Bullet)

-- start_y: откуда падает (по умолчанию высоко над ареной); half_width: половина ширины удара
function Clone:init(x, floor_y, start_y, half_width)
    super.init(self, x, start_y or (floor_y - 320))
    self:setSprite("bullets/gerson/clone_fall", 1 / 15, true)
    self:setScale(2)
    self:setOrigin(0.5, 1) -- низ спрайта = точка удара

    self.floor_y = floor_y
    self.landed = false
    self.fade = nil

    -- Бьёт нижняя часть: молот и тело
    local hw = (half_width or 28) / 2 -- в локальных координатах (масштаб 2)
    self.collider = Hitbox(self, self.width / 2 - hw, self.height - 40, hw * 2, 40)
    self.remove_offscreen = false
    self.destroy_on_hit = false
end

function Clone:isActive() return self.fade == nil end
function Clone:canGraze() return self:isActive() and super.canGraze(self) end
function Clone:onCollide(soul) if self:isActive() then super.onCollide(self, soul) end end

function Clone:update()
    if not self.landed then
        self.y = self.y + 24 * DTMULT
        if self.y >= self.floor_y then
            self.y = self.floor_y
            self.landed = true
            self:setSprite("bullets/gerson/clone_land", 1 / 20, false)
            Assets.playSound("impact", 0.6)
            Game.battle:shakeCamera(3)
            self.wave.timer:after(0.25, function() self.fade = 0.25 end)
        end
    elseif self.fade then
        self.fade = self.fade - DT
        self.alpha = math.max(0, self.fade / 0.25)
        if self.fade <= 0 then self:remove() return end
    end
    super.update(self)
end

return Clone
