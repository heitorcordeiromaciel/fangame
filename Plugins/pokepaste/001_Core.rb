module PokePaste
  # Pokepaste stat abbreviations -> Essentials stat symbols
  STAT_MAP = {
    "HP"  => :HP,
    "Atk" => :ATTACK,
    "Def" => :DEFENSE,
    "SpA" => :SPECIAL_ATTACK,
    "SpD" => :SPECIAL_DEFENSE,
    "Spe" => :SPEED
  }.freeze

  ALL_STATS = [:HP, :ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED].freeze

  #-----------------------------------------------------------------------------
  # Pokepaste text parser - splits into Pokemon blocks, then parses each block
  #-----------------------------------------------------------------------------
  def self.parse(text)
    blocks = text.strip.split(/\n\s*\n/)
    blocks.map { |block|
      lines = block.strip.split("\n").map(&:strip).reject(&:empty?)
      next if lines.empty?
      parse_block(lines)
    }.compact
  end

  def self.parse_block(lines)
    data = {
      species: nil, form: nil, nickname: nil, gender: nil,
      item: nil, ability: nil, level: DEFAULT_LEVEL, shiny: false,
      tera_type: nil, nature: nil,
      evs: {}, ivs: {},
      moves: []
    }
    parse_header(lines[0], data)
    lines[1..].each do |line|
      case line
      when /^Ability:\s*(.+)/i        then data[:ability] = $1.strip
      when /^Shiny:\s*Yes/i           then data[:shiny] = true
      when /^Tera Type:\s*(.+)/i      then data[:tera_type] = $1.strip
      when /^Level:\s*(\d+)/i         then data[:level] = $1.to_i
      when /^EVs:\s*(.+)/i            then parse_stats($1, data[:evs])
      when /^IVs:\s*(.+)/i            then parse_stats($1, data[:ivs])
      when /^(\w+)\s+Nature/          then data[:nature] = $1.strip
      when /^-\s+(.+)/                then data[:moves] << $1.strip
      end
    end
    data
  end

  #-----------------------------------------------------------------------------
  # Header line: "Nickname (Species-Form) (G) @ Item" or "Species-Form @ Item"
  #-----------------------------------------------------------------------------
  def self.parse_header(line, data)
    # Extract item after @
    if line =~ /^(.+?)\s*@\s*(.+)$/
      name_part = $1.strip
      data[:item] = $2.strip
    else
      name_part = line.strip
    end
    # Extract gender marker (M) or (F)
    if name_part =~ /\(([MF])\)\s*$/
      data[:gender] = $1 == "M" ? :male : :female
      name_part = name_part.sub(/\s*\([MF]\)\s*$/, "").strip
    end
    # Check for nickname: "Nickname (Species-Form)"
    if name_part =~ /^(.+?)\s*\(([^)]+)\)\s*$/
      data[:nickname] = $1.strip
      species_str = $2.strip
    else
      species_str = name_part
    end
    data[:species] = species_str
  end

  #-----------------------------------------------------------------------------
  # Parse stat strings like "252 SpA / 4 SpD / 252 Spe"
  #-----------------------------------------------------------------------------
  def self.parse_stats(stat_str, hash)
    stat_str.scan(/(\d+)\s+(HP|Atk|Def|SpA|SpD|Spe)/).each do |val, stat|
      sym = STAT_MAP[stat]
      hash[sym] = val.to_i if sym
    end
  end

  #-----------------------------------------------------------------------------
  # Resolve a pokepaste species string into [essentials_symbol, form_string]
  # Handles hyphenated forms (Zoroark-Hisui) vs hyphenated names (Ho-Oh)
  #-----------------------------------------------------------------------------
  def self.resolve_species_and_form(name_str)
    # Try full name as a single species (strip non-alphanumeric)
    full_sym = name_str.gsub(/[^a-zA-Z0-9]/, "").upcase.to_sym
    return [full_sym, nil] if GameData::Species.exists?(full_sym)
    # Split on last hyphen: left = species, right = form
    if name_str.include?("-")
      parts = name_str.split("-")
      form = parts.last.strip.downcase
      species_name = parts[0...-1].join("-")
      species_sym = species_name.gsub(/[^a-zA-Z0-9]/, "").upcase.to_sym
      return [species_sym, form] if GameData::Species.exists?(species_sym)
    end
    # Fallback: return as-is and let the caller handle missing species
    [full_sym, nil]
  end

  #-----------------------------------------------------------------------------
  # Convert a display name to an Essentials symbol
  # "Focus Sash" -> :FOCUSSASH, "Bitter Malice" -> :BITTERMALICE
  #-----------------------------------------------------------------------------
  def self.to_symbol(name)
    name.gsub(/[^a-zA-Z0-9]/, "").upcase.to_sym
  end

  #-----------------------------------------------------------------------------
  # Main entry point: read a pokepaste file and set the player's party
  #-----------------------------------------------------------------------------
  def self.load_team(filepath = nil)
    filepath ||= DEFAULT_FILE
    unless File.exist?(filepath)
      Console.echo_warn("PokePaste file not found: #{filepath}")
      return false
    end
    # Read and immediately close so the file can be edited externally
    text = File.read(filepath)
    pokemon_list = parse(text)
    if pokemon_list.empty?
      Console.echo_warn("PokePaste: No valid Pokemon found in #{filepath}")
      return false
    end
    $player.party.clear
    pokemon_list.each do |data|
      pkmn = build_pokemon(data)
      next unless pkmn
      $player.party << pkmn
    end
    true
  end

  #-----------------------------------------------------------------------------
  # Build a single Pokemon object from parsed pokepaste data
  #-----------------------------------------------------------------------------
  def self.build_pokemon(data)
    species_sym, form_str = resolve_species_and_form(data[:species])
    unless GameData::Species.exists?(species_sym)
      Console.echo_warn("PokePaste: Unknown species '#{data[:species]}', skipping")
      return nil
    end
    pkmn = Pokemon.new(species_sym, data[:level])
    # Form (must be set before ability since ability list depends on form)
    if form_str
      form_num = PokemonHash.hash_to_form(species_sym, form_str, [])
      pkmn.form = form_num
    end
    # Nickname
    pkmn.name = data[:nickname] if data[:nickname]
    # Item
    if data[:item]
      item_sym = to_symbol(data[:item])
      if GameData::Item.exists?(item_sym)
        pkmn.item = item_sym
      else
        Console.echo_warn("PokePaste: Unknown item '#{data[:item]}'")
      end
    end
    # Ability
    if data[:ability]
      ability_sym = to_symbol(data[:ability])
      idx = PokemonHash.get_ability_index(species_sym, ability_sym)
      pkmn.ability_index = idx if idx
    end
    # Nature
    if data[:nature]
      nature_sym = data[:nature].upcase.to_sym
      pkmn.nature = nature_sym if GameData::Nature.exists?(nature_sym)
    end
    # EVs (default 0)
    ALL_STATS.each { |s| pkmn.ev[s] = data[:evs][s] || 0 }
    # IVs (default 31)
    ALL_STATS.each { |s| pkmn.iv[s] = data[:ivs][s] || 31 }
    # Moves - clear defaults then learn from paste
    pkmn.moves.clear
    data[:moves].each do |move_name|
      move_sym = to_symbol(move_name)
      if GameData::Move.exists?(move_sym)
        pkmn.learn_move(move_sym)
      else
        Console.echo_warn("PokePaste: Unknown move '#{move_name}'")
      end
    end
    # Shiny
    pkmn.shiny = true if data[:shiny]
    # Gender
    if data[:gender]
      pkmn.gender = (data[:gender] == :male) ? 0 : 1
    end
    # Recalculate stats with the new EVs/IVs/Nature
    pkmn.calc_stats
    pkmn
  end
end
