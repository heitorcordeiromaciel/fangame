module PokemonHash

  def self.pokemon_to_hash(pkmn, slot = 0)
		pkmnGender = pokemon_gender_to_hash(pkmn)
		form_features_builder(pkmn)
    uuid_saver(pkmn)
		return nil unless pkmn
        {
          "BenchedMoves" => [],
          "ScaleModifier" => 1.0,
          "Shiny" => pkmn.shiny?,
          "Ability" => {
            "AbilityName" => get_ability_name(pkmn.ability),
            "AbilityIndex" => get_ability_index(pkmn.species, pkmn.ability)
          },
          "Gender" => pkmnGender,
          "IVs" => {
            "Base" => {
              "cobblemon:hp" => pkmn.iv[:HP] || 0,
              "cobblemon:attack" => pkmn.iv[:ATTACK] || 0,
              "cobblemon:defence" => pkmn.iv[:DEFENSE] || 0,
              "cobblemon:special_attack" => pkmn.iv[:SPECIAL_ATTACK] || 0,
              "cobblemon:special_defence" => pkmn.iv[:SPECIAL_DEFENSE] || 0,
              "cobblemon:speed" => pkmn.iv[:SPEED] || 0
            },
            "HyperTrained" => {}
          },
          "EVs" => {
            "cobblemon:defence" => pkmn.ev[:DEFENSE] || 0,
            "cobblemon:hp" => pkmn.ev[:HP] || 0,
            "cobblemon:special_defence" => pkmn.ev[:SPECIAL_DEFENSE] || 0,
            "cobblemon:attack" => pkmn.ev[:ATTACK] || 0,
            "cobblemon:special_attack" => pkmn.ev[:SPECIAL_ATTACK] || 0,
            "cobblemon:speed" => pkmn.ev[:SPEED] || 0
          },
          "MoveSet" => pkmn.moves.compact.map do |m|
            {
              "MoveName" => m.id.to_s.downcase,
              "MovePP" => m.pp || 0,
              "RaisedPPStages" => 0
            }
          end,
          "Level" => pkmn.level,
          "Experience" => pkmn.exp || 0,
          "Friendship" => pkmn.happiness || 50,
          "Health" => pkmn.hp || 0,
          "UUID" => pkmn.cobblemon_uuid || [pkmn.personalID,pkmn.personalID,pkmn.personalID,pkmn.personalID],
          "Species" => "cobblemon:#{pkmn.species.to_s.downcase}",
          "FormId" => form_to_hash(pkmn.species, pkmn.form),
          "Nickname" => pkmn.name,
          "TeraType" => tera_to_hash(pkmn.tera_type) || tera_to_hash(pkmn.types[0]),
          "DmaxLevel" => pkmn.dynamax_lvl,
          "GmaxFactor" => pkmn.gmax_factor,
          "Tradeable" => pkmn.cannot_trade || true,
          "PersistentData" => pkmn.persistent_data,
          "HealingTimer" => -1,
          "Evolutions" => { "pending" => [], "progress" => [] },
          "Nature" => nature_to_hash(pkmn.nature) || "cobblemon:serious",
          "CaughtBall" => ball_to_hash(pkmn.poke_ball) || "cobblemon:poke_ball",
          "FaintedTimer" => -1,
					"Features" => pkmn.features,
          "HeldItemVisible" => true,
          "HeldItemDroppableByAI" => true,
          "PokemonOriginalTrainerType" => pkmn.ot_type || "NPC",
          "PokemonOriginalTrainer" => pkmn.owner.name.to_s,
          "cobblemon:data_version" => 2,
          "Slot" => slot
        }
  end

  def self.hash_to_pokemon(hash)
    return nil unless hash
    species_sym = hash["Species"].to_s.split(":").last.upcase.to_sym
    pkmn = Pokemon.new(species_sym, hash["Level"])
    pkmn.name       = hash["Nickname"] || nil
    pkmn.gender     = pokemon_gender_from_hash(hash["Gender"])
    pkmn.shiny      = hash["Shiny"]
    # Cobblemon Persistent data
    pkmn.cobblemon_uuid = hash["UUID"]
    pkmn.persistent_data = hash["PersistentData"]
    pkmn.features = hash["Features"]
    pkmn.form       = hash_to_form(species_sym, hash["FormId"], pkmn.features)
    pkmn.item       = nil
    pkmn.moves      = (hash["MoveSet"] || []).map do |m|
                        Pokemon::Move.new(m["MoveName"].upcase.to_sym)
                      end
    # Convert Cobblemon IVs
    ivs = hash.dig("IVs", "Base") || {}
    pkmn.iv[:HP] = ivs["cobblemon:hp"] || 0
    pkmn.iv[:ATTACK] = ivs["cobblemon:attack"] || 0
    pkmn.iv[:DEFENSE] = ivs["cobblemon:defence"] || 0
    pkmn.iv[:SPECIAL_ATTACK] = ivs["cobblemon:special_attack"] || 0
    pkmn.iv[:SPECIAL_DEFENSE] = ivs["cobblemon:special_defence"] || 0
    pkmn.iv[:SPEED] = ivs["cobblemon:speed"] || 0


    # Convert EVs
    evs = hash["EVs"] || {}
    pkmn.ev[:HP] = evs["cobblemon:hp"] || 0
    pkmn.ev[:ATTACK] = evs["cobblemon:attack"] || 0
    pkmn.ev[:DEFENSE] = evs["cobblemon:defence"] || 0
    pkmn.ev[:SPECIAL_ATTACK] = evs["cobblemon:special_attack"] || 0
    pkmn.ev[:SPECIAL_DEFENSE] = evs["cobblemon:special_defence"] || 0
    pkmn.ev[:SPEED] = evs["cobblemon:speed"] || 0

    # Optional fields
    pkmn.nature = hash["Nature"].to_s.split(":").last.upcase.to_sym
    pkmn.level      = hash["Level"]
    pkmn.happiness = hash["Friendship"] || 50
    pkmn.exp        = hash["Experience"] || 0
    pkmn.hp         = hash["Health"] || 0
    tera_sym = hash["TeraType"].to_s.split(":").last.upcase.to_sym
    pkmn.tera_type  = tera_sym
    pkmn.gmax_factor = hash["GmaxFactor"]
    pkmn.dynamax_lvl = hash["DmaxLevel"]
    abilityHash = hash["Ability"]
    pkmn.ability_index = hash_to_ability(species_sym, abilityHash["AbilityName"])
    pkmn.poke_ball = ball_parser(hash["CaughtBall"])
    pkmn.owner.name = hash["PokemonOriginalTrainer"]
    pkmn.ot_type = hash["PokemonOriginalTrainerType"]
    pkmn.personalID = hash.dig("PersistentData", "ESSENTIALSID") || (hash["UUID"].is_a?(Array) ? hash["UUID"][0] : 0)
    
    pkmn
    return pkmn
  end

end