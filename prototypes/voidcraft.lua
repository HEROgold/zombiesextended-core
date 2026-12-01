-- Voidcraft (S6X) support for the zombies metals and circuit.
--
-- Voidcraft treats iron and copper three ways. This file gives gold and vibranium the same:
--   * voidcrafting recipes that make the ore and the plate from void,
--   * inverse recipes that turn the ore and plate back into void flux,
--   * a prismite flux smelt that turns ore into plate.
-- It also adds a recipe that turns voidtronic circuits into a complex processing unit, the way
-- Voidcraft's s6x-voidtronic-processing-randomize makes a processing unit.
--
-- Runs from data-updates.lua. Voidcraft builds its flux and coherence variants at the end of its
-- own data.lua, so this file builds them itself.

local ICON_PREFIX = "__zombiesextended-core__"
local ICONS = ICON_PREFIX .. "/graphics/icons/"

-- Ore costs follow Voidcraft's tungsten ore (advanced_resource = 6). Vibranium takes 20 ore per
-- plate against gold's 5, so it costs twice as much per ore.
local GOLD_ORE_COST = 6
local VIBRANIUM_ORE_COST = 12
-- A plate costs what its ore costs, plus Voidcraft's smelting charge (vcc.increase.smelting).
local SMELTING_CHARGE = 2
local GOLD_ORE_PER_PLATE = 5
local VIBRANIUM_ORE_PER_PLATE = 20

local GOLD_TINT = { 0.95, 0.78, 0.2 }
local VIBRANIUM_TINT = { 0.1, 0.3, 0.8 }

local function add_with_variants(recipe)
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

-- Voidcrafting: void -> ore or plate, crafted in the exalted category, unlocked with the Exalted
-- Voidworks like the machine itself.
local function add_void_recipe(subgroup, products, order, cost, tint)
  add_with_variants(VOIDCRAFT.voidcraft_recipe(
    { prefix = ICON_PREFIX, subgroup = subgroup, exalted = true, prod = true },
    products,
    order,
    cost,
    "s6x-voidworks-top",
    tint
  ))
end

add_void_recipe("voidcraft-resource", { "gold-ore", "stone", "copper-ore" }, "vbz-a", GOLD_ORE_COST, GOLD_TINT)
add_void_recipe("voidcraft-resource", { "vibranium-ore", "stone", "iron-ore" }, "vbz-b", VIBRANIUM_ORE_COST, VIBRANIUM_TINT)

add_void_recipe("voidcraft-industrial", { "gold-plate", "gold-ore", "coal" }, "vcab-gz-a",
  GOLD_ORE_PER_PLATE * GOLD_ORE_COST + SMELTING_CHARGE, GOLD_TINT)
add_void_recipe("voidcraft-industrial", { "vibranium-plate", "vibranium-ore", "coal" }, "vcab-gz-b",
  VIBRANIUM_ORE_PER_PLATE * VIBRANIUM_ORE_COST + SMELTING_CHARGE, VIBRANIUM_TINT)

-- Inverse: item -> void flux. Mirrors inverse_recipe in Voidcraft's inverse.lua, which is local
-- to that file.
local unique_names = settings.startup["s6x-vc-unique-recipe-names"].value

local function inverse_recipe(item, order, tech, tint)
  local name = "s6xvcinv-" .. item
  local loc = { "recipe-name.s6x-inverse-voidcraft" }
  if unique_names then
    loc = { "recipe-name.s6x-unique-inverse-voidcraft", { "item-name." .. item } }
  end

  table.insert(data.raw.technology[tech].effects, { type = "unlock-recipe", recipe = name })
  table.insert(data.raw.technology["s6x-void-flux-productivity"].effects,
    { type = "change-recipe-productivity", recipe = name, change = 0.1 })

  data:extend({
    {
      type = "recipe",
      name = name,
      localised_name = loc,
      energy_required = 1,
      enabled = false,
      categories = { "voidcrafting-inverse" },
      icons = {
        { icon = "__Voidcraft__/graphics/icons/fluid/void-flux.png", icon_size = 64 },
        { icon = ICONS .. item .. ".png", icon_size = 64, scale = 0.25, shift = { -8, -8 } },
      },
      subgroup = "voidcrafting-inverse",
      order = order,
      ingredients = { { type = "item", name = item, amount = 1 } },
      main_product = "void-flux",
      results = { { type = "fluid", name = "void-flux", amount = 1 * 10 + 10, fluidbox_index = 1 } },
      is_inverse_vc = true,
      show_amount_in_title = false,
      allow_decomposition = false,
      auto_recycle = false,
      allow_productivity = true,
      allow_quality = false,
      always_show_made_in = true,
      hide_from_player_crafting = true,
      hide_from_signal_gui = VOIDCRAFT.hide_from_signal_gui,
      crafting_machine_tint = {
        primary = { r = (tint[1] + 0.75) / 2, g = (tint[2] + 0.125) / 2, b = (tint[3] + 0.78) / 2, a = 1 },
        secondary = { r = tint[1], g = tint[2] * 0.96, b = tint[3], a = 1 },
        tertiary = { r = 1.0, g = 0.25, b = 0.85, a = 1.0 },
      },
    },
  })
