MidbattleHandlers.add(:midbattle_scripts, :tera_raid,
  proc { |battle, idxBattler, idxTarget, trigger|
    next if !battle.wildBattle? || pbInSafari?
    foe = battle.battlers[1]
    next if !foe.wild?
    $game_temp.raid_revives ||= []

    scene = battle.scene
    case trigger

    when "BattlerFainted_player"
      $game_temp.adventure_faint_occurred = true unless $game_temp.adventure_faint_occurred
      battler = battle.battlers[idxBattler]
      party_idx = battler.pokemonIndex
      battle_idx = battler.index

      already_queued = $game_temp.raid_revives.any? { |r| r[0] == party_idx }
      $game_temp.raid_revives << [party_idx, battle_idx, 2] unless already_queued

      $game_temp.raid_lives -= 1
      case $game_temp.raid_lives
      when 3
        scene.pbStartSpeech(1)
        scene.pbShowSpeakerWindows("Raid Den", "choice 1")
        battle.pbDisplayPaused(_INTL("The storm is growing stronger..."))
      when 2
        scene.pbStartSpeech(1)
        scene.pbShowSpeakerWindows("Raid Den", "choice 1")
        battle.pbDisplayPaused(_INTL("The storm is raging violently..."))
      when 1
        scene.pbStartSpeech(1)
        scene.pbShowSpeakerWindows("Raid Den", "choice 1")
        battle.pbDisplayPaused(_INTL("The storm is almost unbearable..."))
      when 0
        scene.pbStartSpeech(1)
        scene.pbShowSpeakerWindows("Raid Den", "choice 1")
        battle.pbDisplayPaused(_INTL("The storm is too strong to withstand..."))
        battle.pbDisplayPaused(_INTL("You were blown out of the den!"))
        scene.pbForceEndSpeech
        battle.decision = 2
        next
      end

    when "RoundStartCommand_player"
      new_revives = []
      $game_temp.raid_revives.each do |party_idx, battle_idx, turns_left|
        if turns_left > 0
          new_revives << [party_idx, battle_idx, turns_left - 1]
        else
          pkmn = $player.party[party_idx]
          next unless pkmn && pkmn.fainted?

          pkmn.heal
          battle.pbDisplay(_INTL("{1} recovered and returned to battle!", pkmn.name))

          battle.pbRecallAndReplace(battle_idx, party_idx)
        end
      end
      $game_temp.raid_revives = new_revives
      
    when "RoundStartCommand_11_foe"
      scene.pbStartSpeech(1)
      scene.pbShowSpeakerWindows("Raid Den", "choice 1")
      battle.pbDisplayPaused("Time is up!...")
      battle.pbDisplayPaused("You were blown out of the den!")
      scene.pbForceEndSpeech
      battle.decision = 2
      next

    when "RoundStartCommand_4_foe", "RoundStartCommand_7_foe", "RoundStartCommand_10_foe"
      boss = battle.battlers[1]
      boss_name = boss.pokemon.name rescue "The foe"
      battle.eachBattler do |b|
        next if b.fainted?
        GameData::Stat.each_battle do |s|
          b.stages[s.id] = 0
        end
      end
      battle.scene.pbStartSpeech(1)
      battle.scene.pbShowSpeakerWindows("Raid Den", "choice 1")
      battle.pbDisplayPaused(_INTL("{1} let out a terrible roar!", boss_name))
      battle.pbDisplayPaused(_INTL("All stat changes were reset!"))
      battle.scene.pbForceEndSpeech

    when "BattleEnd"
      if $game_temp.raid_revives
        $game_temp.raid_revives.each do |party_idx, _, _|
          pkmn = $player.party[party_idx]
          next unless pkmn&.fainted?
          pkmn.heal
        end
        $game_temp.raid_revives.clear
      end

    end
  }
)

#============================
# PokemonGlobalMetadata additions
#============================
class PokemonGlobalMetadata
  attr_accessor :raid_dens
  attr_accessor :current_raid_den
  attr_accessor :last_raid_update
end

