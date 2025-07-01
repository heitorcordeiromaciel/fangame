# Add this early in your script setup (e.g., in PSystem_Temp or a new initializer script)
class Game_Temp
  attr_accessor :last_caught_pokemon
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
  EVENT_POSITIONS = {
    [0, 1] => [347, 1132],
    [0, 5] => [568, 1116],
    [1, 2] => [320, 918],
    [1, 3] => [116, 970],
    [2, 4] => [308, 662],
    [3, 4] => [150, 648],
    [4, 9] => [336, 364],
    [5, 7] => [584, 898],
    [6, 8] => [639, 665],
    [7, 8] => [790, 666],
    [8, 9] => [584, 364]
}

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
    MAP_WIDTH = 1024
    MAP_HEIGHT = 1536
    VIEWPORT_WIDTH = 512
    VIEWPORT_HEIGHT = 384
    CROSSHAIR_SPEED = 8

    def initialize
      @scroll_x = 239
      @scroll_y = 1067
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

      @temp_party = rental_data.map { |data| build_pokemon(data) }

      fade_in

      current_node = 0
      while current_node != 9
        next_node = choose_path(current_node)
        break unless next_node

        # Show warning if about to enter boss
        if [4, 8].include?(current_node) && next_node == 9
          next unless pbConfirmMessage(_INTL("Proceed to the Legendary Pokémon?"))
        end

        data = @raid_pokemon_per_node[next_node]

        # Ask to fight only if not the boss (node 9)
        if data && next_node != 9 && !pbConfirmMessage(_INTL("Challenge the wild Pokémon?"))
          next
        end

        # Player confirmed battle, advance

        if data
          event_key = [current_node, next_node].sort
          event = @path_events[event_key]
          handle_event(event) if event
          result = BattleLauncher.start_raid(data, boss: current_node == 9, temp_party: @temp_party)

          # Check if the player lost the battle (blackout)
          if result[:outcome] == 2  # 2 = player lost
            pbMessage(_INTL("You were defeated... The Dynamax Adventure is over."))
            fade_out
            dispose_all
            choose_final_catch
            return  # Exit immediately and end the adventure
          end

        current_node = next_node

          # Handle caught Pokémon only if player won and something was caught
          handle_caught_pokemon(result[:caught_pokemon], current_node == 9) if result[:caught_pokemon]
        end
      end

      fade_out
      dispose_all
      choose_final_catch
    end

    private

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
          pbMessage(_INTL("You swapped in #{poke.name}."))
        else
          pbMessage(_INTL("You decided not to swap."))
        end

      when :healer
        @temp_party.each(&:heal)
        pbMessage(_INTL("A kind woman heals your team!"))

      when :shopkeeper
        items = [:LEFTOVERS, :FOCUSSASH, :CHOICESCARF, :SITRUSBERRY].sample(4)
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
        mon_choices = @temp_party.map { |p| _INTL("Give Sitrus Berry to #{p.name}") }
        mon_choices << _INTL("Cancel")  # Option to decline berry
        mon_index = pbMessage(_INTL("A pile of Berries!"), mon_choices, mon_choices.length)
        if mon_index < @temp_party.size
          @temp_party[mon_index].item = :SITRUSBERRY
          pbMessage(_INTL("Sitrus Berry was given to #{@temp_party[mon_index].name}."))
        else
          pbMessage(_INTL("You decided not to take the berry."))
        end
      end
    end


    def build_pokemon(data)
      pkmn = Pokemon.new(data[:species], 65)
      pkmn.form = data[:form] || 0
      pkmn.shiny = data[:shiny] || false
      data[:ivs]&.each { |stat, val| pkmn.iv[stat] = val.clamp(0, 31) }
      if data[:ability]
        spec_data = GameData::Species.get(data[:species])
        pkmn.ability_index = spec_data.abilities.index(data[:ability]) || 0
      end
      if data[:moves]
        data[:moves].each_with_index { |move, i| pkmn.moves[i] = Pokemon::Move.new(move) }
      end
      pkmn
    end

    def create_viewport
      @viewport = Viewport.new(0, 0, VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
      @viewport.z = 999
      @viewport.ox = @scroll_x
      @viewport.oy = @scroll_y
    end

    def create_map
      @map_sprite = Sprite.new(@viewport)
      @map_sprite.bitmap = Bitmap.new("Graphics/Plugins/DynamaxAdventures/dynamaxadventures.png")
      @map_sprite.z = 0
      @max_scroll_x = MAP_WIDTH - VIEWPORT_WIDTH
      @max_scroll_y = MAP_HEIGHT - VIEWPORT_HEIGHT
    end

    def assign_raid_pokemon
      rental_pool = RENTAL_POOL.sample(8).shuffle
      boss_pokemon = SPECIAL_POOL.sample
      @raid_pokemon_per_node = {}
      NODE_POSITIONS.each_key do |node_id|
        @raid_pokemon_per_node[node_id] = (node_id == 9 ? boss_pokemon : rental_pool.pop)
      end
    end

    def assign_events_between_nodes
      all_connections = []
      NODE_CONNECTIONS.each do |from, tos|
        tos.each do |to|
          all_connections << [from, to].sort
        end
      end

      all_connections.uniq!
      all_connections.shuffle!

      event_types = EVENT_TYPES.keys.shuffle
      @path_events = {}

      # Always assign 2 guaranteed different events
      guaranteed = event_types.shift(2)
      guaranteed.each do |event|
        break if all_connections.empty?
        connection = all_connections.pop
        @path_events[connection] = event
      end

      # The remaining 2 event types each have a 50% chance to spawn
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
        key = [from, to].sort
        pos = EVENT_POSITIONS[key]
        next unless pos

        sprite = Sprite.new(@viewport)
        sprite.bitmap = Bitmap.new(EVENT_TYPES[event_type][:sprite])

        # Center sprite on position
        sprite.x = pos[0]
        sprite.y = pos[1]
        sprite.z = 7

        @event_sprites << sprite
      end
    end


    def create_nodes
      @node_sprites = []
      NODE_POSITIONS.each do |id, (x, y)|
        data = @raid_pokemon_per_node[id]
        next unless data
        sprite = PokemonSprite.new(@viewport)
        pkmn = build_pokemon(data)
        species = pkmn.species.to_s
        form_suffix = (pkmn.form > 0) ? "_#{pkmn.form}" : ""
        path = "Graphics/RaidIcons/Graphics/Pokemon/Icons/#{species}#{form_suffix}"
        begin
          sprite.bitmap = Bitmap.new(path)
        rescue
          sprite.bitmap = Bitmap.new("Graphics/RaidIcons/Graphics/Pokemon/Icons/MISSING")
        end
        sprite.zoom_x = sprite.zoom_y = 0.5
        sprite.x = x
        sprite.y = y
        sprite.z = 5
        @node_sprites << sprite
      end
    end

    def create_clouds
      @cloud_sprites = []
      cloud_bitmap = Bitmap.new("Graphics/Plugins/DynamaxAdventures/raidcloud.png")
      NODE_POSITIONS.each do |_, (x, y)|
        cloud = Sprite.new(@viewport)
        cloud.bitmap = cloud_bitmap
        cloud.x = x
        cloud.y = y
        cloud.z = 6
        @cloud_sprites << cloud
      end
    end

    def choose_path(current_node)
      next_nodes = NODE_CONNECTIONS[current_node.to_i]
      return nil if next_nodes.nil? || next_nodes.empty?
      selection = 0
      highlights = next_nodes.map.with_index do |node_id, i|
        pos = NODE_POSITIONS[node_id]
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
        pbMessage(_INTL("You swapped in #{pkmn.name}."))
      else
        pbMessage(_INTL("You kept your current party."))
      end
    end


    def choose_final_catch
      return if @caught_pokemon.empty?
      choices = @caught_pokemon.map { |pkmn| _INTL("Keep #{pkmn.name}") }
      choices << _INTL("Keep none")
      index = pbMessage(_INTL("Choose one Pokémon to keep from this adventure:"), choices, choices.length)
      if index < @caught_pokemon.length
        final = @caught_pokemon[index]
        final.level = 65
        final.heal
        pbAddPokemonSilent(final)
        pbMessage(_INTL("You received #{final.name}!"))
      else
        pbMessage(_INTL("You chose not to keep any Pokémon."))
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
      @viewport.color = Color.new(0, 0, 0, 0)
      64.times do
        @viewport.color.alpha += 4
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
      @node_sprites&.each(&:dispose)
      @cloud_sprites&.each(&:dispose)
      @event_sprites&.each(&:dispose)
      @viewport&.dispose
    end
  end

  def self.show_map
    $game_switches[67] = true
    $game_switches[68] = true

    MapScene.new.main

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
