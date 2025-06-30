module BattleLauncher
  def self.start_raid(data, boss: false, temp_party: nil)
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
      immunities: [:SLEEP, :FROZEN, :ITEMREMOVAL, :ESCAPE],
      gmax_factor: data[:gmax] == true,
      dynamax_lvl: boss ? 10 : nil
    }

    setBattleRule("databoxStyle", :Long)
    setBattleRule("setSlideSprite", "still")
    setBattleRule("raidStyleCapture", true)
    setBattleRule("editWildPokemon", base_edit_data)
    setBattleRule("dynamaxAdventures")
    setBattleRule("tempParty", temp_party) if temp_party

    # Clear any previous catch result
    $game_temp.last_caught_pokemon = nil

    WildBattle.start([data[:species], level])

    # Return the caught Pokémon if any
    result = $game_temp.last_caught_pokemon
    $game_temp.last_caught_pokemon = nil # cleanup
    return { caught_pokemon: result }
  end
end
