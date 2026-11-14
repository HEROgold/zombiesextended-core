-- Shared data-stage helpers for the ZombiesExtended mods, built on heroic-library.
-- Load with: local ze = require("__zombiesextended-core__.lib")
local Recipe = require("__heroic-library__.recipe")
local Tech = require("__heroic-library__.technology")
local EntityPrototype = require("__heroic-library__.entity_prototype")

local ze = {}

-- Set to true to log every sprite swap. Used to check that the mod's
-- sprite sheets still match the layout of the vanilla sprite they replace.
ze.debug_sprites = false

-- Crafting time in seconds of each machine tier's recipe.
ze.craft_time = { mk1 = 10, mk2 = 20, mk3 = 40, mk4 = 80 }

-- Research ingredients per tier: tier 1 is red science, each tier adds the next pack.
local packs = {
  "automation-science-pack", "logistic-science-pack", "chemical-science-pack",
  "production-science-pack", "utility-science-pack", "space-science-pack",
}
function ze.science(tier)
  local out = {}
  for i = 1, tier do
    out[i] = { packs[i], 1 }
  end
  return out
end

-- Whether items go in the ZombiesExtended tab (startup setting from core).
function ze.separate_tab()
  return settings.startup["zombies-use-seperate-tab"].value == true
end

-- Converts 1.1 shorthand ingredients ({"name", amount}) to the 2.x form and
-- merges repeated names, because 2.x rejects a recipe that lists an
-- ingredient twice.
function ze.ingredients(list)
  return Recipe.merge_ingredients(Recipe.ingredients({ ingredients = list }))
end

-- Result list for a recipe that makes `amount` (default 1) of one item.
function ze.result(name, amount)
  return { { type = "item", name = name, amount = amount or 1 } }
end

-- Adds an unlock-recipe effect for `recipe` to technology `tech`.
function ze.unlock(tech, recipe)
  Tech.unlock_recipe(tech, recipe)
end

-- Makes vanilla entity `name` upgrade to `next_name` in the upgrade planner.
-- The tiers copied from it inherit its fast_replaceable_group, so they all
-- replace each other. `group` is only used when the entity has no group: an
-- existing one may come from another mod (factorioplus regroups the poles),
-- and overwriting it breaks that mod's own upgrade links.
function ze.set_upgrade(type, name, next_name, group)
  local entity = EntityPrototype.get(name, type)
  if group and entity.fast_replaceable_group == nil then
    entity.fast_replaceable_group = group
  end
  entity:set_upgrade(next_name)
end

-- Copies the vanilla entity `base` and its item into a tier called `tier.name`.
-- Sets the names, icons, mining result, health and upgrade target that every
-- tier shares, and returns (entity, item) for the caller to finish.
-- opts: type, base, item_base (default base), mod, tier, subgroup, icon_dir.
-- tier.art names the graphics files when they differ from tier.name.
function ze.copy_tier(opts)
  local tier = opts.tier
  local entity = EntityPrototype.get(opts.base, opts.type):copy(tier.name):unwrap()
  local item = util.table.deepcopy(data.raw.item[opts.item_base or opts.base])
  local icon = "__" .. opts.mod .. "__/graphics/" .. (opts.icon_dir or "icons") .. "/" .. (tier.art or tier.name) .. ".png"

  entity.icon, entity.icons = icon, nil
  entity.minable.result = tier.name
  entity.max_health = tier.health or entity.max_health
  entity.next_upgrade = tier.next_upgrade

  item.name = tier.name
  item.icon, item.icons = icon, nil
  item.place_result = tier.name
  item.order = (item.order or "") .. (tier.order or "")
  if opts.subgroup and ze.separate_tab() then
    item.subgroup = opts.subgroup
  end
  return entity, item
end

-- The tech-locked recipe that crafts one of a tier. Reads tier.name,
-- tier.ingredients and tier.craft_time or tier.energy_required. `extra` is
-- merged into the recipe; extra.amount sets how many it makes.
function ze.recipe(tier, extra)
  extra = extra or {}
  local recipe = {
    type = "recipe",
    name = tier.name,
    enabled = false,
    energy_required = tier.craft_time or tier.energy_required,
    ingredients = ze.ingredients(tier.ingredients),
    results = ze.result(tier.name, extra.amount),
  }
  for key, value in pairs(extra) do
    if key ~= "amount" then recipe[key] = value end
  end
  return recipe
end