module RaidLoot
  # Format: { item: :ITEMSYMBOL, min_stars: 1-5, chance: 0.0 to 1.0 }
  LOOT_TABLE = [
    { item: :POTION,         min_stars: 1, chance: 0.6 },
    { item: :REVIVE,         min_stars: 2, chance: 0.4 },
    { item: :RARECANDY,      min_stars: 3, chance: 0.25 },
    { item: :BIGNUGGET,      min_stars: 4, chance: 0.1 },
    { item: :ABILITYCAPSULE, min_stars: 5, chance: 0.05 }
    # Add more as needed
  ]

  def self.generate_loot(stars)
    possible_drops = LOOT_TABLE.select { |entry| stars >= entry[:min_stars] }
    drops = []
    possible_drops.each do |entry|
      drops << entry[:item] if rand < entry[:chance]
    end
    drops
  end
  def self.give_loot(stars)
    pool = LOOT_TABLE[stars] || []
    pool.each do |item_data|
      item, qty = item_data
      $bag.add(item, qty)
    end
    pbMessage("You received rewards for winning the raid!")
  end
end

#============================
# Raid UI Scene
#============================
class RaidUIScene
  def initialize(data)
    @data = data
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 999
    @sprites = {}

    @is_tera_raid = @data[:raid_type] == :tera
  end

  def main
    draw_all
    loop do
      Graphics.update
      Input.update
      break if Input.trigger?(Input::USE) || Input.trigger?(Input::BACK)
    end
    dispose
  end

  def draw_all
    draw_background
    draw_player_name
    draw_party_icons
    draw_star_graphic
    draw_raid_icon(@data[:species])
    draw_tera_type_icon
    draw_rules_text
    Graphics.update
  end

  def draw_background
    @sprites["bg"] = Sprite.new(@viewport)
    @sprites["bg"].bitmap = Bitmap.new("Graphics/Pictures/raidbackground.png")
  end

  def draw_player_name
    return unless $player
    name = $player.name || "???"
    @sprites["name"] = Sprite.new(@viewport)
    @sprites["name"].bitmap = Bitmap.new(200, 32)
    @sprites["name"].bitmap.font.size = 18
    @sprites["name"].bitmap.draw_text(0, 0, 200, 32, name, 0)
    @sprites["name"].x = 365
    @sprites["name"].y = 75
  end

  def draw_party_icons
    return if !$player || $player.party.empty?
    base_x = 352
    base_y = 160
    spacing = 32

    $player.party.each_with_index do |mon, i|
      icon = PokemonIconSprite.new(mon, @viewport)
      icon.zoom_x = 0.5
      icon.zoom_y = 0.5
      icon.x = base_x + (i % 3) * spacing
      icon.y = base_y + (i / 3).floor * spacing
      @sprites["icon_#{i}"] = icon
    end
  end

  def draw_star_graphic
    stars = @data[:stars]
    filename = sprintf("Graphics/Pictures/raid_stars_%d.png", stars)
    @sprites["stars"] = Sprite.new(@viewport)
    @sprites["stars"].bitmap = Bitmap.new(filename)
    @sprites["stars"].x = 30
    @sprites["stars"].y = 75
  end

  def draw_raid_icon(species_symbol)
    species_data = GameData::Species.get(species_symbol)
    icon_filename = GameData::Species.icon_filename(species_symbol)

    return unless File.exist?(icon_filename)

    full_icon = Bitmap.new(icon_filename)
    icon = Bitmap.new(64, 64)  # Single frame

    src_rect = Rect.new(0, 0, 64, 64)  # Frame 0
    icon.blt(0, 0, full_icon, src_rect)
    full_icon.dispose

    @sprites["raid_icon"] = Sprite.new(@viewport)
    @sprites["raid_icon"].bitmap = icon
    @sprites["raid_icon"].x = 96
    @sprites["raid_icon"].y = 116
    @sprites["raid_icon"].zoom_x = 2.0
    @sprites["raid_icon"].zoom_y = 2.0
    @sprites["raid_icon"].color = Color.new(0, 0, 0, 255)
  end

  def draw_tera_type_icon
    return unless @data[:tera_type]

    filepath = "Graphics/Plugins/Terastallization/tera_types.png"
    return unless File.exist?(filepath)

    tera_type_frame = {
      NORMAL: 0, FIGHTING: 1, FLYING: 2, POISON: 3, GROUND: 4,
      ROCK: 5, BUG: 6, GHOST: 7, STEEL: 8, FIRE: 10,
      WATER: 11, GRASS: 12, ELECTRIC: 13, PSYCHIC: 14,
      ICE: 15, DRAGON: 16, DARK: 17, FAIRY: 18
    }

    # Normalize key
    type_key = @data[:tera_type].to_s.upcase.to_sym
    index = tera_type_frame[type_key]
    return if index.nil?

    icon_width = 32
    icon_height = 32

    full_sheet = Bitmap.new(filepath)
    icon = Bitmap.new(icon_width, icon_height)
    src_rect = Rect.new(0, index * icon_height, icon_width, icon_height)
    icon.blt(0, 0, full_sheet, src_rect)
    full_sheet.dispose

    if @sprites["tera_icon"]
      @sprites["tera_icon"].bitmap.dispose
      @sprites["tera_icon"].dispose
    end

    @sprites["tera_icon"] = Sprite.new(@viewport)
    @sprites["tera_icon"].bitmap = icon
    @sprites["tera_icon"].x = 30
    @sprites["tera_icon"].y = 115
    @sprites["tera_icon"].zoom_x = 1.0
    @sprites["tera_icon"].zoom_y = 1.0
  end

  def draw_rules_text
    @sprites["rules"] = Sprite.new(@viewport)
    @sprites["rules"].bitmap = Bitmap.new(280, 64)
    @sprites["rules"].bitmap.font.size = 13
    lines = [
      "The battle ends when",
      "4 Pokémon faint or",
      "10 turns pass."
    ]
    y = 0
    lines.each do |line|
      @sprites["rules"].bitmap.draw_text(0, y, 280, 20, line, 0)
      y += 20
    end
    @sprites["rules"].x = 35
    @sprites["rules"].y = 260
  end

  def dispose
    @sprites.each_value(&:dispose)
    @viewport.dispose
  end
