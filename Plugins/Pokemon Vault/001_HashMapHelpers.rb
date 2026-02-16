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

	# Converts Pokemon Essentials form into valid JSON form
	def self.form_to_hash(species, formHash)
		form = formHash
		case species
		when :ARON, :LAIRON, :AGGRON
			"normal"

		when :MEOWTH
			case form
			when 1 then "alola"
			when 2 then "galar"
			else "normal"
			end

		when :RATTATA, :RATICATE, :SANDSHREW, :SANDSLASH, :VULPIX, :NINETALES, :DIGLETT, :DUGTRIO, :PERSIAN, :GEODUDE, :GRAVELER, :GOLEM, :GRIMER, :MUK, :EXEGGUTOR, :MAROWAK
			case form
			when 1 then "alola"
			else "normal"
			end

		when :PONYTA, :RAPIDASH, :SLOWPOKE, :SLOWKING, :FARFETCHD, :WEEZING, :MRMIME, :ARTICUNO, :ZAPDOS, :MOLTRES, :CORSOLA, :ZIGZAGOON, :LINOONE, :DARUMAKA, :YAMASK, :STUNFISK
			case form
			when 1 then "galar"
			else "normal"
			end

		when :GROWLITHE, :ARCANINE, :VOLTORB, :ELECTRODE, :TYPHLOSION, :QWILFISH, :SNEASEL, :SAMUROTT, :LILLIGANT, :ZORUA, :ZOROARK, :BRAVIARY, :SLIGGOO, :GOODRA, :AVALUGG, :DECIDUEYE
			case form
			when 1 then "hisui"
			else "normal"
			end

		when :WOOPER
			case form
			when 1 then "paldean"
			else "normal"
			end

		when :DARMANITAN
			case form
			when 1 then "normal"
			when 2 then "galar"
			when 3 then "galar"
			else "normal"
			end

		when :SLOWBRO
			case form
			when 1 then "galar"
			else "normal"
			end

		when :RAICHU
			case form
			when 1 then "alola"
			else "normal"
			end

		when :KYUREM
			case form
			when 1 then "white"
			when 2 then "black"
			else "none"
			end

		when :CASTFORM
			case form
			when 1 then "sunny"
			when 2 then "rainy"
			when 3 then "snowy"
			else "normal"
			end

		when :DEOXYS
			case form
			when 1 then "attack"
			when 2 then "defense"
			when 3 then "speed"
			else "normal"
			end

		when :BURMY, :WORMADAM
			case form
			when 1 then "sandy"
			when 2 then "trash"
			else "plant"
			end
		
		when :SHELLOS, :GASTRODON
			case form
			when 1 then "east"
			else "west"
			end

		when :ROTOM
			case form
			when 1 then "heat"
			when 2 then "wash"
			when 3 then "frost"
			when 4 then "fan"
			when 5 then "mow"
			else "none"
			end

		when :DEERLING, :SAWSBUCK
			case form
			when 1 then "summer"
			when 2 then "autumn"
			when 3 then "winter"
			else "spring"
			end

		when :TORNADUS, :THUNDURUS, :LANDORUS, :ENAMORUS
			case form
			when 1 then "therian"
			else "incarnate"
			end

		when :KELDEO
			case form
			when 1 then "resolute"
			else "ordinary"
			end

		when :VIVILLON
			case form
			when 1 then "continental"
			when 2 then "elegant"
			when 3 then "garden"
			when 4 then "high-plains"
			when 5 then "icy-snow"
			when 6 then "jungle"
			when 7 then "marine"
			when 8 then "meadow"
			when 9 then "modern"
			when 10 then "monsoon"
			when 11 then "ocean"
			when 12 then "polar"
			when 13 then "river"
			when 14 then "sandstorm"
			when 15 then "savanna"
			when 16 then "sun"
			when 17 then "tundra"
			when 18 then "fancy"
			when 19 then "poke-ball"
			else "archipelago"
			end

		when :FURFROU
			case form
			when 1 then "heart"
			when 2 then "star"
			when 3 then "diamond"
			when 4 then "debutante"
			when 5 then "matron"
			when 6 then "dandy"
			when 7 then "la_reine"
			when 8 then "kabuki"
			when 9 then "pharaoh"
			else "natural"
			end

		when :MEOWSTIC
			case form
			when 1 then "female"
			else "male"
			end

		when :PUMPKABOO, :GOURGEIST
			case form
			when 1 then "average"
			when 2 then "large"
			when 3 then "super"
			else "small"
			end

		when :ZYGARDE
			case form	
			when 1 then "10-percent"
			else "50-percent"
			end

		when :HOOPA
			case form
			when 1 then "unbound"
			else "confined"
			end

		when :ORICORIO
			case form
			when 1 then "pom_pom"
			when 2 then "pa'u"
			when 3 then "sensu"
			else "baile"
			end
			
		when :LYCANROC
			case form
			when 1 then "midnight"
			when 2 then "dusk"
			else "midday"
			end

		when :MINIOR
			case form
			when 7 then "red"
			when 8 then "orange"
			when 9 then "yellow"
			when 10 then "green"
			when 11 then "blue"
			when 12 then "indigo"
			when 13 then "violet"
			else "meteor"
			end

		when :NECROZMA
			case form
			when 1 then "dusk"
			when 2 then "dawn"
			else "none"
			end

		when :MAGEARNA
			case form
			when 1 then "original"
			else "none"
			end

		when :TOXTRICITY
			case form
			when 1 then "low_key"
			else "amped"
			end

		when :INDEEDEE
			case form
			when 1 then "female"
			else "male"
			end

		when :URSHIFU
			case form
			when 1 then "rapid_strike"
			else "single_strike"
			end

		when :ZARUDE
			case form
			when 1 then "dada"
			else "none"
			end

		when :OINKOLOGNE
			case form
			when 1 then "female"
			else "male"
			end
			
		when :URSALUNA
			case form
			when 1 then "bloodmoon"
			else "normal"
			end

		when :CHERRIM
			case form
			when 1 then "sunshine"
			else "overcast"
			end

		when :TAUROS
			case form
			when 1 then "paldeacombat"
			when 2 then "paldeablaze"
			when 3 then "paldeaaqua"
			else "normal"
			end

		when :CLAUNCHER, :CLAWITZER
			"left"

		when :BASCULIN
			case form
			when 1 then "blue"
			when 2 then "white"
			else "red"
			end

		when :ALCREMIE
			case form
			when 7, 8, 9, 10, 11, 12, 13 then "ruby"
			when 14, 15, 16, 17, 18, 19, 20 then "matcha"
			when 21, 22, 23, 24, 25, 26, 27 then "mint"
			when 28, 29, 30, 31, 32, 33, 34 then "lemon"
			when 35, 36, 37, 38, 39, 40, 41 then "salted"
			when 42, 43, 44, 45, 46, 47, 48 then "ruby_swirl"
			when 49, 50, 51, 52, 53, 54, 55 then "caramel_swirl"
			when 56, 57, 58, 59, 60, 61, 62 then "rainbow_swirl"
			else "vanilla"
			end

		when :FLABEBE, :FLOETTE, :FLORGES
			case form
			when 1 then "yellow"
			when 2 then "orange"
			when 3 then "blue"
			when 4 then "white"
			when 5 then "eternal"
			else "red"
			end

		when :CALYREX
			case form
			when 1 then "ice"
			when 2 then "shadow"
			else "none"
			end

		when :DUDUNSPARCE
			case form
			when 1 then "threesegment"
			else "twosegment"
			end

		when :SINISTEA, :POLTEAGEIST
			case form
			when 1 then "antique"
			else "phony"
			end

		when :MAUSHOLD
			case form
			when 1 then "three"
			else "four"
			end

		when :UNOWN
			case form
			when 1 then "b"
			when 2 then "c"
			when 3 then "d"
			when 4 then "e"
			when 5 then "f"
			when 6 then "g"
			when 7 then "h"
			when 8 then "i"
			when 9 then "j"
			when 10 then "k"
			when 11 then "l"
			when 12 then "m"
			when 13 then "n"
			when 14 then "o"
			when 15 then "p"
			when 16 then "q"
			when 17 then "r"
			when 18 then "s"
			when 19 then "t"
			when 20 then "u"
			when 21 then "v"
			when 22 then "w"
			when 23 then "x"
			when 24 then "y"
			when 25 then "z"
			when 26 then "!"
			when 27 then "?"
			else "a"
			end

		when :SQUAWKABILLY
			case form
			when 1 then "blue"
			when 2 then "yellow"
			when 3 then "gray"
			else "green"
			end

		when :TATSUGIRI
			case form
			when 1 then "droopy"
			when 2 then "stretchy"
			else "curly"
			end

		when :GIMMIGHOUL
			case form
			when 1 then "roaming"
			else nil
			end
		else
			"normal"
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

	# Converts Tera Type into JSON
	def self.tera_to_hash(tera)
		teraFilter = tera.to_s.downcase
	  cTera = "cobblemon:#{teraFilter}"
		return cTera
	end

	# Converts Nature into JSON
	def self.nature_to_hash(nature)
		return "cobblemon:serious" unless nature
		nature_id = nature.is_a?(GameData::Nature) ? nature.id : nature.to_s
		"cobblemon:#{nature_id.to_s.downcase}"
	end

	# Converts Pokeballs into JSON
	def self.ball_to_hash(ball)
		str = ball.to_s.downcase       
		str = str.sub(/ball$/, '_ball') unless str.include?("_ball")
		"cobblemon:#{str}"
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

	# Finds out if ball is valid and formats into symbol, Strange Ball for non-valid balls
	VALID_BALLS = [:POKEBALL, :GREATBALL, :ULTRABALL, :MASTERBALL]
	def self.ball_parser(ballHash)
		ball_str = ballHash.to_s.split(":").last.upcase.gsub("_", "")
		ball_sym = ball_str.to_sym
		return VALID_BALLS.include?(ball_sym) ? ball_sym : :STRANGEBALL
	end
end