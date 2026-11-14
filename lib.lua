-- Shared data-stage helpers for the ZombiesExtended mods.
-- Load with: local ze = require("__zombiesextended-core__.lib")
local ze = {}

-- Set to true to log every sprite swap. Used to check that the mod's
-- sprite sheets still match the layout of the vanilla sprite they replace.
ze.debug_sprites = false

-- Converts 1.1 shorthand ingredients ({"name", amount}) to the 2.x form.
-- Entries that already carry a type are kept as they are. Repeated names are
-- merged, because 2.x rejects a recipe that lists an ingredient twice.
function ze.ingredients(list)
  local out, seen = {}, {}
  for _, entry in ipairs(list) do
    local item = entry
    if not entry.type then
      item = { type = "item", name = entry[1] or entry.name, amount = entry[2] or entry.amount }
    end
    local key = item.type .. "/" .. item.name
    if seen[key] then
      seen[key].amount = seen[key].amount + item.amount
    else
      item = util.table.deepcopy(item)
      seen[key] = item
      out[#out + 1] = item
    end
  end
  return out
end

-- Result list for a recipe that makes `amount` (default 1) of one item.
function ze.result(name, amount)
  return { { type = "item", name = name, amount = amount or 1 } }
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