-- Points a copied vanilla sprite at a file shipped by a ZombiesExtended mod.
-- 1.1 shipped a normal and an hr- file; 2.x only loads the hr- file, at the
-- scale the vanilla sprite already uses. Where 2.x recut the vanilla sheet,
-- pass the 1.1 hr frame layout (width, height, shift, ...) in `layout`.
function ze.retarget(sprite, filename, layout)
  if ze.debug_sprites then
    log("ze-sprite " .. tostring(sprite.filename) .. " -> " .. filename)
  end
  sprite.filename = filename
  for key, value in pairs(layout or {}) do
    sprite[key] = value
  end
end

-- New sprite from a ZombiesExtended hr- file, at the hr scale of 0.5.
-- `layout` holds width, height, frame_count, line_length, shift, ...
function ze.sprite(filename, layout)
  local sprite = { filename = filename, priority = "high", scale = 0.5 }
  for key, value in pairs(layout) do
    sprite[key] = value
  end
  return sprite
end

-- 1.1 vanilla hr files were renamed in 2.x: ".../hr-name.png" became ".../name.png".
local function vanilla_name(filename)
  if filename:sub(1, 8) == "__base__" or filename:sub(1, 8) == "__core__" then
    return (filename:gsub("/hr%-([^/]+)$", "/%1"))
  end
  return filename
end

-- Rewrites a 1.1 sprite definition in place for 2.x: every table with an
-- hr_version is replaced by that hr table. Returns the table for chaining.
function ze.flatten_hr(node)
  if type(node) ~= "table" then return node end
  local hr = node.hr_version
  if hr then
    for key in pairs(node) do node[key] = nil end
    for key, value in pairs(hr) do node[key] = value end
  end
  if type(node.filename) == "string" then
    node.filename = vanilla_name(node.filename)
  end
  for _, value in pairs(node) do
    if type(value) == "table" then ze.flatten_hr(value) end
  end
  return node
end

-- Appends the shadow layers of a vanilla animation to `animation`, so a
-- 1.1-era sheet keeps a 2.x shadow. Both may be 4-way ({north = ..., ...})
-- or plain. The shadow repeats to match `frame_count`.
function ze.add_vanilla_shadows(animation, vanilla, frame_count)
  local function add(target, source)
    for _, layer in pairs(source.layers or { source }) do
      if layer.draw_as_shadow then
        local shadow = util.table.deepcopy(layer)
        shadow.frame_count = nil
        shadow.line_length = nil
        shadow.repeat_count = (frame_count or 1) > 1 and frame_count or nil
        if not target.layers then
          local single = {}
          for key, value in pairs(target) do
            single[key] = value
            target[key] = nil
          end
          target.layers = { single }
        end
        table.insert(target.layers, shadow)
      end
    end
  end
  if animation.north then
    for direction, target in pairs(animation) do
      add(target, vanilla[direction])
    end
  else
    add(animation, vanilla)
  end
  return animation
end

