-- Eternal Fire :: shared configuration, registry and object lookup.
--
-- Two very different strategies are needed, because the game consumes fuel in
-- two different places:
--
--   Campfires    fuel is spent in Lua, so we replace the method that spends it.
--   BBQ/Fireplace fuel is spent in Java, out of reach, so we top it back up.
--
-- This file holds what both strategies share.

EternalFire = EternalFire or {}

EternalFire.MODDATA_KEY = "EternalFireAppliances"

-- ------------------------------------------------------------------ config ----

local function sandbox()
    return SandboxVars and SandboxVars.EternalFire
end

function EternalFire.CampfiresEnabled()
    local sv = sandbox()
    return sv ~= nil and sv.Campfires
end

function EternalFire.AppliancesEnabled()
    local sv = sandbox()
    return sv ~= nil and sv.Barbecues
end

-- fuelAmt is stored in minutes everywhere; the option is expressed in hours.
function EternalFire.MinimumFuel()
    local sv = sandbox()
    if not sv or not sv.MinFuelHours then return 0 end
    return sv.MinFuelHours * 60
end

-- A device qualifies only while it actually holds fuel. This is the whole rule
-- of the mod: we never create fuel, we only stop it from being spent.
function EternalFire.QualifiesForEternalFuel(fuelAmount)
    return fuelAmount > 0 and fuelAmount >= EternalFire.MinimumFuel()
end

-- ---------------------------------------------------------------- registry ----

-- Appliances are Java objects with no enumerable Lua system, so we remember
-- the ones the player has fuelled. Registering exactly when fuel is added is
-- not a shortcut: having fuel applied is the mod's precondition anyway.

function EternalFire.GetRegistry()
    local data = ModData.getOrCreate(EternalFire.MODDATA_KEY)
    if not data.entries then data.entries = {} end
    return data
end

local function keyFor(x, y, z)
    return tostring(x) .. "," .. tostring(y) .. "," .. tostring(z)
end

EternalFire.KeyFor = keyFor

function EternalFire.Register(object)
    if not object then return end

    local square = object:getSquare()
    if not square then return end

    local x, y, z = square:getX(), square:getY(), square:getZ()
    local registry = EternalFire.GetRegistry()

    registry.entries[keyFor(x, y, z)] = {
        x = x, y = y, z = z,
        lastFuel = object:getFuelAmount(),
    }
end

function EternalFire.Forget(key)
    local registry = EternalFire.GetRegistry()
    registry.entries[key] = nil
end

-- ------------------------------------------------------------------ lookup ----

-- Barbecues and fireplaces share the same fuel API, so both are handled here.
function EternalFire.FindApplianceAt(x, y, z)
    local cell = getCell()
    if not cell then return nil end

    local square = cell:getGridSquare(x, y, z)
    if not square then return nil end

    local objects = square:getObjects()
    for i = 0, objects:size() - 1 do
        local object = objects:get(i)
        if object and (instanceof(object, "IsoBarbecue") or instanceof(object, "IsoFireplace")) then
            return object
        end
    end

    return nil
end
