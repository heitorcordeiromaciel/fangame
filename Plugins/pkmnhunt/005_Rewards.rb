module PkmnHunt
  module Rewards

    # Distributes the reward for a completed hunt and shows messages to the player.
    #   hunt_data: a HuntData instance (only .difficulty is used)
    def self.distribute(hunt_data)
      reward = Config::REWARDS[hunt_data.difficulty]
      return unless reward

      if reward[:money].to_i > 0
        $player.money += reward[:money]
        pbMessage(_INTL("You received \c[1]{1}\c[0] Pokédollars!", reward[:money]))
      end

      reward[:items].each do |item_sym, qty|
        $bag.add(item_sym, qty)
        item_name = GameData::Item.get(item_sym).name
        pbMessage(_INTL("You received \c[1]{1}x {2}\c[0]!", qty, item_name))
      end
    end

    # Returns a human-readable reward summary for a given difficulty Symbol.
    # Used by EventBridge to preview the reward before the player commits.
    def self.preview(difficulty)
      reward = Config::REWARDS[difficulty]
      return _INTL("No reward data.") unless reward

      parts = []
      parts << _INTL("{1} Pokédollars", reward[:money]) if reward[:money].to_i > 0
      reward[:items].each do |item_sym, qty|
        item_name = GameData::Item.exists?(item_sym) \
          ? GameData::Item.get(item_sym).name \
          : item_sym.to_s
        parts << _INTL("{1}x {2}", qty, item_name)
      end

      parts.empty? ? _INTL("No reward.") : parts.join(", ")
    end

  end
end
