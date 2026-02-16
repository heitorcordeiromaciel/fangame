ItemHandlers::UseFromBag.add(:CRAFTINGKIT, proc { |item|
  pbItemCrafter(pbGetRecipes("Crafting"))
  next 0
})

ItemHandlers::UseFromBag.add(:INFUSIONSTATION, proc { |item|
  pbItemCrafter(pbGetRecipes("Infusion"))
  next 0
})

ItemHandlers::UseFromBag.add(:COOKINGPOT, proc { |item|
  pbItemCrafter(pbGetRecipes("Cooking"))
  next 0
})

ItemHandlers::UseInField.add(:CRAFTINGKIT, proc { |item|
  pbItemCrafter(pbGetRecipes("Crafting"))
  next 0
})

ItemHandlers::UseInField.add(:INFUSIONSTATION, proc { |item|
  pbItemCrafter(pbGetRecipes("Infusion"))
  next 0
})

ItemHandlers::UseInField.add(:COOKINGPOT, proc { |item|
  pbItemCrafter(pbGetRecipes("Cooking"))
  next 0
})