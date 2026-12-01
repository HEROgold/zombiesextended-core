-- Voidcraft (S6X) makes ores from void recipes. VoidBlock removes ore from the
-- map, so gold and vibranium ore would be unobtainable. This adds one
-- voidcrafting recipe per ore in the "exalted" category, which voidworks-top
-- (Exalted Voidworks) and voidworks-nuke can craft.
--
-- Runs from data-updates.lua. Voidcraft builds its flux and coherence variants
-- at the end of its own data.lua, so this file builds them itself.

local function add_void_ore(ore, bad_product, order, cost, tint)
  local recipe = VOIDCRAFT.voidcraft_recipe(
    {
      prefix = "__zombiesextended-core__",
      subgroup = "voidcraft-resource",
      exalted = true,
      prod = true,
    },
    { ore, "stone", bad_product },
    order,
    cost,
    "s6x-voidworks-top",
    tint
  )
  data:extend({ recipe })

  if recipe.vc_fluxize then
    local flx = VOIDCRAFT.fluxize(recipe)
    if not data.raw.recipe[flx.name] then data:extend({ flx }) end
  end
  if recipe.vc_coherize then
    local coh = VOIDCRAFT.coherize(recipe)
    if not data.raw.recipe[coh.name] then data:extend({ coh }) end
  end
end

-- Costs follow Voidcraft's tungsten ore: advanced_resource = 6.
add_void_ore("gold-ore", "copper-ore", "vbz-a", 6, { 0.95, 0.78, 0.2 })
add_void_ore("vibranium-ore", "iron-ore", "vbz-b", 12, { 0.1, 0.3, 0.8 })
