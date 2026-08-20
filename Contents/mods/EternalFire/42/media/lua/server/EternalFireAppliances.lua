-- Eternal Fire :: barbecues and fireplaces.
--
-- Strategy B - restoration.
--
-- Unlike campfires, these burn their fuel inside Java, where Lua cannot reach.
-- So instead of preventing the spend, we undo it: once per in-game minute we
-- walk the devices the player has fuelled and put the fuel back.
--
-- The visible difference from campfires is that the value can dip briefly
-- between ticks. The rule is identical: a device holding fuel never runs out,
-- an empty one behaves exactly like vanilla.

if isClient() then return end

require "EternalFireCore"

local function fuelCap()
    -- getCampingFuelMax lives in the vanilla camping files; fall back to the
    -- documented default of 8 hours if it is somehow unavailable.
    if getCampingFuelMax then return getCampingFuelMax() end
    return 8 * 60
end

local function restoreAppliances()
    if not EternalFire.AppliancesEnabled() then return end

    local registry = EternalFire.GetRegistry()
    local stale = {}

    for key, entry in pairs(registry.entries) do
        local appliance = EternalFire.FindApplianceAt(entry.x, entry.y, entry.z)

        if not appliance then
            -- Destroyed, picked up, or in an unloaded chunk. Only forget it if
            -- the square is actually loaded, so distant devices are not lost.
            if getCell() and getCell():getGridSquare(entry.x, entry.y, entry.z) then
                table.insert(stale, key)
            end
        else
            local fuel = appliance:getFuelAmount()

            if not appliance:isLit() then
                -- Not burning: track the level but never restore, so putting a
                -- fire out keeps working as the player expects.
                entry.lastFuel = fuel

            elseif fuel > entry.lastFuel then
                -- Player added more fuel; raise our reference point.
                entry.lastFuel = math.min(fuel, fuelCap())

            elseif fuel < entry.lastFuel and EternalFire.QualifiesForEternalFuel(fuel) then
                appliance:setFuelAmount(entry.lastFuel)
                appliance:sendObjectChange(IsoObjectChange.STATE)

            else
                -- Empty or below the threshold: leave vanilla alone.
                entry.lastFuel = fuel
            end
        end
    end

    for i = 1, #stale do
        EternalFire.Forget(stale[i])
    end
end

Events.EveryOneMinute.Add(restoreAppliances)

print("[EternalFire] barbecues and fireplaces: fuel restoration active")