end

inverse_recipe("gold-ore", "vxa-fa", "s6x-inverse-voidcraft", GOLD_TINT)
inverse_recipe("vibranium-ore", "vxa-fb", "s6x-inverse-voidcraft", VIBRANIUM_TINT)
inverse_recipe("gold-plate", "vxb-ga", "s6x-inverse-voidcraft-adv", GOLD_TINT)
inverse_recipe("vibranium-plate", "vxb-gb", "s6x-inverse-voidcraft-adv", VIBRANIUM_TINT)

-- Prismite flux smelt: ore -> plate. Same ore per plate as the furnace, so the cost matches
-- smelting. Gold uses 1 prismite like iron and copper; vibranium uses 2 like steel.
if VOIDCRAFT.prism_flux_smelt and data.raw.technology["s6x-prism-catalyze"] then
  local function add_smelt(ore, prismite, input, plate, output, tint, order)
    data:extend({
      VOIDCRAFT.prism_flux_smelt(ore, prismite, input, plate, output, tint, tint, order, ICON_PREFIX),
    })
    table.insert(data.raw.technology["s6x-prism-catalyze"].effects,
      { type = "unlock-recipe", recipe = "s6xvc-smelt-" .. plate })
  end
  add_smelt("gold-ore", 1, 15, "gold-plate", 15 / GOLD_ORE_PER_PLATE, GOLD_TINT, "d")
  add_smelt("vibranium-ore", 2, 20, "vibranium-plate", 20 / VIBRANIUM_ORE_PER_PLATE, VIBRANIUM_TINT, "e")
end

-- Complex processing unit from voidtronic circuits. Follows s6x-voidtronic-processing-randomize:
-- a ratio of voidtronic circuits in, a chance of the product and leftovers out. The unit needs a
-- processing unit, two advanced circuits and gold plate, so it takes twice the circuits.
local circuits = (tonumber(settings.startup["s6x-voidtronics-ratio"].value) or 24) * 2

local function chance(name, from, to, amount)
  return {
    type = "item", name = name, amount = amount or 1,
    shared_probability = { min = from, max = to },
    show_details_in_recipe_tooltip = false,
  }
end

data:extend({
  {
    type = "recipe",
    name = "ze-voidtronic-complex-randomize",
    energy_required = 20,
    enabled = false,
    categories = VOIDCRAFT.voidtronics_categories,
    subgroup = data.raw.recipe["s6x-voidtronic-processing-randomize"].subgroup,
    order = "va-d",
    always_show_made_in = false,
    allow_decomposition = false,
    auto_recycle = false,
    allow_productivity = true,
    allow_quality = true,
    hide_from_signal_gui = false,
    icons = {
      { icon = ICONS .. "complex-processing-unit.png", icon_size = 64 },
      {
        icon = "__Voidcraft__/graphics/icons/voidtronic-circuit.png",
        icon_size = 64,
        scale = 0.25,
        shift = { -8, -8 },
      },
    },
    main_product = "complex-processing-unit",
    ingredients = { { type = "item", name = "voidtronic-circuit", amount = circuits } },
    results = {
      chance("complex-processing-unit", 0.0, 0.85),
      chance("processing-unit", 0.85, 0.87),
      chance("advanced-circuit", 0.87, 0.89, 2),
      chance("gold-plate", 0.89, 0.91),
      chance("electronic-circuit", 0.91, 0.95, 20),
      chance("sulfur", 0.95, 0.97, 2),
      chance("plastic-bar", 0.97, 0.98, 4),
      chance("void-crystal", 0.98, 1.0),
    },
  },
})

table.insert(data.raw.technology["complex-processing-unit"].effects,
  { type = "unlock-recipe", recipe = "ze-voidtronic-complex-randomize" })
