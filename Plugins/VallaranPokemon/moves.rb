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
  def pbBaseDamage(base_dmg, user, target)
    return user.asleep? ? base_dmg * 2 : base_dmg
  end

  def pbEffectGeneral(user)
    return if user.asleep?
    return unless user.pbCanSleep?(user, true, self, true)
    user.pbSleepSelf(_INTL("{1} fell asleep after unleashing flames!", user.pbThis), 3)
  end
end

class Battle::Move::JadeArmor < Battle::Move::ProtectMove
  def initialize(battle, move)
    super
  end

  def pbEffectAgainstTarget(user, target)
    super

    unless pbMoveFailed?(user, target)
      user.pbRaiseStatStage(:DEFENSE, 1, user)
      @battle.pbDisplay(_INTL("{1}'s defense rose due to Jade Armor!", user.pbThis))
    end
  end
end
