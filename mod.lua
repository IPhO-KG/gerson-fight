-- Gerson Fight: неофициальный фанатский бой для движка Kristal.
-- DELTARUNE и его персонажи принадлежат Toby Fox.

function Mod:init()
    Mod.logger = Logger("Gerson Fight", ConsoleFormats.GREEN)
    Mod.logger:info("Loaded " .. self.info.name .. "!")
end

function Mod:postUpdate()
    if self.return_to_menu and not Game.battle then
        self.return_to_menu = false
        Kristal.returnToMenu()
    end
end
