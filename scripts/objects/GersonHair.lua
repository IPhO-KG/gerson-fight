-- Волосы-лента Герсона в покое. Снято с оригинала по кадрам (запись 11.6-15.5 с, 30 кадров/с):
--  * тело играет ячейки 137-150 листа подряд, по 0.1 с на кадр (цикл 1.4 с), голова в них
--    поднимается и опускается на 4 пикселя;
--  * лента играет СВОИ 5 кадров (ячейки 132-136) по 1/6 с независимо от тела (цикл 0.83 с)
--    и держится за голову: сдвиг ленты по y = y глаза в текущем кадре тела - 12.
-- Объект — дочерний спрайт тела (ActorSprite), поэтому смещения и покачивание Герсона
-- применяются к нему автоматически.
local GersonHair, super = Class(Sprite)

-- y глаза Герсона в кадрах тела idle_body_1..14 (ячейки 137-150)
local EYE_Y = {10, 9, 8, 8, 9, 11, 12, 10, 9, 8, 8, 9, 11, 12}

function GersonHair:init()
    super.init(self, "enemies/gerson/idle_hair", 0, 0)
    self:play(1 / 6, true)
    -- Начало ячейки ленты относительно начала кадра тела (в пикселях спрайта).
    -- По x лента в оригинале на 3.5 пикселя правее, чем в склейке листа.
    self.base_x, self.base_y = -12 + 3.5, -22
end

function GersonHair:update()
    super.update(self)
    local body = self.parent
    local hit = body and body.anim == "finale_hit"
    local on = body and (body.anim == "idle" or hit)
    self.visible = on and true or false
    if on then
        local eye = hit and 13 or EYE_Y[body.frame or 1] or 12
        self.x = self.base_x
        self.y = self.base_y + (eye - 12)
    end
end

return GersonHair
