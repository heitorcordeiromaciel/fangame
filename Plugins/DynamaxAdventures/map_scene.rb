# Add this early in your script setup (e.g., in PSystem_Temp or a new initializer script)
class Game_Temp
  attr_accessor :last_caught_pokemon
end

# Dynamax Adventure Main Module
module DynamaxAdventure
  require_relative "Plugins/DynamaxAdventures/battle"
  RENTAL_POOL = eval(File.read("Plugins/DynamaxAdventures/rental_pool.rb"))
  SPECIAL_POOL = eval(File.read("Plugins/DynamaxAdventures/special_pool.rb"))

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
      create_viewport
      create_map
      assign_raid_pokemon
      create_nodes
      create_clouds

      @caught_pokemon = []

      rental_scene = RentalSelectionScene.new
      rental_data = rental_scene.main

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
        current_node = next_node

        if data
          result = BattleLauncher.start_raid(data, boss: current_node == 9, temp_party: @temp_party)

          # Check if the player lost the battle (blackout)
          if $game_temp.in_battle && $game_temp.battle_end_type == 2  # 2 = player lost
            pbMessage(_INTL("You were defeated... The Dynamax Adventure is over."))
            fade_out
            dispose_all
            return  # Exit immediately and end the adventure
          end

          # Handle caught Pokémon only if player won and something was caught
          handle_caught_pokemon(result[:caught_pokemon], current_node == 9) if result[:caught_pokemon]
        end
      end

      fade_out
      dispose_all
      choose_final_catch
    end

    private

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
      @viewport&.dispose
    end
  end

  def self.show_map
    $game_switches[67] = true
    MapScene.new.main
    $game_switches[67] = false
  end
end
