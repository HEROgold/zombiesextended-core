local ze = require("__zombiesextended-core__.lib")
local subgroup = "intermediate-product"

if settings.startup["zombies-use-seperate-tab"].value == true then
  subgroup  = "ds-raw-resource"
end


data:extend(
{
  {
    type = "recipe",
    name = "plutonium",
    enabled = false,
    energy_required = 240,
    icon = "__zombiesextended-core__/graphics/icons/kovarex-enrichment-process.png",
    icon_size = 64,
    ingredients =
    {
        {type = "item", name = "plutonium", amount = 80},
        {type = "item", name = "uranium-235", amount = 5}
    },
    results = 
    {
      { type="item", name = "uranium-235", amount = 2 },
      { type="item", name = "plutonium", amount = 81 },
    },    
    order = "r[uranium-processing]-d[plutonium-enrichment]",    
    subgroup = subgroup,
    categories = {"centrifuging"},
    allow_productivity = true
  },
  {
    type = "item",
    name = "plutonium",
    icon = "__zombiesextended-core__/graphics/icons/plutonium.png",
    icon_size = 64,
    subgroup = subgroup,
    order = "r[uranium-239]",
    stack_size = 50
  },
  {
    type = "technology",
    name = "plutonium-processing",
    icon = "__zombiesextended-core__/graphics/technology/plutonium-processing.png",
    icon_size = 128,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "plutonium"
      }
    },
    unit =
    {
      count = 800,
      ingredients = {
        {"automation-science-pack",1},
        {"logistic-science-pack",1},
        {"chemical-science-pack",1},
        {"production-science-pack",1}
      },
      time = 60
    },
    prerequisites = {"kovarex-enrichment-process"},
    order = "a-b-c"
  }
}
)

