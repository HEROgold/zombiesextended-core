local ze = require("__zombiesextended-core__.lib")

-- Complex Processing Unit

local subgroup = "intermediate-product"

if settings.startup["zombies-use-seperate-tab"].value == true then
  subgroup  = "ds-intermediates"
end

data:extend({
  {
    type = "item",
    name = "complex-processing-unit",
    icon = "__zombiesextended-core__/graphics/icons/complex-processing-unit.png",
    icon_size = 64,
    subgroup = subgroup,
    order = "h1[complex-processing-unit]",
    stack_size = 200
  },
  {
    type = "recipe",
    name = "complex-processing-unit",
    enabled = false,
    energy_required = 20,
    ingredients =
    {
      {type = "item", name = "processing-unit", amount = 1},
      {type = "item", name = "advanced-circuit", amount = 2},
      {type = "item", name = "gold-plate", amount = 1},
    },
    results = ze.result("complex-processing-unit"),
    allow_productivity = true
  },
  {
    type = "technology",
    name = "complex-processing-unit",
    icon_size = 128,
    icon = "__zombiesextended-core__/graphics/technology/complex-processing-unit.png",
    effects = {
      {
        type = "unlock-recipe",
        recipe = "complex-processing-unit"
      }
    },
    unit =
    {
      count = 600,
      ingredients = {
        {"automation-science-pack",1},
        {"logistic-science-pack",1},
        {"chemical-science-pack",1}
      },
      time = 30
    },
    prerequisites = {"processing-unit"},
    order = "a-b-c"
  }
})

