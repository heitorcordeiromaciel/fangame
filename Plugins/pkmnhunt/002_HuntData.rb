module PkmnHunt
  class HuntData

    DIFFICULTIES = [:EASY, :MEDIUM, :HARD].freeze

    attr_reader :difficulty, :species, :form, :nature, :poke_ball

    # difficulty - Symbol (:EASY, :MEDIUM, or :HARD)
    # species    - Symbol (e.g. :MEOWTH)
    # form       - Integer form index (e.g. 1 for Galarian Meowth; 0 = base)
    # nature     - Symbol or nil (e.g. :ADAMANT; nil for EASY)
    # poke_ball  - Symbol or nil (e.g. :POKEBALL; nil for EASY/MEDIUM)
    def initialize(difficulty, species, form = 0, nature = nil, poke_ball = nil)
      unless DIFFICULTIES.include?(difficulty)
        raise ArgumentError, "PkmnHunt: Unknown difficulty '#{difficulty}'"
      end
      @difficulty = difficulty
      @species    = species
      @form       = form || 0
      @nature     = nature
      @poke_ball  = poke_ball
    end

    # Returns a plain Hash — safe for Ruby's Marshal serializer.
    def to_h
      {
        :difficulty => @difficulty,
        :species    => @species,
        :form       => @form,
        :nature     => @nature,
        :poke_ball  => @poke_ball,
      }
    end

    # Reconstruct a HuntData from the Hash produced by to_h.
    def self.from_h(hash)
      new(hash[:difficulty], hash[:species], hash[:form], hash[:nature], hash[:poke_ball])
    end

    # Human-readable one-liner shown to the player during hunt display.
    def summary
      sp_data     = GameData::Species.get_species_form(@species, @form) rescue GameData::Species.get(@species) rescue nil
      species_name = sp_data ? sp_data.name : @species.to_s

      # Show the form name alongside the species name if this is not the base form.
      if @form && @form != 0
        form_name = sp_data ? sp_data.form_name : nil
        species_name = _INTL("{1} ({2})", species_name, form_name) if form_name && !form_name.empty?
      end

      parts = [_INTL("Species: {1}", species_name)]

      if @nature
        nature_name = GameData::Nature.exists?(@nature) \
          ? GameData::Nature.get(@nature).name \
          : @nature.to_s
        parts << _INTL("Nature: {1}", nature_name)
      end

      if @poke_ball
        ball_name = GameData::Item.exists?(@poke_ball) \
          ? GameData::Item.get(@poke_ball).name \
          : @poke_ball.to_s
        parts << _INTL("Ball: {1}", ball_name)
      end

      parts << _INTL("[{1}]", @difficulty)
      parts.join("  |  ")
    end

  end
end
