module PokemonHash
  def self.feature_to_hash(feature, form)
    case form
    when :alola
      {
        "alolan" => 1
        "cobblemon:feature_id" => "alolan"
      }
    when :galar
      {
        "cobblemon:feature_id" => "galarian"
        "galarian" => 1
      }
    when :hisui
      {
        "cobblemon:feature_id" => "hisuian"
        "hisuian" => 1
      }
    end

    pkmn.features.push(feature_to_hash(pkmn.species, pkmn.form))
    return pkmn.features
  end

  def self.fusionHandler(pkmn)
    pkmnGender = pokemon_gender_to_hash(pkmn)
    return nil unless pkmn
    {
      "fusion_pokemon" => {
        "HeldItemVisible" => 1,
        "Tradeable" => pkmn.cannot_trade || true,
        "PersistentData" => pkmn.persistent_data,
        "Gender" => pkmnGender,
        "HealingTimer" => -1,
        "Friendship" => pkmn.happiness,
        "GmaxFactor" => pkmn.gmax_factor,
        "CaughtBall" => ball_to_hash(pkmn.poke_ball) || "cobblemon:poke_ball",
        "ScaleModifier" => 1,
        "Features" => pkmn.features,
        "FormId" => pkmn.form,
        "UUID" => pkmn.cobblemon_uuid || [pkmn.personalID,pkmn.personalID,pkmn.personalID,pkmn.personalID],
        "Shiny" => pkmn.shiny?,
        "Species" => "cobblemon:#{pkmn.species.to_s.downcase}",
        "cobblemon:data_version" => 2,
        "Ability" => {
          "AbilityName" => get_ability_name(pkmn.ability),
          "AbilityIndex" => get_ability_index(pkmn.species, pkmn.ability)
        },
        "Nature" => nature_to_hash(pkmn.nature) || "cobblemon:serious",
        "BenchedMoves" => [],
          "EVs" => {
            "cobblemon:defence" => pkmn.ev[:DEFENSE] || 0,
            "cobblemon:hp" => pkmn.ev[:HP] || 0,
            "cobblemon:special_defence" => pkmn.ev[:SPECIAL_DEFENSE] || 0,
            "cobblemon:attack" => pkmn.ev[:ATTACK] || 0,
            "cobblemon:special_attack" => pkmn.ev[:SPECIAL_ATTACK] || 0,
            "cobblemon:speed" => pkmn.ev[:SPEED] || 0
          },
        "PokemonOriginalTrainerType" => pkmn.ot_type || "NPC",
        "Health" => pkmn.hp,
        "TeraType" => tera_to_hash(pkmn.tera_type) || tera_to_hash(pkmn.types[0]),
        "MoveSet" => pkmn.moves.compact.map do |m|
          {
            "MoveName" => m.id.to_s.downcase,
            "MovePP" => m.pp || 0,
            "RaisedPPStages" => 0
          }
        end,
        "IVs" => {
          "HyperTrained" => {},
          "Base" => {
            "cobblemon:special_attack" => pkmn.iv[:SPECIAL_ATTACK] || 0,
            "cobblemon:defence" => pkmn.iv[:DEFENSE] || 0,
            "cobblemon:attack" => pkmn.iv[:ATTACK] || 0,
            "cobblemon:hp" => pkmn.iv[:HP] || 0,
            "cobblemon:speed" => pkmn.iv[:SPEED] || 0,
            "cobblemon:special_defence" => pkmn.iv[:SPECIAL_DEFENSE] || 0
          }
        },
        "FaintedTimer" => -1,
        "DmaxLevel" => pkmn.dynamax_lvl,
        "HeldItemDroppableByAI" => 1,
        "Evolutions" => {
          "progress" => [],
          "pending" => []
        },
        "PokemonOriginalTrainer" => pkmn.owner.name.to_s,
        "Experience" => pkmn.exp || 0,
        "Level" => pkmn.level
      }
    }
  end
end