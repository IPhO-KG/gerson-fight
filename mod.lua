-- Gerson Simulation: неофициальный фанатский бой для движка Kristal.
-- DELTARUNE и его персонажи принадлежат Toby Fox.

local keyboard_alternatives = {
    up = {"up", "w"}, down = {"down", "s"},
    left = {"left", "a"}, right = {"right", "d"},
    confirm = {"z"}, cancel = {"x"},
}

function Mod:init()
    Mod.logger = Logger("gerson_fight", ConsoleFormats.GREEN)
    Mod.logger:info("Loaded " .. self.info.name .. "!")

    -- Kristal removes project hooks on unload, leaving global bindings intact.
    Utils.hook(Input, "getBoundKeys", function(original, action, gamepad)
        local bindings = original(action, gamepad)
        local alternatives = keyboard_alternatives[action]
        if gamepad or not alternatives then return bindings end

        local result = TableUtils.copy(bindings or {})
        for _, key in ipairs(alternatives) do
            if not TableUtils.contains(result, key) then
                table.insert(result, key)
            end
        end
        return result
    end)
end

function Mod:postUpdate()
    if self.return_to_menu and not Game.battle then
        self.return_to_menu = false
        Kristal.returnToMenu()
    end
end
