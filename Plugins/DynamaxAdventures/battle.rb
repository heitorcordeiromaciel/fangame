class Game_Temp
  attr_accessor :last_caught_pokemon
  attr_accessor :dynamax_boss_battle
end

module BattleLauncher
  def self.start_raid(data, boss: false, temp_party: nil, raid_lives: 4, no_catch: false)
    return if data.nil?

    level = boss ? 70 : 65

    base_edit_data = {
      level: level,
      shiny: data[:shiny] || false,
      form: data[:form] || 0,
      ability: data[:ability],
      moves: data[:moves] || [],
      ivs: data[:ivs] || {},
      obtain_text: boss ? "Legendary Raid" : "Raid Den",
      immunities: [:SLEEP, :FROZEN, :ITEMREMOVAL, :ESCAPE, :OHKO, :SELFKO],
      gmax_factor: data[:gmax] == true,
      dynamax_lvl: boss ? 10 : nil
    }

    setBattleRule("battleBGM", "Battle roaming")
    setBattleRule("3v1")
    setBattleRule("canLose")
    setBattleRule("noMoney")
    setBattleRule("noExp")
    setBattleRule("databoxStyle", :Long)
    setBattleRule("setSlideSprite", "still")
    setBattleRule("raidStyleCapture", true)
    setBattleRule("editWildPokemon", base_edit_data)
    setBattleRule("wildDynamax")
    setBattleRule("tempParty", temp_party) if temp_party
    setBattleRule("backdrop","gmaxden1")
    setBattleRule("base","gmaxden1")
    setBattleRule("cannotRun")
    if boss
      setBattleRule("editWildPokemon", {
        :hp_level => 5
      })
      if no_catch
        setBattleRule("neverCapture")
      else
        setBattleRule("alwaysCapture")
      end
    else
      setBattleRule("editWildPokemon", {
        :hp_level => 3
      })
      setBattleRule("alwaysCapture")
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