end

#============================
# Raid System
#============================
module RaidSystem

  STAR_RATINGS = {
    1 => 30,
    2 => 25,
    3 => 20,
    4 => 15,
    5 => 10
  }

  @@star_pools = nil

  DEN_RAID_TYPES = {
    Den1: :tera,
    Den2: :tera,
    Den3: :tera
  }

  def self.initialize
    $PokemonGlobal.raid_dens ||= {}
  end

  def self.build_star_pools
    @@star_pools = { 1 => [], 2 => [], 3 => [], 4 => [], 5 => [] }
    GameData::Species.each do |species|
      next unless species.form == 0  # Only base form

      base = species.species  # Normalized ID (e.g., ZAPDOS)
      flags = GameData::Species.get(base).flags

      next if flags.include?(:Legendary) || flags.include?(:Mythical) || flags.include?(:UltraBeast)

      bst = species.base_stats.values.sum
      case bst
      when 0..270 then @@star_pools[1] << species.id
      when 271..350 then @@star_pools[2] << species.id
      when 351..450 then @@star_pools[3] << species.id
      when 451..550 then @@star_pools[4] << species.id
      else @@star_pools[5] << species.id
      end
    end
  end

  def self.pick_star_rating
    roll = rand(100)
    cumulative = 0
    STAR_RATINGS.each do |star, weight|
      cumulative += weight
      return star if roll < cumulative
    end
    return 1
  end

  def self.generate_raid_species
    self.build_star_pools if @@star_pools.nil?
    10.times do
      star = self.pick_star_rating
      pool = @@star_pools[star]
      next if pool.empty?
      species = pool.sample
      return [species, star] if species
    end
    return [:MAGIKARP, 1]
  end

  def self.show_raid_ui(den_data)
    scene = RaidUIScene.new(den_data)
    scene.main
  end

  def self.pbShowRaidChoice(choices)
    cmd_window = Window_CommandPokemon.new(choices)
    cmd_window.z = 999
    cmd_window.x = 300
    cmd_window.y = 250

    skin_path = "Graphics/Windowskins/choice raid.png"
    cmd_window.windowskin = Bitmap.new(skin_path) if File.exist?(skin_path)

    selected = -1
    loop do
      Graphics.update
      Input.update
      cmd_window.update
      if Input.trigger?(Input::USE)
        selected = cmd_window.index
        break
      elsif Input.trigger?(Input::BACK)
        selected = -1
        break
      end
    end

    cmd_window.dispose
    return selected
  end

  def self.start_raid_from_den(den_symbol)
    self.initialize
    den_data = $PokemonGlobal.raid_dens[den_symbol]
    if den_data.nil?
      pbMessage(_INTL("This den is empty."))
      return
    end

    species   = den_data[:species]
    level     = den_data[:level]
    stars     = den_data[:stars]
    raid_type = den_data[:raid_type] || :tera

    # Force tera_type generation early if needed
    if raid_type == :tera
      den_data[:tera_type] ||= TeraRaid::TERA_TYPES.sample
    end
    tera_type = den_data[:tera_type] || TeraRaid::TERA_TYPES.sample

    $PokemonGlobal.current_raid_den = den_symbol

    # Show UI with tera_type correctly set
    scene = RaidUIScene.new(den_data)
    scene.draw_all

    choice = pbShowRaidChoice(["Start Raid", "Leave"])

    if choice == 0
      case raid_type
      when :tera
        # Pass tera_type explicitly to prevent mismatch
        TeraRaid.start(species, level, tera_type, stars)
      when :max
        MaxRaid.start(species, level)
      else
        WildBattle.start([species, level])
      end
      $PokemonGlobal.raid_dens.delete(den_symbol)
    else
      pbMessage(_INTL("You decided to leave the raid Pokémon alone."))
      $game_player.turn_down
    end

    scene.dispose
    $PokemonGlobal.current_raid_den = nil
  end

  def self.generate_raids
    self.initialize
    today = Time.now.strftime("%Y-%m-%d")
    return if $PokemonGlobal.last_raid_update == today

    $PokemonGlobal.last_raid_update = today
    $PokemonGlobal.raid_dens.clear

    [:Den1, :Den2, :Den3].each do |den_symbol|
      next if rand >= 0.5
      species, stars = self.generate_raid_species
      raid_type = DEN_RAID_TYPES[den_symbol] || :tera
      tera_type = raid_type == :tera ? TeraRaid::TERA_TYPES.sample : nil
      $PokemonGlobal.raid_dens[den_symbol] = {
        species: species,
        stars: stars,
        level: 20 + stars * 5 + rand(0..5),
        raid_type: raid_type,
        tera_type: tera_type
      }
    end
  end
