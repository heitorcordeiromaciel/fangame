module PkmnHunt
  # ---------------------------------------------------------------------------
  # PUBLIC EVENT BRIDGE API
  #
  # These four methods are the only calls an event designer ever needs.
  # All internal modules (Generator, Validator, Rewards, SaveState) are
  # orchestrated here and should never be called directly from map events.
  #
  # Typical NPC event structure:
  #
  #   ◆ Conditional Branch [Script]: PkmnHunt.hunt_active?
  #     ├─ TRUE:
  #     │    Show Choices: [See hunt] [Cash in] [Never mind]
  #     │    When [See hunt]:   Script: PkmnHunt.display_hunt_info
  #     │    When [Cash in]:   Script: PkmnHunt.try_cash_in
  #     └─ FALSE:
  #          Message: "Want me to give you a Pokémon to hunt?"
  #          Show Choices: [Easy] [Medium] [Hard] [Random] [No thanks]
  #          When [Easy]:   Script: PkmnHunt.start_hunt(:EASY)
  #          When [Medium]: Script: PkmnHunt.start_hunt(:MEDIUM)
  #          When [Hard]:   Script: PkmnHunt.start_hunt(:HARD)
  #          When [Random]: Script: PkmnHunt.start_hunt
  # ---------------------------------------------------------------------------

  # Start a new hunt.
  # difficulty - optional Symbol (:EASY, :MEDIUM, :HARD).
  #              Omit (or pass nil) to pick difficulty randomly.
  # No-ops with a message if a hunt is already active.
  def self.start_hunt(difficulty = nil)
    if SaveState.hunt_active?
      pbMessage(_INTL("You already have an active hunt! Finish it before starting a new one."))
      return
    end

    if difficulty && !HuntData::DIFFICULTIES.include?(difficulty)
      raise ArgumentError, "PkmnHunt.start_hunt: Invalid difficulty '#{difficulty}'. Use :EASY, :MEDIUM, or :HARD."
    end

    hunt = Generator.generate(difficulty)
    SaveState.active_hunt = hunt

    pbMessage(_INTL("New {1} hunt started!", hunt.difficulty))
    display_hunt_info
  end

  # Returns true if the player currently has an active hunt, false otherwise.
  # Designed for use in event Conditional Branch -> Script boxes.
  #
  #   Event Script: PkmnHunt.hunt_active?
  def self.hunt_active?
    SaveState.hunt_active?
  end

  # Displays the current hunt's requirements and the reward preview.
  # Safe to call when no hunt is active - shows a polite message instead.
  def self.display_hunt_info
    hunt = SaveState.active_hunt
    unless hunt
      pbMessage(_INTL("You have no active hunt right now."))
      return
    end

    reward_str = Rewards.preview(hunt.difficulty)
    pbMessage(_INTL("Current Hunt:\n{1}\nReward: {2}", hunt.summary, reward_str))
  end

  # Attempts to cash in the active hunt.
  # Flow:
  #   1. Checks for an active hunt.
  #   2. Scans the party for a qualifying Pokemon.
  #   3. Asks the player to confirm before handing it over.
  #   4. Removes the Pokemon, distributes the reward, clears the hunt.
  #
  # Returns a Symbol so callers can optionally branch on the outcome:
  #   :no_hunt  - no hunt was active
  #   :no_match - no party Pokemon met the requirements (or player declined)
  #   :success  - hunt completed successfully
  def self.try_cash_in
    hunt = SaveState.active_hunt
    unless hunt
      pbMessage(_INTL("You don't have an active hunt."))
      return :no_hunt
    end

    result = Validator.find_in_party(hunt)
    unless result
      pbMessage(_INTL("None of your Pokemon match the hunt requirements yet."))
      return :no_match
    end

    idx, pkmn = result
    pkmn_name = pkmn.name

    choice = pbMessage(
      _INTL("Hand over {1} to complete the hunt?", pkmn_name),
      [_INTL("Yes"), _INTL("No")],
      1
    )
    if choice == 1
      pbMessage(_INTL("Come back when you're ready!"))
      return :no_match
    end

    $player.party.delete_at(idx)
    Rewards.distribute(hunt)
    SaveState.clear

    pbMessage(_INTL("Hunt complete! {1} was handed over. Well done, Trainer!", pkmn_name))
    :success
  end

end
