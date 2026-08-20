-- Eternal Fire :: register barbecues and fireplaces as they are fuelled.
--
-- Vanilla routes every "add fuel to a barbecue or fireplace" through
-- ISBBQAddFuel:complete(). Wrapping it gives us the exact moment a device
-- gains fuel, which is precisely when it becomes eligible for this mod.

require "TimedActions/ISBBQAddFuel"
require "EternalFireCore"

if not ISBBQAddFuel or not ISBBQAddFuel.complete then
    print("[EternalFire] ISBBQAddFuel:complete nao encontrado - aparelhos nao serao registrados.")
    return
end

local vanillaComplete = ISBBQAddFuel.complete

function ISBBQAddFuel:complete()
    local result = vanillaComplete(self)

    -- Register after the vanilla call so the fuel we record includes this load.
    if EternalFire.AppliancesEnabled() and self.fireplace then
        EternalFire.Register(self.fireplace)
    end

    return result
end
