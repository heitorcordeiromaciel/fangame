class PokemonGlobalMetadata
  def adventure_notes
    @adventure_notes ||= []
  end
end

class Game_Temp
  attr_accessor :last_caught_pokemon
  attr_accessor :raid_lives
  attr_accessor :raid_revives
  attr_accessor :adventure_faint_occurred
end

# Dynamax Adventure Main Module
module DynamaxAdventure
  require_relative "Plugins/DynamaxAdventures/battle"
  RENTAL_POOL = eval(File.read("Plugins/DynamaxAdventures/rental_pool.rb"))
  SPECIAL_POOL = eval(File.read("Plugins/DynamaxAdventures/special_pool.rb"))
  EVENT_TYPES = {
    :scientist => { sprite: "Graphics/Plugins/DynamaxAdventures/scientist.png" },
    :healer    => { sprite: "Graphics/Plugins/DynamaxAdventures/healer.png" },
    :shopkeeper=> { sprite: "Graphics/Plugins/DynamaxAdventures/shopkeeper.png" },
    :berry     => { sprite: "Graphics/Plugins/DynamaxAdventures/berry.png" }
}

Dir["Plugins/DynamaxAdventures/Adventures/*.rb"].each { |file| require_relative file }
ADVENTURE_DATA = DynamaxAdventureData.constants.map { |k| DynamaxAdventureData.const_get(k) }.sample

  class MapScene
    # Constants
    NODE_POSITIONS = {
      1 => [243, 1008], 2 => [330, 774], 3 => [70, 787],
      4 => [223, 504], 5 => [627, 994], 6 => [567, 764],
      7 => [817, 765], 8 => [675, 506], 9 => [472, 159]
    }
    NODE_CONNECTIONS = {
      0 => [1, 5], 1 => [2, 3], 2 => [4], 3 => [4],
      4 => [9], 5 => [6, 7], 6 => [8], 7 => [8], 8 => [9]
    }
    MAP_WIDTH = ADVENTURE_DATA[:map_width]
    MAP_HEIGHT = ADVENTURE_DATA[:map_height]
    VIEWPORT_WIDTH = 512
    VIEWPORT_HEIGHT = 384
    CROSSHAIR_SPEED = 8

    def initialize(boss_override = nil)
      $game_temp.raid_lives = 4
      @remaining_lives = $game_temp.raid_lives
      @scroll_x = ADVENTURE_DATA[:camera_start_x]
      @scroll_y = ADVENTURE_DATA[:camera_start_y]
      @node_positions = ADVENTURE_DATA[:node_positions]
      @node_connections = ADVENTURE_DATA[:node_connections]
      @event_positions = ADVENTURE_DATA[:event_positions]
      @map_sprite_path = ADVENTURE_DATA[:map_sprite]
      @current_node = 0
      @player_head_sprite = nil
      @boss_override_species = boss_override
      @defeated_nodes = []
      $game_temp.adventure_faint_occurred = false
      @caught_boss = false
    end

    def main
      @caught_pokemon = []
      create_viewport
      rental_scene = RentalSelectionScene.new
      rental_data = rental_scene.main
      if rental_data.nil?
        dispose_all
        return :cancelled
      end

      create_map
      assign_raid_pokemon
      assign_events_between_nodes
      create_nodes
      create_events
      create_clouds
      view_lives

      @temp_party = rental_data.map { |data| build_pokemon(data) }
      @party_display = DynamaxAdventure::PartyDisplay.new(@temp_party)

      current_node = 0
      @current_node = current_node
      create_player_head_sprite

      fade_in
      pbBGMPlay("Cave")

      final_node = @node_positions.keys.max
      reached_boss = false
      while current_node != final_node
        next_node = choose_path(current_node)
        break unless next_node

        if next_node == final_node
          reached_boss = true
          next unless pbConfirmMessage(_INTL("Proceed to the Legendary Pokémon?"))
        end

        data = @raid_pokemon_per_node[next_node]
        if data && next_node != final_node && !pbConfirmMessage(_INTL("Challenge the wild Pokémon?"))
          next
        end

        if data
          event_key = [current_node, next_node].sort
          event = @path_events[event_key]
          handle_event(event) if event
          fade_out_node_cloud(next_node)
          no_catch = (next_node == final_node && $player.owned?(@assigned_boss_species))
          result = BattleLauncher.start_raid(data, boss: next_node == final_node, temp_party: @temp_party,  no_catch: no_catch)
          @remaining_lives = $game_temp.raid_lives
          update_lives_text
          @party_display.refresh if @party_display
          @defeated_nodes << next_node
          @defeated_nodes.uniq!
          if result[:outcome] == 2
            pbMessage(_INTL("You were defeated... The Dynamax Adventure is over."))
            fade_out
            dispose_all
            choose_final_catch
            return
          end
          @reached_boss = true if next_node == final_node
          handle_caught_pokemon(result[:caught_pokemon], next_node == final_node) if result[:caught_pokemon]
        end
        fade_out_node_sprite(next_node)
        current_node = next_node
        @current_node = current_node
        update_player_head_position
      end

      fade_out
      dispose_all
      choose_final_catch
    end

    private

    def calculate_dynite_rewards
      dynite = 0

      won_nodes = @defeated_nodes.count { |node_id| node_id != @node_positions.keys.max }
      dynite += won_nodes * 2

      boss_node = @node_positions.keys.max
      dynite += 4 if @defeated_nodes.include?(boss_node)

      dynite += 2 unless $game_temp.adventure_faint_occurred

      dynite += 1 if @caught_boss

      return dynite
    end

    def create_player_head_sprite
      @player_head_sprite&.dispose
      gender = $player.gender
      path = (gender == 1) ? "Graphics/Plugins/DynamaxAdventures/girl.png" :
                            "Graphics/Plugins/DynamaxAdventures/boy.png"

      @player_head_sprite = Sprite.new(@viewport)
      @player_head_sprite.bitmap = Bitmap.new(path)
      @player_head_sprite.z = 8  # above node sprites (z = 5)

      # STARTING POSITION before any node is selected
      @player_head_sprite.x = 458
      @player_head_sprite.y = 1244
    end

    def update_player_head_position
      return unless @player_head_sprite
      pos = @node_positions[@current_node]
      return unless pos
      @player_head_sprite.x = pos[0] + (96 - 64) / 2
      @player_head_sprite.y = pos[1] + (96 - 64) / 2
    end

    def fade_out_node_cloud(node_id)
      cloud = @cloud_sprites[node_id]
      type_icon = @type_icon_sprites[node_id]

      64.times do
        cloud.opacity -= 4 if cloud && !cloud.disposed?
        type_icon.opacity -= 4 if type_icon && !type_icon.disposed?
        Graphics.update
      end

      cloud.opacity = 0 if cloud
      cloud.dispose if cloud
      @cloud_sprites.delete(node_id)

      type_icon.opacity = 0 if type_icon
      type_icon.dispose if type_icon
      @type_icon_sprites.delete(node_id)
    end

    def fade_out_node_sprite(node_id)
      sprite = @node_sprite_by_id[node_id]
      return unless sprite && !sprite.disposed?

      16.times do
        sprite.opacity -= 16
        Graphics.update
      end
      sprite.dispose
      @node_sprites.delete(sprite)
      @node_sprite_by_id.delete(node_id)
    end

    def handle_event(event)
      case event
      when :scientist
        data = RENTAL_POOL.sample
        poke = build_pokemon(data)
        pbMessage(_INTL("A Scientist offers you a new Pokémon: {1}!", poke.name))
        
        choices = @temp_party.each_with_index.map { |p, i| _INTL("Swap with #{p.name}?") }
        choices << _INTL("Do not swap")  # Option to decline swapping
        choice = pbMessage(_INTL("Would you like to swap?"), choices, choices.length)
        if choice < @temp_party.size
          @temp_party[choice] = poke
          @party_display.update_party(@temp_party)
          pbMessage(_INTL("You swapped in #{poke.name}."))
        else
          pbMessage(_INTL("You decided not to swap."))
        end

      when :healer
        $game_temp.raid_lives += 1
        @remaining_lives = $game_temp.raid_lives
        pbMessage(_INTL("A kind woman lends you her strength..."))
        update_lives_text


      when :shopkeeper
        items = [
          :SITRUSBERRY, 
          :LEPPABERRY, 
          :LUMBERRY, 
          :LEFTOVERS, 
          :SHELLBELL, 
          :QUICKCLAW, 
          :WEAKNESSPOLICY, 
          :BLUNDERPOLICY, 
          :LIFEORB, 
          :EVIOLITE, 
          :WHITEHERB, 
          :MISTYSEED,
          :PSYCHICSEED,
          :ELECTRICSEED,
          :GRASSYSEED,
          :BRIGHTPOWDER,
          :WIDELENS,
          :MUSCLEBAND,
          :WISEGLASSES,
          :EXPERTBELT,
          :FOCUSSASH,
          :FOCUSBAND
        ].sample(4)
        choices = items.map { |i| GameData::Item.get(i).name }
        choices << _INTL("Do not take anything")  # Already here
        item_choice = pbMessage(_INTL("Shopkeeper: Choose an item to give to one Pokémon."), choices, choices.length)
        if item_choice < items.length
          item = items[item_choice]
          mon_choices = @temp_party.map { |p| _INTL("Give to #{p.name}") }
          mon_choices << _INTL("Cancel")  # Add cancel option here too
          mon_index = pbMessage(_INTL("Which Pokémon should hold the #{GameData::Item.get(item).name}?"), mon_choices, mon_choices.length)
          if mon_index < @temp_party.size
            @temp_party[mon_index].item = item
            pbMessage(_INTL("#{GameData::Item.get(item).name} was given to #{@temp_party[mon_index].name}."))
          else
            pbMessage(_INTL("You decided not to give the item."))
          end
        else
          pbMessage(_INTL("You decided not to take any items."))
        end

      when :berry
        @temp_party.each do |pkmn|
          next if pkmn.fainted?
          heal_amount = (pkmn.totalhp / 2.0).floor
          pkmn.hp = [pkmn.hp + heal_amount, pkmn.totalhp].min
        end
        pbMessage(_INTL("You found a pile of Berries. Your party was refreshed!"))
        @party_display.refresh if @party_display
      end
    end

    def build_pokemon(data)
      pkmn = Pokemon.new(data[:species], 65)
      pkmn.form = data[:form] || 0
      pkmn.gmax_factor = data[:gmax]
      species_data = GameData::Species.get(data[:species])
      index = species_data.abilities.index(data[:ability])
      if index.nil?
        index = species_data.hidden_abilities.index(data[:ability])
        if index
          pkmn.ability_index = index + 2
        end
      else
        pkmn.ability_index = index
      end
      pkmn.shiny = data[:shiny] || false
      data[:ivs]&.each { |stat, val| pkmn.iv[stat] = val.clamp(0, 31) }
      spec_data = GameData::Species.get(data[:species])
      pkmn.item = nil
      if data[:moves]
        data[:moves].each_with_index { |move, i| pkmn.moves[i] = Pokemon::Move.new(move) }
      end
      pkmn
    end

    def view_lives
      @lives_ui = LivesUI.new(@remaining_lives)
    end

    def update_lives_text
      @lives_ui&.refresh(@remaining_lives)
    end

    def create_viewport
      @viewport = Viewport.new(0, 0, VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
      @viewport.z = 999
      @viewport.ox = @scroll_x
      @viewport.oy = @scroll_y
    end

    def create_map
      @map_sprite = Sprite.new(@viewport)
      @map_sprite.bitmap = Bitmap.new(@map_sprite_path)
      @map_sprite.z = 0
      @max_scroll_x = MAP_WIDTH - VIEWPORT_WIDTH
      @max_scroll_y = MAP_HEIGHT - VIEWPORT_HEIGHT
    end

    def assign_raid_pokemon
      @assigned_boss_species = nil
      rental_pool = RENTAL_POOL.sample(@node_positions.size - 1).shuffle
      boss_pokemon = if @boss_override_species
        SPECIAL_POOL.find { |data| data[:species] == @boss_override_species } || SPECIAL_POOL.sample
      else
        SPECIAL_POOL.sample
      end

      @assigned_boss_species = boss_pokemon[:species]
      @raid_pokemon_per_node = {}
      @node_positions.each_key do |node_id|
        @raid_pokemon_per_node[node_id] = (node_id == @node_positions.keys.max ? boss_pokemon : rental_pool.pop)
      end
    end

    def assign_events_between_nodes
      all_connections = []
      @node_connections.each do |from, tos|
        tos.each { |to| all_connections << [from, to].sort }
      end

      all_connections.uniq!
      all_connections.shuffle!

      event_types = EVENT_TYPES.keys.shuffle
      @path_events = {}

      guaranteed = event_types.shift(2)
      guaranteed.each do |event|
        break if all_connections.empty?
        connection = all_connections.pop
        @path_events[connection] = event
      end

      event_types.each do |event|
        next if all_connections.empty?
        if rand < 0.20
          connection = all_connections.pop
          @path_events[connection] = event
        end
      end
    end


    def create_events
      @event_sprites = []
      @path_events.each do |(from, to), event_type|
        pos = @event_positions[[from, to].sort]
        next unless pos
        sprite = Sprite.new(@viewport)
        sprite.bitmap = Bitmap.new(EVENT_TYPES[event_type][:sprite])
        sprite.x, sprite.y, sprite.z = pos[0], pos[1], 7
        @event_sprites << sprite
      end
    end


    def create_nodes
      @node_sprites = []
      @node_sprite_by_id = {}
      @type_icon_sprites = {}
      @node_positions.each do |id, (x, y)|
        data = @raid_pokemon_per_node[id]
        next unless data
        sprite = PokemonSprite.new(@viewport)
        pkmn = build_pokemon(data)
        type1 = pkmn.types[0]
        type_icon = Sprite.new(@viewport)
        begin
          type_icon.bitmap = Bitmap.new("Graphics/Plugins/DynamaxAdventures/Types/#{type1}.png")
          type_icon.x = x + 40
          type_icon.y = y + 58
          type_icon.z = 7
          @type_icon_sprites[id] = type_icon
        rescue
          type_icon.dispose
        end
        species = pkmn.species.to_s
        form_suffix = (pkmn.form > 0) ? "_#{pkmn.form}" : ""
        path = "Graphics/RaidIcons/Graphics/Pokemon/Icons/#{species}#{form_suffix}"
        sprite.bitmap = Bitmap.new(path) rescue Bitmap.new("Graphics/RaidIcons/Graphics/Pokemon/Icons/MISSING")
        sprite.zoom_x = sprite.zoom_y = 0.5
        sprite.x, sprite.y, sprite.z = x, y, 5
        @node_sprites << sprite
        @node_sprite_by_id[id] = sprite
      end
    end


    def create_clouds
      @cloud_sprites = {}
      cloud_bitmap = Bitmap.new("Graphics/Plugins/DynamaxAdventures/raidcloud.png")
      @node_positions.each do |id, (x, y)|
        cloud = Sprite.new(@viewport)
        cloud.bitmap = cloud_bitmap
        cloud.x, cloud.y, cloud.z = x, y, 6
        @cloud_sprites[id] = cloud
      end
    end

    def choose_path(current_node)
      next_nodes = @node_connections[current_node]
      return nil if next_nodes.nil? || next_nodes.empty?
      selection = 0
      highlights = next_nodes.map.with_index do |node_id, i|
        pos = @node_positions[node_id]
        highlight = Sprite.new(@viewport)
        highlight.bitmap = Bitmap.new("Graphics/Plugins/DynamaxAdventures/crosshair.png")
        highlight.x = pos[0] + 20
        highlight.y = pos[1] - 10
        highlight.z = 7
        highlight.visible = (i == 0)
        highlight
      end
      loop do
        Graphics.update
        Input.update
        update_input
        update_scroll
        if Input.trigger?(Input::L)
          selection = (selection - 1) % next_nodes.size
          pbPlayCursorSE
        elsif Input.trigger?(Input::R)
          selection = (selection + 1) % next_nodes.size
          pbPlayCursorSE
        elsif Input.trigger?(Input::C)
          pbPlayDecisionSE
          break
        end
        highlights.each_with_index { |h, i| h.visible = (i == selection) }
      end
      highlights.each(&:dispose)
      next_nodes[selection]
    end

    def handle_caught_pokemon(pkmn, is_boss)
      return unless pkmn.is_a?(Pokemon)

      # Heal *only after* confirming the object is fully formed
      begin
        pkmn.heal
      rescue => e
        raise "Healing failed for #{pkmn&.species || "unknown"}: #{e.message}"
      end

      @caught_pokemon << pkmn

      return if is_boss

      choices = @temp_party.each_with_index.map do |teampkmn, i|
        _INTL("Swap with #{teampkmn.name}?")
      end
      choices << _INTL("Do not swap")
      choice = pbMessage(_INTL("You caught #{pkmn.name}! Swap it with a team member?"),
                        choices, choices.length)

      if choice < @temp_party.size
        @temp_party[choice] = pkmn
        @party_display.update_party(@temp_party)
        pbMessage(_INTL("You swapped in #{pkmn.name}."))
      else
        pbMessage(_INTL("You kept your current party."))
      end
    end

    def ask_to_save_legendary_note
      return if !@assigned_boss_species

      name = GameData::Species.get(@assigned_boss_species).name

      if $PokemonGlobal.adventure_notes.include?(@assigned_boss_species)
        pbMessage(_INTL("You already have a note about #{name}."))
        return
      end

      if $PokemonGlobal.adventure_notes.length >= 3
        choices = $PokemonGlobal.adventure_notes.map { |sym| GameData::Species.get(sym).name }
        choices << _INTL("Cancel")
        index = pbMessage(_INTL("You already have 3 notes. Replace one to track #{name}?"), choices, choices.length)
        if index < 3
          $PokemonGlobal.adventure_notes[index] = @assigned_boss_species
          pbMessage(_INTL("You decided to track #{name}."))
        else
          pbMessage(_INTL("You didn’t track the legendary."))
        end
      else
        if pbConfirmMessage(_INTL("Would you like to save a note about #{name} for later?"))
          $PokemonGlobal.adventure_notes << @assigned_boss_species
          pbMessage(_INTL("You saved a note about #{name}."))
        end
      end
    end

    def choose_final_catch
      if @caught_pokemon.empty?
        # Check if they reached the boss but didn’t catch anything
        if @assigned_boss_species && @reached_boss
          ask_to_save_legendary_note
        end
      else
        choices = @caught_pokemon.map { |pkmn| _INTL("Keep #{pkmn.name}") }
        choices << _INTL("Keep none")
        index = pbMessage(_INTL("Choose one Pokémon to keep from this adventure:"), choices, choices.length)
        if index < @caught_pokemon.length
          final = @caught_pokemon[index]
          final.level = 65
          final.heal
          pbAddPokemonSilent(final)
          pbMessage(_INTL("You received #{final.name}!"))

          if @assigned_boss_species && @reached_boss && final.species != @assigned_boss_species
            ask_to_save_legendary_note
          end
        else
          pbMessage(_INTL("You chose not to keep any Pokémon."))
          if @assigned_boss_species && @reached_boss
            ask_to_save_legendary_note
          end
        end
      end

      ore_reward = calculate_dynite_rewards
      if ore_reward > 0
        $bag.add(:DYNITEORE, ore_reward)
        pbMessage(_INTL("You earned {1} Dynite Ore from this adventure!", ore_reward))
      else
        pbMessage(_INTL("You didn't earn any Dynite Ore this time."))
      end
    end

    def fade_in
      @viewport.color = Color.new(0, 0, 0, 255)
      64.times do
        @viewport.color.alpha -= 4
        Graphics.update
      end
      @viewport.color.alpha = 0
    end

    def fade_out
      [@viewport, @lives_ui&.instance_variable_get(:@viewport), @party_display&.instance_variable_get(:@viewport)].compact.each do |vp|
        vp.color = Color.new(0, 0, 0, 0)
      end

      64.times do
        [@viewport, @lives_ui&.instance_variable_get(:@viewport), @party_display&.instance_variable_get(:@viewport)].compact.each do |vp|
          vp.color.alpha += 4
        end
        Graphics.update
      end
    end

    def update_input
      speed = CROSSHAIR_SPEED
      @scroll_x -= speed if Input.press?(Input::LEFT) && @scroll_x > 0
      @scroll_x += speed if Input.press?(Input::RIGHT) && @scroll_x < @max_scroll_x
      @scroll_y -= speed if Input.press?(Input::UP) && @scroll_y > 0
      @scroll_y += speed if Input.press?(Input::DOWN) && @scroll_y < @max_scroll_y
    end

    def update_scroll
      @scroll_x = [[@scroll_x, 0].max, @max_scroll_x].min
      @scroll_y = [[@scroll_y, 0].max, @max_scroll_y].min
      @viewport.ox = @scroll_x
      @viewport.oy = @scroll_y
    end

    def dispose_all
      @map_sprite&.dispose

      @node_sprites&.each do |s|
        s = s[1] if s.is_a?(Array)
        s&.dispose
      end
      @type_icon_sprites&.each_value(&:dispose)

      @cloud_sprites&.each_value { |s| s&.dispose }
      @event_sprites&.each { |s| s&.dispose }

      @lives_ui&.dispose
      @party_display&.dispose
      @viewport&.dispose
    end
  end

  def self.show_map
    $game_switches[67] = true
    $game_switches[68] = true

    old_bgm = $game_system.getPlayingBGM

    # Play your adventure BGM here # 

    boss_override = nil
    if $PokemonGlobal.adventure_notes.any?
      options = $PokemonGlobal.adventure_notes.map { |sym| GameData::Species.get(sym).name }
      options << _INTL("Anything is fine")
      choice = pbMessage(_INTL("Would you like to pursue a specific legendary Pokémon?"), options, options.length)
      boss_override = $PokemonGlobal.adventure_notes[choice] if choice < $PokemonGlobal.adventure_notes.length
    end

    MapScene.new(boss_override).main

    pbBGMPlay(old_bgm)

    # Always perform manual fade-in after the adventure ends
    viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    viewport.z = 9999
    sprite = Sprite.new(viewport)
    sprite.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    sprite.bitmap.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(0, 0, 0))
    sprite.opacity = 255

    64.times do
      sprite.opacity -= 4
      Graphics.update
    end

    sprite.dispose
    viewport.dispose

    $game_switches[67] = false
    $game_switches[68] = false
  end


end
