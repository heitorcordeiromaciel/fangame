class Battle::Move::CollapseShot < Battle::Move::SwitchOutUserDamagingMove
  def usableWhenAsleep?; return true; end

  def pbMoveFailed?(user, targets)
    unless user.asleep?
      @battle.pbDisplay(_INTL("{1} is not asleep and can't use Collapse Shot!", user.pbThis))
      return true
    end
    return super
  end
end

class Battle::Move::ScorchReflex < Battle::Move
  def usableWhenAsleep?; return true; end
  def pbBaseDamage(base_dmg, user, target)
    return user.asleep? ? base_dmg * 2 : base_dmg
  end

  def pbEffectGeneral(user)
    return if user.asleep?
    return unless user.pbCanSleep?(user, true, self, true)
    user.pbSleepSelf(_INTL("{1} fell asleep after unleashing flames!", user.pbThis), 3)
  end
end

class Battle::Move::JadeAegis < Battle::Move
  def pbGetAttackStats(user, target)
    return user.spdef, user.stages[:SPECIAL_DEFENSE] + Battle::Battler::STAT_STAGE_MAXIMUM
  end
end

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