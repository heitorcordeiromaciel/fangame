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
    when "paldean"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "paldean",
        "paldean" => 1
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

    if pkmn.species == :URSALUNA
      if pkmn.form == 1
        add_feature(pkmn, {
          "cobblemon:feature_id" => "bloodmoon",
          "bloodmoon" => 1
        })
      end
    end

    # Shellos/Gastrodon - East/West Sea
    if pkmn.species == :SHELLOS || pkmn.species == :GASTRODON
      sea_type = pkmn.form == 1 ? "east" : "west"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "sea",
        "sea" => sea_type
      })
    end

    # Deerling/Sawsbuck - Seasonal forms
    if pkmn.species == :DEERLING || pkmn.species == :SAWSBUCK
      seasons = { 0 => "spring", 1 => "summer", 2 => "autumn", 3 => "winter" }
      season = seasons[pkmn.form] || "spring"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "season",
        "season" => season
      })
    end

    # Furfrou - Trim styles
    if pkmn.species == :FURFROU
      trims = {
        0 => "natural", 1 => "heart", 2 => "star", 3 => "diamond",
        4 => "debutante", 5 => "matron", 6 => "dandy",
        7 => "la_reine", 8 => "kabuki", 9 => "pharaoh"
      }
      trim = trims[pkmn.form] || "natural"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "poodle_trim",
        "poodle_trim" => trim
      })
    end

    # Oricorio - Dance styles
    if pkmn.species == :ORICORIO
      styles = { 0 => "baile", 1 => "pom_pom", 2 => "pa'u", 3 => "sensu" }
      style = styles[pkmn.form] || "baile"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "dance_style",
        "dance_style" => style
      })
    end

    # Lycanroc - Time forms
    if pkmn.species == :LYCANROC
      forms = { 0 => "midday", 1 => "midnight", 2 => "dusk" }
      lycan_form = forms[pkmn.form] || "midday"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "wolf_form",
        "wolf_form" => lycan_form
      })
    end

    # Toxtricity - Amped vs Low Key
    if pkmn.species == :TOXTRICITY
      amped = pkmn.form == 0 ? "amped" : "low_key"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "punk_form",
        "punk_form" => amped
      })
    end

    # Alcremie - Cream types
    if pkmn.species == :ALCREMIE
      cream_types = {
        0 => "vanilla", 7 => "ruby", 14 => "matcha", 21 => "mint",
        28 => "lemon", 35 => "salted", 42 => "ruby_swirl",
        49 => "caramel_swirl", 56 => "rainbow_swirl"
      }

      # Find the base cream type
      cream = "vanilla"
      cream_types.each do |form_num, cream_name|
        if pkmn.form >= form_num
          cream = cream_name
        end
      end

      add_feature(pkmn, {
        "cobblemon:feature_id" => "cream",
        "cream" => cream
      })

      # Sweet decoration based on form offset within cream type
      sweet_offset = pkmn.form % 7
      sweets = { 0 => "strawberry", 1 => "berry", 2 => "love", 3 => "star", 4 => "clover", 5 => "flower", 6 => "ribbon" }
      sweet = sweets[sweet_offset] || "strawberry"

      add_feature(pkmn, {
        "cobblemon:feature_id" => "decoration",
        "decoration" => sweet
      })
    end

    # Flabébé/Floette/Florges - Flower colors
    if pkmn.species == :FLABEBE || pkmn.species == :FLOETTE || pkmn.species == :FLORGES
      colors = { 0 => "red", 1 => "yellow", 2 => "orange", 3 => "blue", 4 => "white", 5 => "eternal" }
      color = colors[pkmn.form] || "red"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "flower",
        "flower" => color
      })
    end

    # Dudunsparce - Segment count
    if pkmn.species == :DUDUNSPARCE
      segments = pkmn.form == 1 ? "three-segment" : "two-segment"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "landsnake_form",
        "landsnake_form" => segments
      })
    end

    # Maushold - Family size
    if pkmn.species == :MAUSHOLD
      family = pkmn.form == 1 ? "three" : "four"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "maushold_family",
        "maushold_family" => family
      })
    end

    # Squawkabilly - Plumage colors
    if pkmn.species == :SQUAWKABILLY
      plumages = { 0 => "green", 1 => "blue", 2 => "yellow", 3 => "white" }
      plumage = plumages[pkmn.form] || "green"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "squawkabilly_color",
        "squawkabilly_color" => plumage
      })
    end

    # Tatsugiri - Form styles
    if pkmn.species == :TATSUGIRI
      styles = { 0 => "curly", 1 => "droopy", 2 => "stretchy" }
      style = styles[pkmn.form] || "curly"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "tatsugiri_texture",
        "tatsugiri_texture" => style
      })
    end

    # # Gimmighoul - Chest vs Roaming
    # if pkmn.species == :GIMMIGHOUL
    #   gimmighoul_form = pkmn.form == 1 ? "roaming" : "chest"
    #   add_feature(pkmn, {
    #     "cobblemon:feature_id" => "gimmighoul_form",
    #     "gimmighoul_form" => gimmighoul_form
    #   })
    # end

    # Basculin - Stripe colors
    if pkmn.species == :BASCULIN
      stripes = { 0 => "red", 1 => "blue", 2 => "white" }
      stripe = stripes[pkmn.form] || "red"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "fish_stripes",
        "fish_stripes" => stripe
      })
    end

    # Burmy/Wormadam - Cloak types
    if pkmn.species == :BURMY || pkmn.species == :WORMADAM
      cloaks = { 0 => "plant", 1 => "sandy", 2 => "trash" }
      cloak = cloaks[pkmn.form] || "plant"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "bagworm_cloak",
        "bagworm_cloak" => cloak
      })
    end

    # Rotom - Appliance forms
    if pkmn.species == :ROTOM
      if pkmn.form > 0
        appliances = { 1 => "heat", 2 => "wash", 3 => "frost", 4 => "fan", 5 => "mow" }
        appliance = appliances[pkmn.form] || "none"
        add_feature(pkmn, {
          "cobblemon:feature_id" => "appliance",
          "appliance" => appliance
        })
      end
    end

    # Castform - Weather forms
    if pkmn.species == :CASTFORM
      if pkmn.form > 0
        weathers = { 1 => "sunny", 2 => "rainy", 3 => "snowy" }
        weather = weathers[pkmn.form] || "normal"
        add_feature(pkmn, {
          "cobblemon:feature_id" => "forecast_form",
          "forecast_form" => weather
        })
      end
    end

    # Deoxys - Forme changes
    if pkmn.species == :DEOXYS
      formes = { 0 => "normal", 1 => "attack", 2 => "defense", 3 => "speed" }
      forme = formes[pkmn.form] || "normal"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "meteorite_forme",
        "meteorite_forme" => forme
      })
    end

    # Tornadus/Thundurus/Landorus/Enamorus - Therian forms
    if pkmn.species == :TORNADUS || pkmn.species == :THUNDURUS || pkmn.species == :LANDORUS || pkmn.species == :ENAMORUS
      therian = pkmn.form == 1 ? "therian" : "incarnate"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "mirror_form",
        "mirror_form" => therian
      })
    end

    # Keldeo - Resolute form
    if pkmn.species == :KELDEO
      keldeo_form = pkmn.form == 1 ? "resolute" : "ordinary"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "sword_form",
        "sword_form" => keldeo_form
      })
    end

    # Zygarde - Cell forms
    if pkmn.species == :ZYGARDE
      zygarde_form = pkmn.form == 1 ? "10" : "50"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "percent_cells",
        "percent_cells" => zygarde_form
      })
    end

    # Hoopa - Unbound form
    if pkmn.species == :HOOPA
      hoopa_form = pkmn.form == 1 ? "unbound" : "confined"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "djinn_state",
        "djinn_state" => hoopa_form
      })
    end

    # Magearna - Original color
    if pkmn.species == :MAGEARNA
      magearna_color = pkmn.form == 1 ? "original" : "none"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "paint_color",
        "paint_color" => magearna_color
      })
    end

    # Urshifu - Fighting styles
    if pkmn.species == :URSHIFU
      urshifu_style = pkmn.form == 1 ? "rapid_strike" : "single_strike"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "wushu_style",
        "wushu_style" => urshifu_style
      })
    end

    # Zarude - Dada form
    if pkmn.species == :ZARUDE
      if pkmn.form == 1
        add_feature(pkmn, {
          "cobblemon:feature_id" => "rogue_cape",
          "rogue_cape" => "dada"
        })
      end
    end

    # Unown - Letter forms
    if pkmn.species == :UNOWN
      letters = {
        0 => "a", 1 => "b", 2 => "c", 3 => "d", 4 => "e", 5 => "f", 6 => "g",
        7 => "h", 8 => "i", 9 => "j", 10 => "k", 11 => "l", 12 => "m", 13 => "n",
        14 => "o", 15 => "p", 16 => "q", 17 => "r", 18 => "s", 19 => "t",
        20 => "u", 21 => "v", 22 => "w", 23 => "x", 24 => "y", 25 => "z",
        26 => "!", 27 => "?"
      }
      letter = letters[pkmn.form] || "a"
      add_feature(pkmn, {
        "cobblemon:feature_id" => "character",
        "character" => letter
      })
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