module PokemonHash
  def self.form_features_builder(pkmn)
    form_str = form_to_hash(pkmn.species, pkmn.form)
    
    case form_str
    when "alola"
      add_feature(pkmn, {
        "alolan" => 1,
        "cobblemon:feature_id" => "alolan"
      })
    when "galar"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "galarian",
        "galarian" => 1
      })
    when "hisui"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "hisuian",
        "hisuian" => 1
      })
    end

    # Minior specific feature handling
    if pkmn.species == :MINIOR
      minior_colors = {
        7 => "red", 8 => "orange", 9 => "yellow", 
        10 => "green", 11 => "blue", 12 => "indigo", 13 => "violet"
      }
      
      color = minior_colors[pkmn.form] || "red" # Form 0 or invalid fallback to red core
      
      add_feature(pkmn, {
        "core_color" => color,
        "cobblemon:feature_id" => "core_color"
      })
      
      if pkmn.form == 0
        add_feature(pkmn, {
          "meteor_shield" => "meteor",
          "cobblemon:feature_id" => "meteor_shield"
        })
      end
    end

    if pkmn.species == :VIVILLON
      vivillon_wings = {
        1 => "continental", 2 => "elegant", 3 => "garden", 
        4 => "high-plains", 5 => "icy-snow", 6 => "jungle", 
        7 => "marine", 8 => "meadow", 9 => "modern", 10 => "monsoon", 
        11 => "ocean", 12 => "polar", 13 => "river", 14 => "sandstorm", 
        15 => "savanna", 16 => "sun", 17 => "tundra", 18 => "fancy", 
        19 => "poke-ball"
      }

      wings = vivillon_wings[pkmn.form] || "archipelago"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "vivillon_wings",
        "vivillon_wings" => wings
      })
      if pkmn.form == 0
        add_feature(pkmn, {
          "cobblemon:feature_id" => "vivillon_wings",
          "vivillon_wings" => "archipelago"
        })
      end
    end

    if pkmn.species == :SINISTEA || pkmn.species == :POLTEAGEIST
      tea_type = {
        1 => "antique"
      }

      type = tea_type[pkmn.form] || "phony"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "tea_authenticity",
        "tea_authenticity" => type
      })
      if pkmn.form == 0
        add_feature(pkmn, {
          "cobblemon:feature_id" => "tea_authenticity",
          "tea_authenticity" => "phony"
        })
      end
    end

    if pkmn.species == :TAUROS
      bull_breed = {
        1 => "combat",
        2 => "blaze",
        3 => "aqua"
      }
      breed = bull_breed[pkmn.form] || "normal"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "bull_breed",
        "bull_breed" => breed
      })
      if breed == "combat" || breed == "blaze" || breed == "aqua"
        add_feature(pkmn, {
          "cobblemon:feature_id" => "paldean",
          "paldean" => 1
        })
      end
      if pkmn.form == 0
        add_feature(pkmn, {
          "cobblemon:feature_id" => "paldean",
          "paldean" => 0
        })
      end

    end
    return pkmn.features
  end

  # Adds a feature to the pokemon's features array safely, preventing duplicates
  def self.add_feature(pkmn, feature_data)
    feature_id = feature_data["cobblemon:feature_id"]
    return if pkmn.features.any? { |f| f["cobblemon:feature_id"] == feature_id }
    pkmn.features.push(feature_data)
  end

  def self.uuid_saver(pkmn)
    pkmn.persistent_data["ESSENTIALSID"] = pkmn.personalID
    return pkmn.persistent_data
  end
end