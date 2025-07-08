module DynamaxAdventure
  class RentalSelectionScene
    ICON_PATH = "Graphics/Pokemon/Icons/" # Adjust if using custom path
    BG_PATH = "Graphics/Plugins/DynamaxAdventures/rental.png"
    SELECTOR_PATH = "Graphics/Plugins/DynamaxAdventures/rentalselector.png"
    NUM_OPTIONS = 4
    TOTAL_SELECTIONS = 3

    def initialize(viewport = nil)
      @viewport = viewport || Viewport.new(0, 0, 512, 384)
      @viewport.z = 999
      @sprites = {}
      @selected_pokemon = []
      @available_pool = RENTAL_POOL.dup.shuffle
      @rental_options = []
    end

    def main
      refill_options
      setup_graphics
      @cancelled = false
      selection_loop

      # Skip fade and return if player canceled
      if @cancelled
        fade_out
        dispose
        @sprites = nil
        @viewport = nil
        return nil
      end

      # Fade out before transition to MapScene
      @viewport.color = Color.new(0, 0, 0, 0)
      64.times do
        @viewport.color.alpha += 4
        Graphics.update
      end
      @viewport.color.alpha = 255

      dispose
      @sprites = nil
      @viewport = nil
      return @selected_pokemon
    end

    private

    def refill_options
      # Fill options until we have NUM_OPTIONS available, drawing from the available_pool
      while @rental_options.size < NUM_OPTIONS && !@available_pool.empty?
        @rental_options << @available_pool.pop
      end
    end

    BUTTONS = [
      { text: "Start Adventure", x: 19, y: 300 },
      { text: "Cancel Adventure", x: 19, y: 338 }
    ]

    def setup_graphics
      @sprites["bg"] = Sprite.new(@viewport)
      @sprites["bg"].bitmap = Bitmap.new(BG_PATH)

      @sprites["selector"] = Sprite.new(@viewport)
      @sprites["selector"].bitmap = Bitmap.new(SELECTOR_PATH)
      @sprites["selector"].z = 11
      @sprites["selector"].x = 236 - 10 
      @sprites["selector"].y = 80

      @sprites["icons"] = []
      @sprites["gmax_tags"] = []

      @rental_options.each_with_index do |data, i|
        pkmn = Pokemon.new(data[:species], 65)
        pkmn.form = data[:form] || 0
        pkmn.gmax_factor = data[:gmax] || false

        icon = PokemonIconSprite.new(pkmn, @viewport)
        icon.x = 256
        icon.y = 64 + (i * 64)
        icon.z = 1
        @sprites["icons"] << icon

        # Add G-Max tag if applicable
        if pkmn.gmax_factor
          gmax_sprite = Sprite.new(@viewport)
          gmax_sprite.bitmap = Bitmap.new("Graphics/Plugins/DynamaxAdventures/gmax_factor.png")
          gmax_sprite.x = icon.x + 32
          gmax_sprite.y = icon.y + 32
          gmax_sprite.z = 2
          @sprites["gmax_tags"] << gmax_sprite
        else
          @sprites["gmax_tags"] << nil
        end
      end

      @sprites["selected_slots"] = []
      
      @sprites["buttons"] = []
      font_name = MessageConfig.pbTryFonts(["Power Green", "Power Red and Blue", "Verdana", "Arial"])

      BUTTONS.each do |btn|
        sprite = Sprite.new(@viewport)
        sprite.bitmap = Bitmap.new(200, 32)
        sprite.bitmap.font.name = font_name
        sprite.bitmap.font.size = 24
        sprite.bitmap.font.color = Color.new(0, 0, 0)
        sprite.bitmap.draw_text(0, 0, 200, 32, btn[:text], 0)
        sprite.x = btn[:x].to_i          # Make sure coords are integers
        sprite.y = btn[:y].to_i
        sprite.z = 10
        @sprites["buttons"] << sprite
      end

      # Initial selector position on first Pokémon icon (index 0)
      @selector_index = 0
      update_selector_position
      refresh_rental_icons
      
      # Your existing fade in code
      @viewport.color = Color.new(0, 0, 0, 255)
      64.times do
        @viewport.color.alpha -= 4
        Graphics.update
      end
      @viewport.color.alpha = 0
    end

    def create_icons
      # Dispose old icons if they exist
      if @sprites["icons"]
        @sprites["icons"].each { |icon| icon.dispose if icon }
      end

      @sprites["icons"] = []
      @rental_options.each_with_index do |data, i|
        pkmn = Pokemon.new(data[:species], 65)
        pkmn.form = data[:form] || 0

        icon = PokemonIconSprite.new(pkmn, @viewport)
        icon.x = 100 # Adjust later
        icon.y = 50 + i * 70
        icon.z = 1
        @sprites["icons"] << icon
      end
    end

    def update_selector_position
      if @selector_index < @rental_options.size
        # Selecting a Pokémon (right side)
        base_x = 236 - 10  # original x for selector on right side, a bit left of icons
        base_y = 80 + @selector_index * 64

        @sprites["selector"].x = base_x
        @sprites["selector"].y = base_y
        @sprites["selector"].visible = true
        @sprites["selector"].mirror = false  # normal orientation
      else
        # Selecting one of the two buttons on the left
        btn_index = @selector_index - @rental_options.size
        btn = BUTTONS[btn_index]

        @sprites["selector"].x = btn[:x] + 190  # place selector just right of the button text
        @sprites["selector"].y = btn[:y]
        @sprites["selector"].visible = true
        @sprites["selector"].mirror = true  # mirror horizontally for left side
      end
    end

    def selection_loop
      @selector_index = 0  # starts selecting first Pokémon

      loop do
        Graphics.update
        Input.update

        if Input.trigger?(Input::B)
          # Cancel prompt regardless of selector position
          if pbConfirmMessage("Exit Dynamax Adventures and return to the map?")
            @cancelled = true
            return
          end
        end

        if Input.trigger?(Input::UP)
          if @selected_pokemon.size >= TOTAL_SELECTIONS
            # Only move selector inside buttons
            if @selector_index > @rental_options.size
              @selector_index -= 1
            else
              @selector_index = @rental_options.size + BUTTONS.size - 1
            end
          else
            # Normal movement including Pokémon + buttons
            @selector_index -= 1
            if @selector_index < 0
              @selector_index = BUTTONS.size + @rental_options.size - 1
            end
          end
          pbPlayCursorSE
        elsif Input.trigger?(Input::DOWN)
          if @selected_pokemon.size >= TOTAL_SELECTIONS
            # Only move selector inside buttons
            if @selector_index < @rental_options.size + BUTTONS.size - 1
              @selector_index += 1
            else
              @selector_index = @rental_options.size
            end
          else
            # Normal movement including Pokémon + buttons
            @selector_index += 1
            if @selector_index >= @rental_options.size + BUTTONS.size
              @selector_index = 0
            end
          end
          pbPlayCursorSE
        end

        if Input.trigger?(Input::C)
          pbPlayDecisionSE
          if @selector_index < @rental_options.size
            # Selecting a Pokémon
            if pbConfirmMessage("Choose this Pokémon?")
              add_to_selection(@selector_index)
              # After adding, if we've hit max selections, move cursor to start adventure button
              if @selected_pokemon.size >= TOTAL_SELECTIONS
                @selector_index = @rental_options.size  # Start Adventure button index
              end
            end
          else
            # Selecting one of the two buttons
            btn_index = @selector_index - @rental_options.size
            case btn_index
            when 0
              # Start Adventure button
              if @selected_pokemon.size == TOTAL_SELECTIONS
                if pbConfirmMessage("Start Dynamax Adventures?")
                  break
                else
                  pbMessage("Take your time.")
                end
              else
                pbMessage("You must select #{TOTAL_SELECTIONS} Pokémon before starting.")
              end
            when 1
              # Cancel Adventure button
              if pbConfirmMessage("Exit Dynamax Adventures and return to the map?")
                @cancelled = true
                return
              end
            end
          end
        end

        update_selector_position
      end
    end

    def add_to_selection(index)
    # Save selected data
    data = @rental_options[index]
    @selected_pokemon << data

    # Replace chosen Pokémon with new one from the pool, if available
    if !@available_pool.empty?
        @rental_options[index] = @available_pool.pop
    else
        @rental_options.delete_at(index)
    end

    # Refresh visible icons to reflect new choices
    refresh_rental_icons

    # Add selected icon to the left
    pkmn = Pokemon.new(data[:species], 65)
    pkmn.form = data[:form] || 0
    pkmn.shiny = data[:shiny] || false
    pkmn.gmax_factor = data[:gmax] || false
    pkmn.ability = data[:ability]

    # Set IVs if present
    if data[:ivs]
      data[:ivs].each { |stat, val| pkmn.iv[stat] = val.clamp(0, 31) }
    end

    # Set Moves
    if data[:moves]
      data[:moves].each do |move_id|
        pkmn.learn_move(move_id)
      end
    end

    icon = PokemonIconSprite.new(pkmn, @viewport)
    icon.x = 64
    icon.y = 64 + ((@selected_pokemon.size - 1) * 64) + 5
    icon.z = 2
    @sprites["selected_slots"] << icon
    end

    def refresh_rental_icons
      # Initialize arrays if nil
      @sprites["icons"] ||= []
      @sprites["gmax_tags"] ||= []
      @sprites["move_boxes"] ||= []

      # Safely dispose old Pokémon icons
      @sprites["icons"].each do |icon|
        icon.dispose if icon && !icon.disposed?
      end
      @sprites["icons"].clear

      # Safely dispose old G-Max tags
      @sprites["gmax_tags"].each do |tag|
        tag.dispose if tag && !tag.disposed?
      end
      @sprites["gmax_tags"].clear

      # Safely dispose old move boxes
      @sprites["move_boxes"].each do |box|
        box.dispose if box && !box.disposed?
      end
      @sprites["move_boxes"].clear

      @rental_options.each_with_index do |data, i|
        pkmn = Pokemon.new(data[:species], 65)
        pkmn.form = data[:form] || 0
        pkmn.gmax_factor = data[:gmax] || false

        # Create Pokémon icon sprite
        icon = PokemonIconSprite.new(pkmn, @viewport)
        icon.x = 256
        icon.y = 64 + i * 64
        icon.z = 1
        @sprites["icons"] << icon

        # Create G-Max tag sprite if applicable
        if pkmn.gmax_factor
          gmax_sprite = Sprite.new(@viewport)
          gmax_sprite.bitmap = Bitmap.new("Graphics/Plugins/DynamaxAdventures/gmax_factor.png")
          gmax_sprite.x = icon.x + 32
          gmax_sprite.y = icon.y + 32
          gmax_sprite.z = 2
          @sprites["gmax_tags"] << gmax_sprite
        else
          @sprites["gmax_tags"] << nil
        end

        # Create the moves box bitmap
        move_box = Sprite.new(@viewport)
        move_box.bitmap = Bitmap.new(125, 64)
        move_box.x = icon.x + 65   # place it right to the icon (adjust if needed)
        move_box.y = icon.y
        move_box.z = 2

        # Prepare font
        move_box.bitmap.font.name = MessageConfig.pbTryFonts(["Power Green", "Power Red and Blue", "Verdana", "Arial"])
        move_box.bitmap.font.size = 16
        move_box.bitmap.font.color = Color.new(0, 0, 0)

        # Draw moves names, 2 per line, max 4 moves
        moves = data[:moves] || []
        moves = moves.first(4)  # just in case more moves are present
        x_positions = [4, 65]   # two columns inside the 125 width
        y_positions = [4, 36]   # two rows inside 64 height

        moves.each_with_index do |move_id, idx|
          move_name = GameData::Move.get(move_id).name rescue "???"
          x = x_positions[idx % 2]
          y = y_positions[idx / 2]
          move_box.bitmap.draw_text(x, y, 60, 24, move_name)
        end

        @sprites["move_boxes"] << move_box
      end
    end

    def fade_out
      @viewport.color = Color.new(0, 0, 0, 0)
      64.times do
        @viewport.color.alpha += 4
        Graphics.update
      end
    end

    def dispose
      @sprites.each_value do |val|
        if val.is_a?(Array)
          val.each { |s| s.dispose if s && !s.disposed? }
        else
          val.dispose if val && !val.disposed?
        end
      end
      @sprites.clear
      @sprites = {}
      @viewport.dispose if @viewport && !@viewport.disposed?
      @viewport = nil
    end
  end
end