module PokemonHash
	def self.pokemon_gender_to_hash(pkmn)
		case pkmn.gender
		when 0
			pkmn.gender = "MALE"	
		when 1
			pkmn.gender = "FEMALE"
		when 2
			pkmn.gender = "GENDERLESS"
		end
	end

	def self.get_ability_name(ability)
		name = GameData::Ability.get(ability).id
		idx = name.downcase
		return idx
	end

  def self.get_ability_index(pkmn, ability_input)
    return nil unless ability_input && pkmn

    ability_sym = case ability_input
                  when Symbol
                    ability_input
                  when String
                    ability_input.to_sym
                  when GameData::Ability
                    ability_input.id
                  else
                    return nil
                  end

    sp_data = GameData::Species.get(pkmn)

    sp_data.abilities.each_with_index do |a, i|
      return i if a == ability_sym
    end

    sp_data.hidden_abilities.each_with_index do |a, i|
      return i + 2 if a == ability_sym
    end

    nil
  end

	def self.form_to_hash(species, form)
		case form
		when 0
			"normal"
		when 1
			alola_species = [:VULPIX, :NINETALES, :SANDSHREW, :SANDSLASH, :MEOWTH, :PERSIAN]
			if alola_species.include?(species)
				"alola"
			else
				"galar"
			end
		when 2
			"galar"
		else
			"normal"
		end
	end

	def self.tera_to_hash(tera)
		teraFilter = tera.to_s.downcase
	  cTera = "cobblemon:#{teraFilter}"
		return cTera
	end

	def self.nature_to_hash(nature)
		return "cobblemon:serious" unless nature
		nature_id = nature.is_a?(GameData::Nature) ? nature.id : nature.to_s
		"cobblemon:#{nature_id.to_s.downcase}"
	end

	def self.ball_to_hash(ball)
		str = ball.to_s.downcase       
		str = str.sub(/ball$/, '_ball')
		"cobblemon:#{str}"
	end

  def self.pokemon_to_hash(pkmn, slot = 0)
		pkmnGender = pokemon_gender_to_hash(pkmn)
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
              "cobblemon:hp" => pkmn.iv[:hp] || 0,
              "cobblemon:attack" => pkmn.iv[:attack] || 0,
              "cobblemon:defence" => pkmn.iv[:defense] || 0,
              "cobblemon:special_attack" => pkmn.iv[:sp_attack] || 0,
              "cobblemon:special_defence" => pkmn.iv[:sp_defense] || 0,
              "cobblemon:speed" => pkmn.iv[:speed] || 0
            },
            "HyperTrained" => {}
          },
          "EVs" => {
            "cobblemon:defence" => pkmn.ev[:defense] || 0,
            "cobblemon:hp" => pkmn.ev[:hp] || 0,
            "cobblemon:special_defence" => pkmn.ev[:sp_defense] || 0,
            "cobblemon:attack" => pkmn.ev[:attack] || 0,
            "cobblemon:special_attack" => pkmn.ev[:sp_attack] || 0,
            "cobblemon:speed" => pkmn.ev[:speed] || 0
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
          "UUID" => [0,0,0,0],
          "Species" => "cobblemon:#{pkmn.species.to_s.downcase}",
          "FormId" => form_to_hash(pkmn.species, pkmn.form),
          "TeraType" => tera_to_hash(pkmn.tera_type) || tera_to_hash(pkmn.types[0]),
          "DmaxLevel" => 0,
          "GmaxFactor" => pkmn.gmax_factor,
          "Tradeable" => true,
          "PersistentData" => {},
          "HealingTimer" => -1,
          "Evolutions" => { "pending" => [], "progress" => [] },
          "Nature" => nature_to_hash(pkmn.nature) || "cobblemon:serious",
          "CaughtBall" => ball_to_hash(pkmn.poke_ball) || "cobblemon:poke_ball",
          "FaintedTimer" => -1,
					"Features" => [
						{
							"blocks_traveled" => 0,
							"cobblemon_feature_id" => "blocks_traveled"
						}
					],
          "HeldItemVisible" => true,
          "HeldItemDroppableByAI" => true,
          "PokemonOriginalTrainerType" => "NPC",
          "PokemonOriginalTrainer" => pkmn.owner.name.to_s,
          "cobblemon:data_version" => 2,
          "Slot" => slot
        }
  end

	def self.pokemon_gender_from_hash(pkmn)
		case pkmn.gender
		when "MALE"
			pkmn.gender = 0
		when "FEMALE"
			pkmn.gender = 1
		when "GENDERLESS"
			pkmn.gender = 2
		end
	end

  def self.hash_to_pokemon(hash)
		pkmnGender = pokemon_gender_from_hash(pkmn)
    return nil unless hash
    pkmn = Pokemon.new(hash["Species"], hash["Level"])
    pkmn.name       = hash["Name"] || hash["Species"] # fallback to species
    pkmn.gender     = pkmnGender
    pkmn.shiny      = hash["Shiny"]
    pkmn.form       = hash["FormId"]
    pkmn.item       = hash["HeldItem"] # may need conversion to your Item class
    pkmn.moves      = (hash["MoveSet"] || []).map do |m|
                        Pokemon::Move.new(m["MoveName"])
                      end
    # Convert Cobblemon IVs
    ivs = hash.dig("IVs", "Base") || {}
    pkmn.iv = {
      hp: ivs["cobblemon:hp"] || 0,
      attack: ivs["cobblemon:attack"] || 0,
      defense: ivs["cobblemon:defence"] || 0,
      sp_attack: ivs["cobblemon:special_attack"] || 0,
      sp_defense: ivs["cobblemon:special_defence"] || 0,
      speed: ivs["cobblemon:speed"] || 0
    }

    # Convert EVs
    evs = hash["EVs"] || {}
    pkmn.ev = {
      hp: evs["cobblemon:hp"] || 0,
      attack: evs["cobblemon:attack"] || 0,
      defense: evs["cobblemon:defence"] || 0,
      sp_attack: evs["cobblemon:special_attack"] || 0,
      sp_defense: evs["cobblemon:special_defence"] || 0,
      speed: evs["cobblemon:speed"] || 0
    }

    # Optional fields
    pkmn.level      = hash["Level"]
    pkmn.happiness = hash["Friendship"] || 50
    pkmn.exp        = hash["Experience"] || 0
    pkmn.hp         = hash["Health"] || 0

    pkmn
    return pkmn
  end

end