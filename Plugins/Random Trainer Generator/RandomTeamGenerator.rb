def pbRandomTeam(partySize = 3)
  opp = NPCTrainer.new("XP-18 Simulation", :YOUNGSTER)
  opp.lose_text = "Simulated battle over..."

  # Get all final-stage Pokémon
  final_species = GameData::Species.keys.select do |s|
    sp = GameData::Species.get(s)
    sp.form == 0 && sp.get_evolutions.empty?
  end


  # Type-based item mapping
  type_items = {
    :FIRE     => [:CHARCOAL, :SITRUSBERRY, :CHOICEBAND],
    :WATER    => [:MYSTICWATER, :LEFTOVERS, :WACANBERRY],
    :GRASS    => [:BIGROOT, :LEFTOVERS, :ROSELIABERRY],
    :ELECTRIC => [:LIGHTBALL, :MAGNET, :CHOICESCARF],
    :ICE      => [:NEVERMELTBERRY, :LEFTOVERS],
    :ROCK     => [:HARDSTONE, :LEFTOVERS],
    :GROUND   => [:SOFTSAND, :LEFTOVERS],
    :POISON   => [:POISONBARB, :BLACKSLUDGE],
    :PSYCHIC  => [:TWISTEDSPOON, :LEFTOVERS],
    :DRAGON   => [:DRAGONSCALE, :CHOICESPECS],
    :DARK     => [:BLACKGLASSES, :CHOICEBAND],
    :FAIRY    => [:LEFTOVERS, :CHOICESPECS],
    :FIGHTING => [:BLACKBELT, :CHOICEBAND],
    :FLYING   => [:SHARPBEAK, :SITRUSBERRY],
    :BUG      => [:SILKSCARF, :BLACKSLUDGE],
    :GHOST    => [:SPELLTAG, :LEFTOVERS]
  }

  # Helper: assign smart item
  def assign_smart_item(pkmn, role, type_items)
    # Ability-based overrides
    case pkmn.ability
    when :GUTS
      return [:FLAMEORB, :TOXICORB].sample
    when :HUGEPOWER, :PUREPOWER
      return :CHOICEBAND
    when :MAGICGUARD
      return :LIFEORB
    when :SHEERFORCE
      return :LIFEORB
    when :POISONHEAL
      return :TOXICORB
    end

    primary_type = GameData::Species.get(pkmn.species).types[0]
    case role
    when :SWEEPER
      # Choice item or Life Orb for mixed
      if GameData::Species.get(pkmn.species).base_stats[:ATTACK] >
         GameData::Species.get(pkmn.species).base_stats[:SPECIAL_ATTACK]
        return [:CHOICEBAND, :CHOICESPECS, :CHOICESCARF].sample
      else
        return [:CHOICESPECS, :CHOICESCARF, :LIFEORB].sample
      end
    when :WALLBREAKER
      # Slow heavy hitters, avoid Choice
      return [:LIFEORB, :EXPERTBELT, :SITRUSBERRY].sample
    when :TANK
      return type_items[primary_type]&.sample || :LEFTOVERS
    else
      return [:LIFEORB, :LEFTOVERS, :SITRUSBERRY].sample
    end
  end

  # Helper: determine role
  def determine_role(species)
    stats = GameData::Species.get(species).base_stats
    physical_bulk = stats[:HP] + stats[:DEFENSE]
    special_bulk  = stats[:HP] + stats[:SPECIAL_DEFENSE]
    bulk_score    = physical_bulk + special_bulk

    if bulk_score > 400
      return :TANK
    end

    offense_type = if stats[:ATTACK] > stats[:SPECIAL_ATTACK] * 1.1
                     :PHYSICAL
                   elsif stats[:SPECIAL_ATTACK] > stats[:ATTACK] * 1.1
                     :SPECIAL
                   else
                     :MIXED
                   end

    if stats[:SPEED] >= 80 && offense_type != nil
      return :SWEEPER
    elsif stats[:SPEED] < 80 && (stats[:ATTACK] + stats[:SPECIAL_ATTACK]) > 150
      return :WALLBREAKER
    else
      return :MIXED_SWEEPER
    end
  end

  # Helper: generate moveset with setup moves
  def generate_moveset(pkmn, role)
    all_moves = GameData::Species.get(pkmn.species).moves.map { |m| GameData::Move.get(m[1]) }
  
    # Filter out weak moves (under 70 base power)
    power_moves = all_moves.select { |m| m.power.nil? || m.power >= 70 }
  
    setup_moves   = [:SWORDSDANCE, :DRAGONDANCE, :BULKUP, :NASTYPLOT, :CALMMIND]
    support_moves = [:HELPINGHAND, :SPORE, :WILLOWISP, :THUNDERWAVE]
  
    case role
    when :TANK
      # Prioritize support moves if available
      moves = all_moves.select { |m| support_moves.include?(m.id) }
      # Add 1-2 strong STAB moves if available
      primary_type = GameData::Species.get(pkmn.species).types[0]
      stab_moves = power_moves.select { |m| m.type == primary_type && m.category != :STATUS }
      moves += stab_moves.sample([2, stab_moves.length].min)
  
      # Fallback: ensure at least 1 STAB move
      moves << stab_moves.sample if moves.empty? && !stab_moves.empty?
  
      # Fill rest with any remaining strong moves
      moves += power_moves.sample(4 - moves.length) if moves.length < 4
    when :SWEEPER
      offense_type = if GameData::Species.get(pkmn.species).base_stats[:ATTACK] >
                        GameData::Species.get(pkmn.species).base_stats[:SPECIAL_ATTACK]
                       :PHYSICAL
                     else
                       :SPECIAL
                     end
      moves = power_moves.select { |m| m.category == offense_type || setup_moves.include?(m.id) }
      moves = power_moves.sample(4) if moves.empty?  # fallback
    when :WALLBREAKER
      offense_type = if GameData::Species.get(pkmn.species).base_stats[:ATTACK] >
                        GameData::Species.get(pkmn.species).base_stats[:SPECIAL_ATTACK]
                       :PHYSICAL
                     else
                       :SPECIAL
                     end
      moves = power_moves.select { |m| m.category == offense_type || setup_moves.include?(m.id) }
      moves = power_moves.sample(4) if moves.empty?  # fallback
    when :MIXED_SWEEPER
      moves = power_moves
      moves = all_moves.sample(4) if moves.empty?   # fallback in case all moves were trash
    end
  
    moves.sample(4).map(&:id)
  end
  
  

  # Generate party
  opp.party = Array.new(partySize) do
    species = final_species.sample
    pkmn = Pokemon.new(species, 50)

    role = determine_role(species)
    pkmn.moves = generate_moveset(pkmn, role)
    pkmn.item  = assign_smart_item(pkmn, role, type_items)

    pkmn
  end
  setBattleRule("backdrop","Dojo5")
  setBattleRule("canLose")
  setBattleRule("noExp")
  TrainerBattle.start(opp)
end
