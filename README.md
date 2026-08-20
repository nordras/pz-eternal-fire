# Eternal Fire

A Project Zomboid mod for **Build 42**. Fires you have fuelled never burn out.

Campfires, barbecues and fireplaces stop consuming their fuel, so a fire you have fed keeps burning — your base stays lit and your cooking does not die overnight.

**It is not free fuel.** An empty fire behaves exactly like vanilla: you still have to gather wood, build the fire and light it. The mod only stops the fuel already inside from being spent.

---

## Options

Everything lives under **Sandbox Options → Eternal Fire**:

| Option | Default | Effect |
|---|---|---|
| Campfires never burn out | on | Campfires stop spending fuel |
| Barbecues and fireplaces never burn out | on | Same rule for barbecues and fireplaces you have fuelled |
| Minimum fuel required (hours) | `0` | A fire only becomes eternal past this much fuel. `0` accepts any amount |

Setting a minimum is the interesting knob: at `2`, a handful of twigs still burns away normally and only a properly built fire becomes permanent.

---

## Languages

| Language | Code |
|---|---|
| English | `EN` |
| Português (Brasil) | `PTBR` |
| Português (Portugal) | `PT` |
| Español | `ES` |
| Español (México) | `ES_MX` |
| Español (Chile) | `ES_CL` |

Regional variants are not simple copies: Build 42 ships a complete file set per
locale rather than falling back to the parent language, so each one is worded for
its own region. A barbecue is a *grelhador* in Portugal, an *asador* in Mexico and
a *parrilla* in Chile.

Translations live in `Contents/mods/EternalFire/42/media/lua/shared/Translate/<CODE>/Sandbox.json`.
Pull requests adding a language are welcome; copy the `EN` file and keep the same
seven keys.

---

## Install

**Steam Workshop** — subscribe, then enable *Eternal Fire* in the Mods menu.

**Manually** — copy `Contents/mods/EternalFire` into `%USERPROFILE%/Zomboid/mods/`, then enable it in the Mods menu.

Safe to add to an existing save, and safe to remove: without the mod, fires simply burn down again.

---

## How it works

The interesting part of this mod is that it needs **two different strategies**, because Project Zomboid spends fuel in two different places.

### Campfires — interception

Vanilla burns campfire fuel in exactly one place:

```lua
-- media/lua/server/Camping/SCampfireSystem.lua
function SCampfireSystem:lowerFuelAmount()
    for i=1,self:getLuaObjectCount() do
        local luaObject = self:getLuaObjectByIndex(i)
        if luaObject.isLit then
            luaObject.fuelAmt = math.max(luaObject.fuelAmt - 1, 0)
            luaObject:changeFireLvl()
        end
    end
end
```

That code is Lua, so the mod replaces the method with one that still refreshes the fire level but never spends the fuel. The stored value does not even dip.

### Barbecues and fireplaces — restoration

These burn their fuel inside Java, where Lua cannot reach. There is no way to prevent the spend, so the mod undoes it: once per in-game minute it walks the devices the player has fuelled and puts the fuel back.

Finding those devices without scanning the map is the trick. `ISBBQAddFuel:complete()` is the single path through which the game adds fuel to a barbecue or fireplace, so wrapping it gives the exact moment a device becomes eligible — which is also the mod's precondition. Registered devices are stored in mod data and survive saving.

`IsoBarbecue` and `IsoFireplace` share the same fuel API, so one code path covers both.

### Deliberately out of scope

- **Generators.** The base game already covers this: set `GeneratorFuelConsumption` to `0` in Sandbox Options. Shipping a patch for something vanilla offers would be maintenance debt with no benefit.
- **Ovens and microwaves.** Build 42's `ISOvenUI` and `ISMicrowaveUI` are electrical appliances. They have no fuel to preserve.
- **Torches, candles and batteries.** Possible via the restoration strategy, but making flashlights infinite is a different product decision. If it lands, it will be a separate option, off by default.

---

## Layout

```
EternalFire/
├── workshop.txt                     Steam Workshop metadata (not uploaded)
├── preview.png                      Workshop thumbnail, 256x256 8-bit
└── Contents/                        only this is uploaded
    └── mods/EternalFire/
        ├── common/
        └── 42/
            ├── mod.info
            ├── poster.png
            └── media/
                ├── sandbox-options.txt
                └── lua/
                    ├── shared/
                    │   ├── EternalFireCore.lua        config, registry, lookup
                    │   ├── EternalFireHook.lua        registers devices on fuelling
                    │   └── Translate/<CODE>/Sandbox.json
                    └── server/
                        ├── EternalFireCampfire.lua    strategy A
                        └── EternalFireAppliances.lua  strategy B
```

This repository root doubles as the mod's development folder. Project Zomboid ignores everything outside `Contents/`, so the README, licence and git metadata never reach the Workshop.

---

## Compatibility

Built and tested against **Build 42.20**.

The mod replaces `SCampfireSystem:lowerFuelAmount` and wraps `ISBBQAddFuel:complete`, both of which chain to the original, so other camping mods should coexist unless they replace the same two functions outright.

Tested in singleplayer. Multiplayer should work but has not been verified.

---

## Licence

MIT — see [LICENSE](LICENSE).

Note that MIT lets anyone reuse the code, including re-uploading to the Workshop. If you would rather keep redistribution rights, swap it for a more restrictive licence before the repository gets any attention.
