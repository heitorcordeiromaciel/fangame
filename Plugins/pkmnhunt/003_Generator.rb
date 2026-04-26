module PkmnHunt
  module Generator

    # Returns a new HuntData.
    # difficulty - optional Symbol (:EASY, :MEDIUM, :HARD).
    #              If nil, difficulty is chosen via weighted random roll.
    def self.generate(difficulty = nil)
      diff             = difficulty || weighted_random_difficulty
      species, form    = random_species_and_form
      nature           = diff == :EASY ? nil : random_nature
      poke_ball        = diff == :HARD ? random_poke_ball : nil

      PkmnHunt.debug_log("Generated hunt - diff=#{diff} species=#{species} form=#{form} nature=#{nature} ball=#{poke_ball}")

      HuntData.new(diff, species, form, nature, poke_ball)
    end

    # ---------------------------------------------------------------------------
    # Private helpers
    # ---------------------------------------------------------------------------

    def self.weighted_random_difficulty
      weights    = Config::DIFFICULTY_WEIGHTS
      total      = weights.values.inject(0) { |sum, n| sum + n }
      roll       = rand(total)
      cumulative = 0
      weights.each do |diff, weight|
        cumulative += weight
        return diff if roll < cumulative
      end
      :EASY
    end
    private_class_method :weighted_random_difficulty

    def self.random_species_and_form
      blacklist = Config::SPECIES_BLACKLIST

      if Config::REGIONAL_DEX_ONLY
        pool = regional_species_pool.reject { |sym| blacklist.include?(sym) }
        raise "PkmnHunt: No valid regional species after applying blacklist." if pool.empty?
        species = pool[rand(pool.length)]
        # REGIONAL_FORMS value can be an Integer or an Array of Integers.
        # Array() normalises both: nil -> [], 1 -> [1], [1,2] -> [1,2].
        forms = Array(Config::REGIONAL_FORMS[species])
        form  = forms.empty? ? 0 : forms[rand(forms.length)]
        [species, form]
      else
        # National dex pool — restrict to base forms only.
        candidates = GameData::Species.keys.select do |k|
          k.is_a?(Symbol) && GameData::Species.get(k).form == 0
        end
        candidates = candidates.reject { |sym| blacklist.include?(sym) }
        raise "PkmnHunt: No valid species available after applying blacklist." if candidates.empty?
        [candidates[rand(candidates.length)], 0]
      end
    end
    private_class_method :random_species_and_form

    def self.regional_species_pool
      # Data is compiled from PBS/regional_dexes.txt by 008_RegionalDexData.rb
      # and cached in GameData::RegionalDex::DATA — no file reads at runtime.
      GameData::RegionalDex.get(Config::REGIONAL_DEX_INDEX)
    end
    private_class_method :regional_species_pool

    def self.random_nature
      keys = GameData::Nature.keys
      keys[rand(keys.length)]
    end
    private_class_method :random_nature

    def self.random_poke_ball
      # Derives the ball pool from the game's own item database so that any
      # custom Poke Balls added by other plugins are automatically included.
      blacklist = Config::BALL_BLACKLIST
      balls = GameData::Item.keys.select { |sym| GameData::Item.get(sym).is_poke_ball? && !blacklist.include?(sym) }
      raise "PkmnHunt: No Poke Ball items found in GameData::Item." if balls.empty?
      balls[rand(balls.length)]
    end
    private_class_method :random_poke_ball

  end
end