end

#============================
# Tera Raid Logic
#============================
module TeraRaid
  TERA_TYPES = [
    :NORMAL, :FIGHTING, :FLYING, :POISON, :GROUND,
    :ROCK, :BUG, :GHOST, :STEEL, :FIRE,
    :WATER, :GRASS, :ELECTRIC, :PSYCHIC, :ICE,
    :DRAGON, :DARK, :FAIRY
  ]

  def self.start(species, level, tera_type = nil, stars = 1)
    # Defensive: force tera_type if nil
    tera_type ||= TERA_TYPES.sample

    setBattleRule("battleBGM", "Battle roaming")
    setBattleRule("3v1")
    setBattleRule("canLose")
    setBattleRule("noMoney")
    setBattleRule("noExp")
    setBattleRule("databoxStyle", :Long)
    setBattleRule("setSlideSprite", "still")
    setBattleRule("raidStyleCapture", true)
    setBattleRule("backdrop","tera2")
    setBattleRule("base","tera1")
    setBattleRule("editWildPokemon", {
      :hp_level => 5
    })
    setBattleRule("editWildPokemon", {
      :tera_type => tera_type,
      :terastallized => true,
      :immunities => [:SLEEP, :FROZEN, :OHKO, :ITEMREMOVAL, :SELFKO, :ESCAPE],
      :obtain_text => "Raid Den"
    })
    setBattleRule("midbattleScript", :tera_raid)

    result = WildBattle.start([species, level])
    if result != 2
      loot = RaidLoot.generate_loot(stars)
      if loot.empty?
        pbMessage(_INTL("No loot this time..."))
      else
        loot.each do |item|
          $bag.add(item, 1)
          pbMessage(_INTL("You received a {1}!", GameData::Item.get(item).name))
        end
      end
    end
  end
end

#============================
# Max Raid Placeholder
#============================
module MaxRaid
  def self.start(species, level, tera_type = nil)
    pbMessage(_INTL("Max Raid battles are coming soon!"))
    WildBattle.start([species, level])
  end
end

#============================
# Init Hook on Map Load
#============================
class Scene_Map
  alias raid_scene_map_update update
  def update(*args)
    unless $RaidSystemChecked
      if $PokemonGlobal
        RaidSystem.initialize
        RaidSystem.generate_raids
        $RaidSystemChecked = true
      end
    end
    raid_scene_map_update(*args)
  end
end

EventHandlers.add(:on_map_or_spriteset_change, :initialize_raid_system, proc {
  RaidSystem.initialize
  RaidSystem.generate_raids
})
