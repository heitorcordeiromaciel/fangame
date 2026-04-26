module PkmnHunt
  module Config

    # Relative probability for each difficulty when no difficulty is specified.
    # Higher = more likely. Values are summed and a weighted roll is performed.
    DIFFICULTY_WEIGHTS = {
      :EASY   => 50,
      :MEDIUM => 35,
      :HARD   => 15,
    }.freeze

    # Species Symbols that will never appear as hunt targets.
    # Add any legendary, mythical, or otherwise undesirable species here.
    # Example: :ARCEUS, :MEWTWO, :MEW
    SPECIES_BLACKLIST = [
      # Gen 1
      :ARTICUNO, :ZAPDOS, :MOLTRES, :MEWTWO, :MEW,
      # Gen 2
      :ENTEI, :RAIKOU, :SUICUNE, :LUGIA, :HOOH, :CELEBI,
      # Gen 3
      :REGIROCK, :REGICE, :REGISTEEL, :LATIOS, :LATIAS,
      :KYOGRE, :GROUDON, :RAYQUAZA, :JIRACHI, :DEOXYS,
      # Gen 4
      :UXIE, :AZELF, :MESPRIT, :DIALGA, :PALKIA, :GIRATINA,
      :HEATRAN, :REGIGIGAS, :CRESSELIA, :PHIONE, :MANAPHY,
      :DARKRAI, :SHAYMIN, :ARCEUS,
      # Gen 5
      :COBALION, :TERRAKION, :VIRIZION, :TORNADUS, :THUNDURUS,
      :RESHIRAM, :ZEKROM, :LANDORUS, :KYUREM,
      :VICTINI, :KELDEO, :MELOETTA, :GENESECT,
      # Gen 6
      :XERNEAS, :YVELTAL, :ZYGARDE, :DIANCIE, :HOOPA, :VOLCANION,
      # Gen 7
      :TYPENULL, :SILVALLY,
      :TAPUKOKO, :TAPULELE, :TAPUFINI, :TAPUBULU,
      :NIHILEGO, :BUZZWOLE, :PHEROMOSA, :XURKITREE, :CELESTEELA,
      :KARTANA, :GUZZLORD, :POIPOLE, :NAGANADEL, :STAKATAKA, :BLACEPHALON,
      :COSMOG, :COSMOEN, :LUNALA, :SOLGALEO, :NECROZMA,
      :MAGEARNA, :MARSHADOW, :ZERAORA, :MELTAN, :MELMETAL,
      # Gen 8
      :ZACIAN, :ZAMAZENTA, :ETERNATUS, :KUBFU, :URSHIFU,
      :REGIELEKI, :REGIDRAGO, :GLASTRIER, :SPECTRIER, :CALYREX,
      :ZARUDE, :ENAMORUS,
      # Gen 9
      :WOCHIEN, :CHIENPAO, :TINGLU, :CHIYU,
      :OKIDOGI, :MUNKIDORI, :FEZANDIPITI, :PECHARUNT,
      :KORAIDON, :MIRAIDON, :TERAPAGOS, :OGERPON,
    ].freeze

    # If true, only species present in the regional dex can appear as hunt targets.
    # The plugin reads PBS/regional_dexes.txt once and caches the species list.
    REGIONAL_DEX_ONLY  = true

    # Which section of regional_dexes.txt to read — matches the [N] header.
    # 0 = first regional dex, 1 = second, etc.
    REGIONAL_DEX_INDEX = 0

    # Maps species Symbols to their regional form index (Integer or Array of Integers).
    # Only used when REGIONAL_DEX_ONLY = true.
    # Species not listed here default to form 0.
    # When an Array is given the generator picks one of the listed forms at random.
    # Examples:
    #   :MEOWTH  => 2          (always Galarian form)
    #   :ROTOM   => [1, 2, 3]  (randomly Heat, Wash, or Frost)
    REGIONAL_FORMS = {
      :AXEW => 1,
      :FRAXURE => 1,
      :HAXORUS => 1,
      :AVALUGG => 1,
      :SANDSHREW => 1,
      :SANDSLASH => 1,
      :SHINX => 1,
      :LUXIO => 1,
      :LUXRAY => 1,
      :BRAVIARY => 1,
      :MEOWTH => 2,
      :WOOPER => 1,
      :GEODUDE => 1,
      :GRAVELLER => 1,
      :GOLEM => 1,
      :DREEPY => 1,
      :DRAKLOAK => 1,
      :DRAGAPULT => 1,
      :ARON => [0, 2, 3, 4],
      :LAIRON => [0, 2, 3, 4],
      :AGGRON => [0, 2, 3, 4]

    }.freeze

    # Poke Ball Symbols that will never appear as HARD hunt requirements.
    # Add any balls that cannot be normally obtained in your game here.
    BALL_BLACKLIST = [
      :MASTERBALL,   
      :CHERISHBALL,  
      :BEASTBALL,    
      :ORIGINBALL,   
      :SAFARIBALL,   
      :SPORTBALL,    
      :DREAMBALL,    
    ].freeze

    # Rewards granted to the player upon a successful cash-in.
    #   :money => Integer — Pokédollars added to the wallet (0 for none)
    #   :items => Array of [item_symbol, quantity] pairs (empty array for none)
    REWARDS = {
      :EASY => {
        :money => 500,
        :items => [],
      }.freeze,
      :MEDIUM => {
        :money => 1500,
        :items => [[:RARECANDY, 1]],
      }.freeze,
      :HARD => {
        :money => 3000,
        :items => [[:RARECANDY, 2], [:PPUP, 1]],
      }.freeze,
    }.freeze

  end
end

# Check if hunt exists (for Conditional Branch → Script):
# PkmnHunt.hunt_active?

# Start a hunt (random or specific difficulty):
# PkmnHunt.start_hunt
# PkmnHunt.start_hunt(:HARD)

# Show current requirements + reward:
# PkmnHunt.display_hunt_info

# Full cash-in flow (confirm → remove → reward → clear):
# PkmnHunt.try_cash_in
