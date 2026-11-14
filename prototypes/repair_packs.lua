local ze = require("__zombiesextended-core__.lib")
local subgroup = "tool"

if settings.startup["zombies-use-seperate-tab"].value == true then
  subgroup  = "ds-tools"
end


data:extend({    
    {
        type = "repair-tool",
        name = "repair-pack-mk1",
        icon = "__zombiesextended-core__/graphics/icons/repair-pack-mk1.png",
        icon_size = 64,
        subgroup = subgroup,
        order = "c1",
        speed = 4,
        durability = 600,
        stack_size = 100
    },
    {
        type = "repair-tool",
        name = "repair-pack-mk2",
        icon = "__zombiesextended-core__/graphics/icons/repair-pack-mk2.png",
        icon_size = 64,
        subgroup = subgroup,
        order = "c2",
        speed = 8,
        durability = 1200,
        stack_size = 100
    },
    {
        type = "repair-tool",
        name = "repair-pack-mk3",
        icon = "__zombiesextended-core__/graphics/icons/repair-pack-mk3.png",
        icon_size = 64,
        subgroup = subgroup,
        order = "c3",
        speed = 16,
        durability = 2400,
        stack_size = 100
    },
    {
        type = "recipe",
        name = "repair-pack-mk1",
        enabled = false,
        ingredients =
        {
            {type = "item", name = "repair-pack", amount = 1},
            {type = "item", name = "gold-plate", amount = 2},
        },
        results = ze.result("repair-pack-mk1")
    },    
    {
        type = "recipe",
        name = "repair-pack-mk2",
        enabled = false,
        ingredients =
        {
            {type = "item", name = "repair-pack-mk1", amount = 1},
            {type = "item", name = "gold-plate", amount = 6},
        },
        results = ze.result("repair-pack-mk2")
    },    
    {
        type = "recipe",
        name = "repair-pack-mk3",
        enabled = false,
        ingredients =
        {
            {type = "item", name = "repair-pack-mk2", amount = 1},
            {type = "item", name = "gold-plate", amount = 10},
        },
        results = ze.result("repair-pack-mk3")
    },
    {
        type = "technology",
        name = "repair-pack-mk1",
        icon_size = 128,
        icon = "__zombiesextended-core__/graphics/technology/repair-pack-mk1.png",
        effects = {
            {
                type = "unlock-recipe",
                recipe = "repair-pack-mk1"
            }
        },
        unit =
        {
            count = 50,
            ingredients = {
                {"automation-science-pack",1},
                {"logistic-science-pack",1},
            },
            time = 30
        },
        prerequisites = {},
        order = "a-b-c"
    },
    {
        type = "technology",
        name = "repair-pack-mk2",
        icon_size = 128,
        icon = "__zombiesextended-core__/graphics/technology/repair-pack-mk2.png",
        effects = {
            {
                type = "unlock-recipe",
                recipe = "repair-pack-mk2"
            }
        },
        unit =
        {
            count = 70,
            ingredients = {
                {"automation-science-pack",1},
                {"logistic-science-pack",1},
                {"chemical-science-pack",1},
            },
            time = 30
        },
        prerequisites = {"repair-pack-mk1"},
        order = "a-b-c"
    },
    {
        type = "technology",
        name = "repair-pack-mk3",
        icon_size = 128,
        icon = "__zombiesextended-core__/graphics/technology/repair-pack-mk3.png",
        effects = {
            {
                type = "unlock-recipe",
                recipe = "repair-pack-mk3"
            }
        },
        unit =
        {
            count = 90,
            ingredients = {
                {"automation-science-pack",1},
                {"logistic-science-pack",1},
                {"chemical-science-pack",1},
                {"production-science-pack",1}
            },
            time = 30
        },
        prerequisites = {"repair-pack-mk2"},
        order = "a-b-c"
    }
})