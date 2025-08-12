class Game_Temp
  attr_accessor :last_caught_pokemon
  attr_accessor :dynamax_boss_battle
end

module BattleLauncher
  def self.start_raid(data, boss: false, temp_party: nil, raid_lives: 4, no_catch: false)
    return if data.nil?

    level = boss ? 70 : 65

    species_data = GameData::Species.get(data[:species])
    ability_index = nil

    if species_data.abilities.include?(data[:ability])
      ability_index = species_data.abilities.index(data[:ability])
    elsif species_data.hidden_abilities.include?(data[:ability])
      ability_index = species_data.hidden_abilities.index(data[:ability])
      ability_index += 2 if ability_index
    end

    base_edit_data = {
      :level => level,
      :form => data[:form] || 0,
      :ability_index => ability_index,
      :moves => data[:moves] || [],
      :ivs => data[:ivs] || {},
      :obtain_text => boss ? "Legendary Raid" : "Raid Den",
      :immunities => [:SLEEP, :FROZEN, :ITEMREMOVAL, :ESCAPE, :OHKO, :SELFKO],
      :gmax_factor => data[:gmax] == true,
      :dynamax_lvl => boss ? 10 : nil
    }

    base_edit_data[:hp_level] = boss ? 5 : 3
    setBattleRule("editWildPokemon", base_edit_data)
    setBattleRule("battleBGM", "Battle roaming")
    setBattleRule("3v1")
    setBattleRule("canLose")
    setBattleRule("noMoney")
    setBattleRule("noExp")
    setBattleRule("databoxStyle", :Long)
    setBattleRule("noBag")
    setBattleRule("raidStyleCapture", { 
      :capture_chance => 100
    })
    setBattleRule("setSlideSprite", "still")
    setBattleRule("editWildPokemon", base_edit_data)
    setBattleRule("wildDynamax")
    setBattleRule("tempParty", temp_party) if temp_party
    setBattleRule("backdrop","gmaxden1")
    setBattleRule("base","gmaxden1")
    setBattleRule("cannotRun")
    if no_catch == true
      setBattleRule("raidStyleCapture", { 
        :capture_chance => 0
      })
    end


    # Clear any previous catch result
    $game_temp.last_caught_pokemon = nil
    $game_variables[1] = nil


    WildBattle.start([data[:species], level])
    outcome = $game_variables[1]
    $game_variables[1] = nil

    # Return the caught Pokémon if any
    result = $game_temp.last_caught_pokemon
    $game_temp.last_caught_pokemon = nil 

    return {
      caught_pokemon: result,
      outcome: outcome
    }
  end
end
