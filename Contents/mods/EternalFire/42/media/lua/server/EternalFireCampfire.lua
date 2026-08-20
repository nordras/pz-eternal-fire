-- Eternal Fire :: campfires.
--
-- Strategy A - interception.
--
-- Vanilla spends campfire fuel in exactly one place: SCampfireSystem:lowerFuelAmount(),
-- called once per in-game minute, subtracting 1 from fuelAmt (measured in minutes).
-- Because that code is Lua, we can simply replace it, which means the fuel value
-- never even dips. No polling, no oscillation.

if isClient() then return end

require "Camping/SCampfireSystem"
require "EternalFireCore"

-- Fail loudly rather than silently doing nothing if the vanilla API moves.
if not SCampfireSystem or not SCampfireSystem.lowerFuelAmount then
    print("[EternalFire] SCampfireSystem:lowerFuelAmount nao encontrado - fogueiras nao afetadas.")
    return
end

local vanillaLowerFuelAmount = SCampfireSystem.lowerFuelAmount

function SCampfireSystem:lowerFuelAmount()
    if not EternalFire.CampfiresEnabled() then
        return vanillaLowerFuelAmount(self)
    end

    for i = 1, self:getLuaObjectCount() do
        local campfire = self:getLuaObjectByIndex(i)

        if campfire.isLit then
            if EternalFire.QualifiesForEternalFuel(campfire.fuelAmt) then
                -- Keep the fuel, but still let the fire re-evaluate its level so
                -- lighting, sprite and cooking stay consistent with vanilla.
                campfire:changeFireLvl()
            else
                -- Empty, or below the configured threshold: burn down normally.
                campfire.fuelAmt = math.max(campfire.fuelAmt - 1, 0)
                campfire:changeFireLvl()
            end
        end
    end
end

print("[EternalFire] fogueiras: patch aplicado em SCampfireSystem:lowerFuelAmount")