-- Whether `prototype` is a tier made by a ZombiesExtended mod (ze.copy_tier
-- points every tier's icon at its own mod).
local function is_ze_tier(prototype)
  local icon = prototype.icon or (prototype.icons and prototype.icons[1] and prototype.icons[1].icon)
  return type(icon) == "string" and icon:find("^__zombiesextended%-") ~= nil
end

-- The vanilla prototype a tier was built from: "ze-x-mk2" and "x-mk2" both
-- map to "x". Returns nil when `table` has no such prototype.
local function vanilla_base(table, name)
  local base = name:gsub("^ze%-", ""):gsub("%-mk%d+$", "")
  if base ~= name then return table[base] end
end

-- Item types, for looking up an item by name without knowing its type.
local function find_item(name)
  for type_name in pairs(defines.prototypes.item) do
    local item = data.raw[type_name] and data.raw[type_name][name]
    if item then return item end
  end
end

-- The game refuses to load if an entity and its next_upgrade target have
-- different fast_replaceable_groups. Mods such as factorioplus move vanilla
-- entities into another group after our tiers copied the old one (it puts
-- big-electric-pole and substation in "electric-pole"). For each entity outside
-- ZombiesExtended that upgrades to one of our tiers, this gives that tier and
-- the rest of its chain the entity's group. Only our tiers change.
-- Call from data-final-fixes, before drop_mismatched_upgrades.
function ze.sync_upgrade_groups()
  for type_name, prototypes in pairs(data.raw) do
    if defines.prototypes.entity[type_name] then
      for _, prototype in pairs(prototypes) do
        local target = prototype.next_upgrade and prototypes[prototype.next_upgrade]
        if target and is_ze_tier(target) and not is_ze_tier(prototype)
            and target.fast_replaceable_group ~= prototype.fast_replaceable_group then
          log("ZombiesExtended: " .. target.name .. " and the tiers after it join fast_replaceable_group "
            .. tostring(prototype.fast_replaceable_group) .. " of " .. prototype.name)
          local seen = {}
          while target and is_ze_tier(target) and not seen[target.name] do
            seen[target.name] = true
            target.fast_replaceable_group = prototype.fast_replaceable_group
            target = target.next_upgrade and prototypes[target.next_upgrade]
          end
        end
      end
    end
  end
end

-- Space Age lets its machines craft some vanilla recipes (belts in the
-- foundry, modules and solar panels in the electromagnetic plant) by giving
-- them extra categories. This gives each tier recipe the categories of the
-- vanilla recipe it upgrades. Only lists that still include plain "crafting"
-- are copied, so a tier never loses the assembler. Call from data-final-fixes.
function ze.copy_vanilla_recipe_categories()
  for name, recipe in pairs(data.raw.recipe) do
    local result = recipe.results and recipe.results[1] and find_item(recipe.results[1].name)
    local base = result and is_ze_tier(result) and vanilla_base(data.raw.recipe, name)
    if base and base.categories and not recipe.categories and not recipe.category then
      for _, category in pairs(base.categories) do
        if category == "crafting" then
          recipe.categories = util.table.deepcopy(base.categories)
          break
        end
      end
    end
  end
end

local item_sounds = { "pick_sound", "drop_sound", "inventory_move_sound", "open_sound", "close_sound" }

-- Tiers built from scratch instead of copied from vanilla have no item
-- sounds. This copies each missing sound from the vanilla item the tier
-- upgrades, or for equipment items from a vanilla equipment item.
-- Call from data-final-fixes.
function ze.copy_vanilla_item_sounds()
  for type_name in pairs(defines.prototypes.item) do
    for name, item in pairs(data.raw[type_name] or {}) do
      if is_ze_tier(item) then
        local base = vanilla_base(data.raw[type_name], name)
        if not base and item.place_as_equipment_result then
          base = data.raw.item["personal-roboport-equipment"]
        end
        -- Tiers with no vanilla namesake (assault and sniper rifles, the
        -- cannon remote) borrow from a vanilla item of the same type.
        if not base then
          base = ({ gun = data.raw.gun["submachine-gun"], ammo = data.raw.ammo["firearm-magazine"],
                    capsule = data.raw.capsule["grenade"] })[type_name]
        end
        -- Core's intermediates sound like their closest vanilla item.
        if not base then
          local closest = { ["gold-ore"] = "copper-ore", ["vibranium-ore"] = "iron-ore",
                            ["gold-plate"] = "copper-plate", ["vibranium-plate"] = "iron-plate",
                            ["plutonium"] = "uranium-235", ["complex-processing-unit"] = "processing-unit" }
          base = closest[name] and data.raw.item[closest[name]]
        end
        for _, key in pairs(item_sounds) do
          if base and base[key] and item[key] == nil then
            item[key] = util.table.deepcopy(base[key])
          end
        end
      end
    end
  end
end

-- The game refuses to load if an entity's next_upgrade target has a different
-- collision mask. Some mods give our tiers a layer that the vanilla entity
-- doesn't get (Construction Drones skips the vanilla electric mining drill by
-- name). For each entity outside ZombiesExtended that upgrades to one of our
-- tiers with a different mask, this removes the upgrade link and leaves both
-- masks alone. Call from data-final-fixes.
function ze.drop_mismatched_upgrades()
  local mask_util = require("collision-mask-util")
  for type_name, prototypes in pairs(data.raw) do
    if defines.prototypes.entity[type_name] then
      for _, prototype in pairs(prototypes) do
        local target = prototype.next_upgrade and prototypes[prototype.next_upgrade]
        if target and is_ze_tier(target) and not is_ze_tier(prototype)
            and not util.table.compare(mask_util.get_mask(prototype), mask_util.get_mask(target)) then
          log("ZombiesExtended: " .. prototype.name .. " no longer upgrades to " .. target.name .. ", their collision masks differ")
          prototype.next_upgrade = nil
        end
      end
    end
  end
end

-- Registers a resource on Nauvis so the map generator places it.
function ze.add_to_nauvis(resource_name)
  local nauvis = data.raw.planet and data.raw.planet.nauvis
  if not nauvis then return end
  local mgs = nauvis.map_gen_settings
  mgs.autoplace_controls = mgs.autoplace_controls or {}
  mgs.autoplace_controls[resource_name] = {}
  mgs.autoplace_settings = mgs.autoplace_settings or {}
  mgs.autoplace_settings.entity = mgs.autoplace_settings.entity or { settings = {} }
  mgs.autoplace_settings.entity.settings[resource_name] = {}
end

return ze
