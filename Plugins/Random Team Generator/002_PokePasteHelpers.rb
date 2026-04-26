module PokemonHash
	
	# Converts JSON form into valid Pokemon Essentials form	
	def self.hash_to_form(species, form, features)
		case species
		when :MEOWTH
			case form
			when "alola" then 1
			when "galar" then 2
			else 0
			end

		when :RATTATA, :RATICATE, :SANDSHREW, :SANDSLASH, :VULPIX, :NINETALES, :DIGLETT, :DUGTRIO, :PERSIAN, :GEODUDE, :GRAVELER, :GOLEM, :GRIMER, :MUK, :EXEGGUTOR, :MAROWAK
			case form
			when "alola" then 1
			else 0
			end

		when :PONYTA, :RAPIDASH, :SLOWPOKE, :SLOWKING, :FARFETCHD, :WEEZING, :MRMIME, :ARTICUNO, :ZAPDOS, :MOLTRES, :CORSOLA, :ZIGZAGOON, :LINOONE, :DARUMAKA, :YAMASK, :STUNFISK
			case form
			when "galar" then 1
			else 0
			end

		when :GROWLITHE, :ARCANINE, :VOLTORB, :ELECTRODE, :TYPHLOSION, :QWILFISH, :SNEASEL, :SAMUROTT, :LILLIGANT, :ZORUA, :ZOROARK, :BRAVIARY, :SLIGGOO, :GOODRA, :AVALUGG, :DECIDUEYE
			case form
			when "hisui" then 1
			else 0
			end

		when :WOOPER
			case form
			when "paldean" then 1
			else 0
			end

		when :DARMANITAN
			case form
			when "normal" then 0
			when "galar" then 2
			else 0
			end

		when :SLOWBRO
			case form
			when "galar" then 1
			else 0
			end

		when :RAICHU
			case form
			when "alola" then 1
			else 0
			end

		when :KYUREM
			case form
			when "white" then 1
			when "black" then 2
			else 0
			end

		when :CASTFORM
			case form
			when "sunny" then 1
			when "rainy" then 2
			when "snowy" then 3
			else 0
			end

		when :DEOXYS
			case form
			when "attack" then 1
			when "defense" then 2
			when "speed" then 3
			else 0
			end

		when :BURMY, :WORMADAM
			case form
			when "sandy" then 1
			when "trash" then 2
			else 0
			end
		
		when :SHELLOS, :GASTRODON
			case form
			when "east" then 1
			else 0
			end

		when :ROTOM
			case form
			when "heat" then 1
			when "wash" then 2
			when "frost" then 3
			when "fan" then 4
			when "mow" then 5
			else 0
			end

		when :DEERLING, :SAWSBUCK
			case form
			when "summer" then 1
			when "autumn" then 2
			when "winter" then 3
			else 0
			end

		when :TORNADUS, :THUNDURUS, :LANDORUS, :ENAMORUS
			case form
			when "therian" then 1
			else 0
			end

		when :KELDEO
			case form
			when "resolute" then 1
			else 0
			end

		when :VIVILLON
			wing_feature = features.find { |f| f.is_a?(Hash) && f.key?("vivillon_wings") }
			case wing_feature ? wing_feature["vivillon_wings"] : nil
			when "continental" then 1
			when "elegant" then 2
			when "garden" then 3
			when "high-plains" then 4
			when "icy-snow" then 5
			when "jungle" then 6
			when "marine" then 7
			when "meadow" then 8
			when "modern" then 9
			when "monsoon" then 10
			when "ocean" then 11
			when "polar" then 12
			when "river" then 13
			when "sandstorm" then 14
			when "savanna" then 15
			when "sun" then 16
			when "tundra" then 17
			when "fancy" then 18
			when "poke-ball" then 19
			else 0
			end

		when :FURFROU
			case form
			when "heart" then 1
			when "star" then 2
			when "diamond" then 3
			when "debutante" then 4
			when "matron" then 5
			when "dandy" then 6
			when "la_reine" then 7
			when "kabuki" then 8
			when "pharaoh" then 9
			else 0
			end

		when :MEOWSTIC
			case form
			when "female" then 1
			else 0
			end

		when :PUMPKABOO, :GOURGEIST
			case form
			when "average" then 1
			when "large" then 2
			when "super" then 3
			else 0
			end

		when :ZYGARDE
			case form	
			when "10-percent" then 1
			else 0
			end

		when :HOOPA
			case form
			when "unbound" then 1
			else 0
			end

		when :ORICORIO
			case form
			when "pom_pom" then 1
			when "pa'u" then 2
			when "sensu" then 3
			else 0
			end
			
		when :LYCANROC
			case form
			when "midnight" then 1
			when "dusk" then 2
			else 0
			end

		when :MINIOR
			color_feature = features.find { |f| f.is_a?(Hash) && f.key?("core_color") }
			case color_feature ? color_feature["core_color"] : nil
			when "red" then 7
			when "orange" then 8
			when "yellow" then 9
			when "green" then 10
			when "blue" then 11
			when "indigo" then 12
			when "violet" then 13
			else 0
			end

		when :NECROZMA
			case form
			when "dusk" then 1
			when "dawn" then 2
			else 0
			end

		when :MAGEARNA
			case form
			when "original" then 1
			else 0
			end

		when :TOXTRICITY
			case form
			when "low_key" then 1
			else 0
			end

		when :INDEEDEE
			case form
			when "female" then 1
			else 0
			end

		when :URSHIFU
			case form
			when "rapid_strike" then 1
			else 0
			end

		when :ZARUDE
			case form
			when "dada" then 1
			else 0
			end

		when :OINKOLOGNE
			case form
			when "female" then 1
			else 0
			end
			
		when :URSALUNA
			case form
			when "bloodmoon" then 1
			else 0
			end

		when :CHERRIM
			case form
			when "sunshine" then 1
			else 0
			end

		when :TAUROS
			case form
			when "paldeacombat" then 1
			when "paldeablaze" then 2
			when "paldeaaqua" then 3
			else 0
			end

		when :CLAUNCHER, :CLAWITZER
			0

		when :BASCULIN
			case form
			when "blue" then 1
			when "white" then 2
			else 0
			end

		when :ALCREMIE
			case form
			when "ruby" then 7
			when "match" then 14
			when "mint" then 21
			when "lemon" then 28
			when "salted" then 35
			when "ruby_swirl" then 42
			when "caramel_swirl" then 49
			when "rainbow_swirl" then 56
			else 0
			end

		when :FLABEBE, :FLOETTE, :FLORGES
			case form
			when "yellow" then 1
			when "orange" then 2
			when "blue" then 3
			when "white" then 4
			when "eternal" then 5
			else 0
			end

		when :CALYREX
			case form
			when "ice" then 1
			when "shadow" then 2
			else 0
			end

		when :DUDUNSPARCE
			case form
			when "threesegment" then 1
			else 0
			end

		when :SINISTEA, :POLTEAGEIST
			tea_type = features.find { |f| f.is_a?(Hash) && f.key?("tea_authenticity") }
			case tea_type ? tea_type["tea_authenticity"] : nil
			when "antique" then 1
			else 0
			end

		when :MAUSHOLD
			case form
			when "three" then 1
			else 0
			end

		when :UNOWN
			case form
			when "b" then 1
			when "c" then 2
			when "d" then 3
			when "e" then 4
			when "f" then 5
			when "g" then 6
			when "h" then 7
			when "i" then 8
			when "j" then 9
			when "k" then 10
			when "l" then 11
			when "m" then 12
			when "n" then 13
			when "o" then 14
			when "p" then 15
			when "q" then 16
			when "r" then 17
			when "s" then 18
			when "t" then 19
			when "u" then 20
			when "v" then 21
			when "w" then 22
			when "x" then 23
			when "y" then 24
			when "z" then 25
			when "!" then 26
			when "?" then 27
			else 0
			end


		when :SQUAWKABILLY
			case form
			when "blue" then 1
			when "yellow" then 2
			when "gray" then 3
			else 0
			end

		when :TATSUGIRI
			case form
			when "droopy" then 1
			when "stretchy" then 2
			else 0
			end

		when :GIMMIGHOUL
			case form
			when "roaming" then 1
			else 0
			end
		else
			0
		end
	end

	# Converts Pokemon Essentials Gender into valid JSON Gender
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

	# Helper for getting Ability name
	def self.get_ability_name(ability)
		name = GameData::Ability.get(ability).id
		idx = name.downcase
		return idx
	end

	# Helper for getting Ability Index
	def self.get_ability_index(species, ability_name)
		return nil unless ability_name && species

		ability_sym = case ability_name
					when Symbol
						ability_name
					when String
						ability_name.to_sym
					when GameData::Ability
						ability_name.id
					else
						return nil
					end

		sp_data = GameData::Species.get(species)

		sp_data.abilities.each_with_index do |a, i|
		return i if a == ability_sym
		end

		sp_data.hidden_abilities.each_with_index do |a, i|
		return i + 2 if a == ability_sym
		end

		nil
	end

	# Converts JSON Gender into Pokemon Essentials Gender
	def self.pokemon_gender_from_hash(hashGender)
		case hashGender
		when "MALE"
			hashGender = 0
		when "FEMALE"
			hashGender = 1
		when "GENDERLESS"
			hashGender = 2
		end
	end

	# Converts JSON Ability into Essentials Ability Index
	def self.hash_to_ability(species, abilityHash)
		ability_sym = abilityHash.upcase.to_sym
		idx = get_ability_index(species, ability_sym)
		return idx
	end

end