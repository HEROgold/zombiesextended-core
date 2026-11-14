local ze = require("lib")
ze.sync_upgrade_groups()
ze.drop_mismatched_upgrades()
ze.copy_vanilla_recipe_categories()
ze.copy_vanilla_item_sounds()

if deadlock then
  -- repeat this for every item you want crated
  deadlock.add_stack("gold-ore", "__zombiesextended-core__/graphics/icons/stacked-gold-ore.png", "deadlock-stacking-1", 64)
  deadlock.add_stack("vibranium-ore", "__zombiesextended-core__/graphics/icons/stacked-vibranium-ore.png", "deadlock-stacking-1", 64)

  deadlock.add_stack("gold-plate", "__zombiesextended-core__/graphics/icons/stacked-gold-plate.png", "deadlock-stacking-1", 64)
  deadlock.add_stack("vibranium-plate", "__zombiesextended-core__/graphics/icons/stacked-vibranium-plate.png", "deadlock-stacking-1", 64)

  deadlock.add_stack("complex-processing-unit", "__zombiesextended-core__/graphics/icons/stacked-complex-processing-unit.png", "deadlock-stacking-1", 64)
  
  deadlock.add_stack("plutonium", "__zombiesextended-core__/graphics/icons/stacked-plutonium.png", "deadlock-stacking-3", 64)
end